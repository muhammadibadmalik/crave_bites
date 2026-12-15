/// Route names for the whole app.
///
/// Module A (Auth) owns the first group. The second group are screens owned by
/// the other modules; until they are built, they open a placeholder page.
class AppRoutes {
  AppRoutes._();

  // Module A: Auth and onboarding
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String role = '/role';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String verify = '/verify';
  static const String forgotPassword = '/forgot-password';
  static const String riderWelcome = '/rider-welcome';
  static const String riderLogin = '/rider-login';
  static const String riderVerify = '/rider-verify';

  // Other modules (placeholders for now)
  static const String home = '/home';
  static const String riderHome = '/rider-home';
}
