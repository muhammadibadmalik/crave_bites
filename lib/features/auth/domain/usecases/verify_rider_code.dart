import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

/// Use case: one action the app can do. The UI calls this, never the repository directly.
class VerifyRiderCode {
  const VerifyRiderCode(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String phone, required String code}) {
    return _repository.verifyRiderCode(phone: phone, code: code);
  }
}
