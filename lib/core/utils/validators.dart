/// Simple form validators. Each returns an error message, or null if valid.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your full name';
    if (v.length < 3) return 'Name is too short';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email';
    if (!_email.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter your password';
    if (v.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  /// Pakistani mobile number: 3XXXXXXXXX (10 digits) or 03XXXXXXXXX (11 digits).
  static String? phone(String? value) {
    final v = (value ?? '').replaceAll(' ', '');
    if (v.isEmpty) return 'Please enter your phone number';
    final ok = RegExp(r'^(0?3\d{9})$').hasMatch(v);
    if (!ok) return 'Enter a valid number, e.g. 3001234567';
    return null;
  }
}
