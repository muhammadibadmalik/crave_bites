import '../repositories/auth_repository.dart';

/// Use case: one action the app can do. The UI calls this, never the repository directly.
class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email}) {
    return _repository.sendPasswordReset(email: email);
  }
}
