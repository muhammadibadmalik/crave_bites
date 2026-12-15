import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_role.dart';

/// Data-layer version of AppUser: knows how to convert from/to Firebase.
class UserModel extends AppUser {
  const UserModel({
    required super.id,
    required super.name,
    required super.role,
    super.email,
    super.phone,
  });

  /// Fallback when there is no Firestore profile yet.
  factory UserModel.fromFirebaseUser(User user, {String? name}) {
    final display = (name ?? user.displayName ?? '').trim();
    final email = user.email ?? '';
    return UserModel(
      id: user.uid,
      name: display.isNotEmpty ? display : (email.contains('@') ? email.split('@').first : 'Customer'),
      email: email,
      role: UserRole.customer,
    );
  }

  /// Builds the user from the Firestore document users/{uid}.
  factory UserModel.fromMap(String id, Map<String, dynamic> data, {String email = ''}) {
    final role = data['role'] == 'rider' ? UserRole.rider : UserRole.customer;
    final name = ((data['name'] as String?) ?? '').trim();
    return UserModel(
      id: id,
      name: name.isNotEmpty ? name : (role == UserRole.rider ? 'Rider' : 'Customer'),
      email: (data['email'] as String?) ?? email,
      phone: (data['phone'] as String?) ?? '',
      role: role,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'role': role.name,
      };
}
