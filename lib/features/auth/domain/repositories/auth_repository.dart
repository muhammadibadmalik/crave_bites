import '../entities/app_user.dart';

/// Contract that the domain layer needs. The data layer implements it, so the
/// domain never depends on Firebase.
///
/// Every method throws an AuthFailure (core/error/failures.dart) on error.
abstract class AuthRepository {
  AppUser? get currentUser;

  /// Reloads the signed-in user (and their role) from Firebase when the app starts.
  Future<AppUser?> restoreSession();

  Future<AppUser> signInWithEmail({required String email, required String password});

  Future<AppUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset({required String email});

  /// Google sign-in through Firebase (customers only).
  Future<AppUser> signInWithGoogle();

  Future<void> sendEmailVerification();

  /// True when the user has opened the link in the verification email.
  Future<bool> isEmailVerified();

  /// Rider phone sign-in. The code is still a demo (any 4 digits) until
  /// Firebase phone authentication is added in Week 14; the rider session and
  /// profile are real (Firebase Auth + Firestore).
  Future<void> requestRiderCode({required String phone});

  Future<AppUser> verifyRiderCode({required String phone, required String code});

  Future<void> signOut();
}
