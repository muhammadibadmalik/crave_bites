/// Error thrown by the domain/data layers. The message is safe to show to the
/// user, so the UI never has to know about Firebase error codes.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
