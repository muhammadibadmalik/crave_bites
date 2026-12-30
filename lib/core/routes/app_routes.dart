/// Route names for the whole app.
///
/// Names for authentication, customer, and rider screens.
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

  // Customer and rider modules
  static const String home = '/home';
  static const String riderHome = '/rider-home';

  // Used by Maryam's cart/product screens; Module C (Izaz) builds them
  static const String checkout = '/checkout';
  static const String location = '/location';
}
