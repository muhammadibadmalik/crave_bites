import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/user_role.dart';
import '../models/user_model.dart';

/// Talks to Firebase (Authentication + Firestore). Nothing outside the data
/// layer imports Firebase packages.
abstract class AuthRemoteDataSource {
  UserModel? get currentUser;

  Future<UserModel?> restoreSession();

  Future<UserModel> signInWithEmail(String email, String password);

  Future<UserModel> signUpWithEmail(String name, String email, String password);

  Future<void> sendPasswordReset(String email);

  Future<UserModel> signInWithGoogle();

  Future<void> sendEmailVerification();

  Future<bool> isEmailVerified();

  Future<UserModel> signInRider(String phone);

  Future<void> signOut();
}

class FirebaseAuthRemoteDataSource implements AuthRemoteDataSource {
  FirebaseAuthRemoteDataSource({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  @override
  UserModel? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : UserModel.fromFirebaseUser(user);
  }

  /// Reads users/{uid} so the app knows the role (customer or rider).
  Future<UserModel> _profileFor(User user, {String? name}) async {
    try {
      final snap = await _firestore.collection('users').doc(user.uid).get();
      final data = snap.data();
      if (data != null) {
        return UserModel.fromMap(user.uid, data, email: user.email ?? '');
      }
    } catch (_) {
      // Offline or rules problem: fall back to what Firebase Auth knows.
    }
    if (user.isAnonymous) {
      return UserModel(id: user.uid, name: 'Rider', role: UserRole.rider);
    }
    return UserModel.fromFirebaseUser(user, name: name);
  }

  @override
  Future<UserModel?> restoreSession() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _profileFor(user);
  }

  @override
  Future<UserModel> signInWithEmail(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return await _profileFor(cred.user!);
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<UserModel> signUpWithEmail(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = cred.user!;
      await user.updateDisplayName(name);
      final model = UserModel.fromFirebaseUser(user, name: name);

      // Saving the profile and sending the email are best effort: the account
      // already exists, so a Firestore or mail problem must not block sign up.
      try {
        await _firestore.collection('users').doc(user.uid).set({
          ...model.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (_) {}
      try {
        await user.sendEmailVerification();
      } catch (_) {}

      return model;
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final cred = await _auth.signInWithProvider(GoogleAuthProvider());
      final user = cred.user!;
      final ref = _firestore.collection('users').doc(user.uid);

      // Returning user: use the saved profile (and role).
      try {
        final snap = await ref.get();
        final data = snap.data();
        if (data != null) {
          return UserModel.fromMap(user.uid, data, email: user.email ?? '');
        }
      } catch (_) {}

      // First time with Google: create a customer profile (best effort).
      final model = UserModel.fromFirebaseUser(user);
      try {
        await ref.set({...model.toMap(), 'createdAt': FieldValue.serverTimestamp()});
      } catch (_) {}
      return model;
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> sendEmailVerification() async {
    try {
      await _auth.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<bool> isEmailVerified() async {
    try {
      await _auth.currentUser?.reload();
      return _auth.currentUser?.emailVerified ?? false;
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  /// Rider session: a real Firebase user (anonymous provider) plus a real
  /// Firestore profile with role "rider". The SMS code itself stays a demo
  /// until Firebase phone authentication is added in Week 14.
  @override
  Future<UserModel> signInRider(String phone) async {
    try {
      final current = _auth.currentUser;
      final user = (current != null && current.isAnonymous)
          ? current
          : (await _auth.signInAnonymously()).user!;
      final model = UserModel(id: user.uid, name: 'Rider', phone: phone, role: UserRole.rider);
      try {
        await _firestore.collection('users').doc(user.uid).set({
          ...model.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } catch (_) {}
      return model;
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  AuthFailure _failure(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return const AuthFailure('That email address is not valid.');
      case 'user-disabled':
        return const AuthFailure('This account has been disabled.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthFailure('Incorrect email or password.');
      case 'email-already-in-use':
        return const AuthFailure('An account with this email already exists.');
      case 'weak-password':
        return const AuthFailure('Password is too weak. Use at least 6 characters.');
      case 'network-request-failed':
        return const AuthFailure('No internet connection. Please try again.');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Please wait and try again.');
      case 'canceled':
      case 'web-context-canceled':
      case 'popup-closed-by-user':
        return const AuthFailure('Sign-in was cancelled.');
      case 'operation-not-allowed':
        return const AuthFailure('This sign-in method is not enabled in Firebase yet.');
      default:
        return AuthFailure(e.message ?? 'Something went wrong. Please try again.');
    }
  }
}
