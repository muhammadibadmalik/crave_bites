import 'package:crave_bites/core/error/failures.dart';
import 'package:crave_bites/features/auth/domain/entities/user_role.dart';
import 'package:crave_bites/features/auth/domain/usecases/check_email_verified.dart';
import 'package:crave_bites/features/auth/domain/usecases/get_current_user.dart';
import 'package:crave_bites/features/auth/domain/usecases/request_rider_code.dart';
import 'package:crave_bites/features/auth/domain/usecases/restore_session.dart';
import 'package:crave_bites/features/auth/domain/usecases/send_email_verification.dart';
import 'package:crave_bites/features/auth/domain/usecases/send_password_reset.dart';
import 'package:crave_bites/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:crave_bites/features/auth/domain/usecases/sign_in_with_google.dart';
import 'package:crave_bites/features/auth/domain/usecases/sign_out.dart';
import 'package:crave_bites/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:crave_bites/features/auth/domain/usecases/verify_rider_code.dart';
import 'package:crave_bites/features/auth/presentation/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth_repository.dart';

AuthProvider buildProvider(FakeAuthRepository repo) => AuthProvider(
  signInWithEmail: SignInWithEmail(repo),
  signInWithGoogle: SignInWithGoogle(repo),
  signUpWithEmail: SignUpWithEmail(repo),
  sendPasswordReset: SendPasswordReset(repo),
  sendEmailVerification: SendEmailVerification(repo),
  checkEmailVerified: CheckEmailVerified(repo),
  restoreSession: RestoreSession(repo),
  requestRiderCode: RequestRiderCode(repo),
  verifyRiderCode: VerifyRiderCode(repo),
  signOut: SignOut(repo),
  getCurrentUser: GetCurrentUser(repo),
);

void main() {
  group('SignInWithEmail use case', () {
    test('returns the user and passes the email to the repository', () async {
      final repo = FakeAuthRepository();
      final user = await SignInWithEmail(repo)(
        email: 'a@b.com',
        password: 'secret1',
      );
      expect(user.email, 'a@b.com');
      expect(user.role, UserRole.customer);
      expect(repo.lastEmail, 'a@b.com');
    });

    test('throws AuthFailure for a wrong password', () async {
      final repo = FakeAuthRepository();
      await expectLater(
        SignInWithEmail(repo)(email: 'a@b.com', password: 'wrong'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('AuthProvider', () {
    test('signIn success returns true and stores the user', () async {
      final provider = buildProvider(FakeAuthRepository());
      final ok = await provider.signIn('a@b.com', 'secret1');
      expect(ok, isTrue);
      expect(provider.error, isNull);
      expect(provider.currentUser?.email, 'a@b.com');
    });

    test('signIn failure returns false and sets a readable error', () async {
      final provider = buildProvider(FakeAuthRepository());
      final ok = await provider.signIn('a@b.com', 'wrong');
      expect(ok, isFalse);
      expect(provider.error, 'Incorrect email or password.');
    });

    test('checkEmailVerified is true when the repository says so', () async {
      final provider = buildProvider(FakeAuthRepository());
      expect(await provider.checkEmailVerified(), isTrue);
    });

    test('rider flow keeps the phone and signs in as a rider', () async {
      final provider = buildProvider(FakeAuthRepository());
      expect(
        await provider.requestRiderCode('300 1234567', riderName: 'Test Rider'),
        isTrue,
      );
      expect(provider.pendingPhone, '3001234567');
      expect(provider.pendingRiderName, 'Test Rider');
      expect(await provider.verifyRiderCode('123456'), isTrue);
      expect(provider.currentUser?.role, UserRole.rider);
      expect(provider.pendingPhone, isEmpty);
      expect(provider.pendingRiderName, isEmpty);
    });
  });
}
