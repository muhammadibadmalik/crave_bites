// ignore_for_file: prefer_initializing_formals
import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/check_email_verified.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/request_rider_code.dart';
import '../../domain/usecases/restore_session.dart';
import '../../domain/usecases/send_email_verification.dart';
import '../../domain/usecases/send_password_reset.dart';
import '../../domain/usecases/sign_in_with_email.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/sign_up_with_email.dart';
import '../../domain/usecases/verify_rider_code.dart';

/// Presentation-layer state holder (Provider + ChangeNotifier).
/// Pages call these methods; each returns true on success, or false and sets
/// [error] so the page can show it.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required SignInWithEmail signInWithEmail,
    required SignInWithGoogle signInWithGoogle,
    required SignUpWithEmail signUpWithEmail,
    required SendPasswordReset sendPasswordReset,
    required SendEmailVerification sendEmailVerification,
    required CheckEmailVerified checkEmailVerified,
    required RequestRiderCode requestRiderCode,
    required VerifyRiderCode verifyRiderCode,
    required RestoreSession restoreSession,
    required SignOut signOut,
    required GetCurrentUser getCurrentUser,
  }) : _signInWithEmail = signInWithEmail,
       _signInWithGoogle = signInWithGoogle,
       _signUpWithEmail = signUpWithEmail,
       _sendPasswordReset = sendPasswordReset,
       _sendEmailVerification = sendEmailVerification,
       _checkEmailVerified = checkEmailVerified,
       _requestRiderCode = requestRiderCode,
       _verifyRiderCode = verifyRiderCode,
       _restoreSession = restoreSession,
       _signOut = signOut,
       _getCurrentUser = getCurrentUser;

  final SignInWithEmail _signInWithEmail;
  final SignInWithGoogle _signInWithGoogle;
  final SignUpWithEmail _signUpWithEmail;
  final SendPasswordReset _sendPasswordReset;
  final SendEmailVerification _sendEmailVerification;
  final CheckEmailVerified _checkEmailVerified;
  final RequestRiderCode _requestRiderCode;
  final VerifyRiderCode _verifyRiderCode;
  final RestoreSession _restoreSession;
  final SignOut _signOut;
  final GetCurrentUser _getCurrentUser;

  bool _loading = false;
  String? _error;
  AppUser? _user;

  /// Values carried between screens (sign up -> verify, rider login -> verify).
  String pendingEmail = '';
  String pendingPhone = '';
  String pendingRiderName = '';

  bool get loading => _loading;
  String? get error => _error;
  AppUser? get currentUser => _user ?? _getCurrentUser();

  Future<bool> _run(Future<void> Function() action) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      _error = e.message;
      return false;
    } catch (_) {
      _error = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Called by the splash screen: restores a saved login and its role.
  Future<void> restoreSession() async {
    try {
      _user = await _restoreSession();
    } catch (_) {
      // Keep whatever Firebase Auth already knows.
    }
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) {
    return _run(() async {
      _user = await _signInWithEmail(email: email, password: password);
    });
  }

  Future<bool> signInWithGoogle() {
    return _run(() async {
      _user = await _signInWithGoogle();
    });
  }

  Future<bool> signUp(String name, String email, String password) {
    return _run(() async {
      _user = await _signUpWithEmail(
        name: name,
        email: email,
        password: password,
      );
      pendingEmail = email.trim();
    });
  }

  Future<bool> sendPasswordReset(String email) {
    return _run(() => _sendPasswordReset(email: email));
  }

  Future<bool> sendEmailVerification() {
    return _run(() => _sendEmailVerification());
  }

  /// True only when the call worked AND the email is verified.
  Future<bool> checkEmailVerified() async {
    var verified = false;
    final ok = await _run(() async {
      verified = await _checkEmailVerified();
    });
    return ok && verified;
  }

  Future<bool> requestRiderCode(String phone, {String riderName = ''}) {
    return _run(() async {
      await _requestRiderCode(phone: phone, riderName: riderName);
      final digits = phone.replaceAll(RegExp(r'\D'), '');
      pendingPhone = digits.startsWith('0') ? digits.substring(1) : digits;
      pendingRiderName = riderName.trim();
    });
  }

  Future<bool> verifyRiderCode(String code) {
    return _run(() async {
      _user = await _verifyRiderCode(phone: pendingPhone, code: code);
      pendingPhone = '';
      pendingRiderName = '';
    });
  }

  Future<void> signOut() async {
    await _signOut();
    _user = null;
    pendingEmail = '';
    pendingPhone = '';
    pendingRiderName = '';
    notifyListeners();
  }
}
