import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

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

  Future<void> requestRiderCode(String phone, String riderName);

  Future<UserModel> verifyRiderCode(String phone, String code);

  Future<void> signOut();
}

class FirebaseAuthRemoteDataSource implements AuthRemoteDataSource {
  FirebaseAuthRemoteDataSource({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  String? _riderVerificationId;
  ConfirmationResult? _riderConfirmation;
  String? _pendingRiderPhone;
  String _pendingRiderName = '';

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
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await _profileFor(cred.user!);
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<UserModel> signUpWithEmail(
    String name,
    String email,
    String password,
  ) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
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
        await ref.set({
          ...model.toMap(),
          'createdAt': FieldValue.serverTimestamp(),
        });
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

  @override
  Future<void> requestRiderCode(String phone, String riderName) async {
    _pendingRiderPhone = phone;
    _pendingRiderName = riderName;
    _riderVerificationId = null;
    _riderConfirmation = null;

    if (kIsWeb) {
      try {
        _riderConfirmation = await _auth.signInWithPhoneNumber(phone);
      } on FirebaseAuthException catch (e) {
        throw _failure(e);
      }
      return;
    }

    final codeSent = Completer<void>();
    Object? verificationFailure;
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phone,
        verificationCompleted: (_) {},
        verificationFailed: (error) {
          verificationFailure = _failure(error);
          if (!codeSent.isCompleted) codeSent.complete();
        },
        codeSent: (verificationId, _) {
          _riderVerificationId = verificationId;
          if (!codeSent.isCompleted) codeSent.complete();
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _riderVerificationId = verificationId;
          if (!codeSent.isCompleted) codeSent.complete();
        },
      );
      await codeSent.future.timeout(
        const Duration(seconds: 60),
        onTimeout: () => throw const AuthFailure(
          'Timed out waiting for Firebase phone verification. Please try again.',
        ),
      );
      if (verificationFailure != null) throw verificationFailure!;
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<UserModel> verifyRiderCode(String phone, String code) async {
    if (phone != _pendingRiderPhone) {
      throw const AuthFailure('Request a new verification code and try again.');
    }
    if (code.length != 6) {
      throw const AuthFailure('Enter all 6 digits.');
    }

    try {
      final UserCredential credential;
      if (kIsWeb) {
        final confirmation = _riderConfirmation;
        if (confirmation == null) {
          throw const AuthFailure(
            'Request a new verification code and try again.',
          );
        }
        credential = await confirmation.confirm(code);
      } else {
        final verificationId = _riderVerificationId;
        if (verificationId == null) {
          throw const AuthFailure(
            'Request a new verification code and try again.',
          );
        }
        credential = await _auth.signInWithCredential(
          PhoneAuthProvider.credential(
            verificationId: verificationId,
            smsCode: code,
          ),
        );
      }

      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Firebase could not verify this phone number.');
      }
      final profile = await _riderProfile(user, phone);
      _pendingRiderPhone = null;
      _pendingRiderName = '';
      _riderVerificationId = null;
      _riderConfirmation = null;
      return profile;
    } on FirebaseAuthException catch (e) {
      throw _failure(e);
    } on FirebaseException catch (e) {
      await _auth.signOut();
      throw AuthFailure(
        e.message ?? 'Could not save your rider profile. Check Firebase Firestore and its security rules.',
      );
    }
  }

  Future<UserModel> _riderProfile(User user, String phone) async {
    final reference = _firestore.collection('users').doc(user.uid);
    final snapshot = await reference.get();
    final data = snapshot.data();
    if (data != null) {
      if (data['role'] != UserRole.rider.name) {
        await _auth.signOut();
        throw const AuthFailure(
          'This phone number belongs to a customer account. Please use customer sign in.',
        );
      }
      return UserModel.fromMap(user.uid, data, email: user.email ?? '');
    }

    final model = UserModel(
      id: user.uid,
      name: _pendingRiderName.isNotEmpty
          ? _pendingRiderName
          : (user.displayName?.trim().isNotEmpty == true
                ? user.displayName!.trim()
                : 'Rider'),
      phone: user.phoneNumber ?? phone,
      role: UserRole.rider,
    );
    await reference.set({
      ...model.toMap(),
      'isOnline': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return model;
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
        return const AuthFailure(
          'Password is too weak. Use at least 6 characters.',
        );
      case 'network-request-failed':
        return const AuthFailure('No internet connection. Please try again.');
      case 'too-many-requests':
        return const AuthFailure(
          'Too many attempts. Please wait and try again.',
        );
      case 'canceled':
      case 'web-context-canceled':
      case 'popup-closed-by-user':
        return const AuthFailure('Sign-in was cancelled.');
      case 'operation-not-allowed':
        if ((e.message ?? '').toLowerCase().contains('region')) {
          return const AuthFailure(
            'Firebase is blocking SMS to Pakistan. In Authentication > Settings > SMS region policy, allow Pakistan (+92) and save. On the Spark plan, use a configured test number and code; real SMS requires Blaze.',
          );
        }
        return const AuthFailure(
          'This sign-in method is not enabled in Firebase yet. Enable Phone Authentication in Firebase.',
        );
      case 'invalid-verification-code':
        return const AuthFailure('That verification code is incorrect.');
      case 'session-expired':
        return const AuthFailure(
          'That verification code expired. Request a new one.',
        );
      default:
        return AuthFailure(
          e.message ?? 'Something went wrong. Please try again.',
        );
    }
  }
}
