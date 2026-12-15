import 'user_role.dart';

/// Pure Dart entity: knows nothing about Firebase or Flutter.
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.role,
    this.email = '',
    this.phone = '',
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
}
