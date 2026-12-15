import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Use case: one action the app can do. The UI calls this, never the repository directly.
class SignUpWithEmail {
  const SignUpWithEmail(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String name, required String email, required String password}) {
    return _repository.signUpWithEmail(name: name, email: email, password: password);
  }
}
