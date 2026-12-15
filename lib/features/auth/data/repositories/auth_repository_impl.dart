import '../../../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_role.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

/// Implements the domain contract on top of Firebase.
///
/// Customers: email + password, email verification link, role from Firestore.
/// Riders: real Firebase session and Firestore profile; the SMS code is a demo
/// until Firebase phone authentication is added in Week 14.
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
  Future<AppUser> signInWithEmail({required String email, required String password}) async {
    final user = await _remote.signInWithEmail(email.trim(), password);
    if (user.role != UserRole.customer) {
      await _remote.signOut();
      throw const AuthFailure('This is a rider account. Please use Rider login.');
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
    final user = await _remote.signUpWithEmail(name.trim(), email.trim(), password);
    _session = user;
    return user;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final user = await _remote.signInWithGoogle();
    if (user.role != UserRole.customer) {
      await _remote.signOut();
      throw const AuthFailure('This is a rider account. Please use Rider login.');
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
  Future<void> requestRiderCode({required String phone}) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  @override
  Future<AppUser> verifyRiderCode({required String phone, required String code}) async {
    if (code.length != 4) {
      throw const AuthFailure('Enter all 4 digits.');
    }
    final normalized = phone.replaceAll(' ', '');
    final local = normalized.startsWith('0') ? normalized.substring(1) : normalized;
    final user = await _remote.signInRider('+92$local');
    _session = user;
    return user;
  }

  @override
  Future<void> signOut() async {
    _session = null;
    await _remote.signOut();
  }
}
