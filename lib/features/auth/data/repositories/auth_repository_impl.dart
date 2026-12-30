import '../../../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Implements the domain contract on top of Firebase.
///
/// Customers: email + password, email verification link, role from Firestore.
/// Riders authenticate with Firebase Phone Auth and retain a Firestore profile.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote);

  final AuthRemoteDataSource _remote;
  AppUser? _session;

  @override
  AppUser? get currentUser => _session ?? _remote.currentUser;

  @override
  Future<AppUser?> restoreSession() async {
    _session = await _remote.restoreSession();
    return _session;
  }

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final user = await _remote.signInWithEmail(email.trim(), password);
    if (user.role != UserRole.customer) {
      await _remote.signOut();
      throw const AuthFailure(
        'This is a rider account. Please use Rider login.',
      );
    }
    _session = user;
    return user;
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final user = await _remote.signUpWithEmail(
      name.trim(),
      email.trim(),
      password,
    );
    _session = user;
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final user = await _remote.signInWithGoogle();
    if (user.role != UserRole.customer) {
      await _remote.signOut();
      throw const AuthFailure(
        'This is a rider account. Please use Rider login.',
      );
    }
    _session = user;
    return user;
  }

  @override
  Future<void> sendPasswordReset({required String email}) {
    return _remote.sendPasswordReset(email.trim());
  }

  @override
  Future<void> sendEmailVerification() => _remote.sendEmailVerification();

  @override
  Future<bool> isEmailVerified() => _remote.isEmailVerified();

  @override
  Future<void> requestRiderCode({
    required String phone,
    String riderName = '',
  }) {
    return _remote.requestRiderCode(
      _normalizePakistaniPhone(phone),
      riderName.trim(),
    );
  }

  @override
  Future<AppUser> verifyRiderCode({
    required String phone,
    required String code,
  }) async {
    final user = await _remote.verifyRiderCode(
      _normalizePakistaniPhone(phone),
      code.trim(),
    );
    _session = user;
    return user;
  }

  String _normalizePakistaniPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('92')) return '+$digits';
    return '+92${digits.startsWith('0') ? digits.substring(1) : digits}';
  }

  @override
  Future<void> signOut() async {
    _session = null;
    await _remote.signOut();
  }
}
