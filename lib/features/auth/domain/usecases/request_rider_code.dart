import '../repositories/auth_repository.dart';

/// Use case: one action the app can do. The UI calls this, never the repository directly.
class RequestRiderCode {
  const RequestRiderCode(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String phone, String riderName = ''}) {
    return _repository.requestRiderCode(phone: phone, riderName: riderName);
  }
}
