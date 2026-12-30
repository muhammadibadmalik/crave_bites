import 'package:crave_bites/core/error/failures.dart';
import 'package:crave_bites/features/auth/domain/entities/app_user.dart';
import 'package:crave_bites/features/auth/domain/entities/user_role.dart';
import 'package:crave_bites/features/auth/domain/repositories/auth_repository.dart';

/// In-memory repository for tests: no Firebase needed. This is possible
/// because the domain layer only depends on the AuthRepository contract.
class FakeAuthRepository implements AuthRepository {
  String? lastEmail;

  @override
  AppUser? get currentUser => null;

  @override
  Future<AppUser?> restoreSession() async => null;

  @override
  Future<void> sendEmailVerification() async {}

  @override
  Future<bool> isEmailVerified() async => true;

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    lastEmail = email;
    if (password != 'secret1') {
      throw const AuthFailure('Incorrect email or password.');
    }
    return AppUser(
      id: '1',
      name: 'Test',
      email: email,
      role: UserRole.customer,
    );
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    return AppUser(id: '2', name: name, email: email, role: UserRole.customer);
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    return const AppUser(
      id: 'g1',
      name: 'Google User',
      email: 'g@b.com',
      role: UserRole.customer,
    );
  }

  @override
  Future<void> sendPasswordReset({required String email}) async {}

  @override
  Future<void> requestRiderCode({
    required String phone,
    String riderName = '',
  }) async {}

  @override
  Future<AppUser> verifyRiderCode({
    required String phone,
    required String code,
  }) async {
    return AppUser(
      id: 'r1',
      name: 'Rider',
      phone: '+92$phone',
      role: UserRole.rider,
    );
  }

  @override
  Future<void> signOut() async {}
}
