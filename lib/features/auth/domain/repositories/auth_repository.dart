import '../entities/app_user.dart';

/// Contract that the domain layer needs. The data layer implements it, so the
/// domain never depends on Firebase.
///
/// Every method throws an AuthFailure (core/error/failures.dart) on error.
abstract class AuthRepository {
  AppUser? get currentUser;

  /// Reloads the signed-in user (and their role) from Firebase when the app starts.
  Future<AppUser?> restoreSession();

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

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

  /// Sends a Firebase phone-authentication code to the rider.
  Future<void> requestRiderCode({required String phone, String riderName = ''});

  Future<AppUser> verifyRiderCode({
    required String phone,
    required String code,
  });

  Future<void> signOut();
}
