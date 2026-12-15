import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Use case: one action the app can do. The UI calls this, never the repository directly.
class SignInWithEmail {
  const SignInWithEmail(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    return _repository.signInWithEmail(email: email, password: password);
  }
}
