import 'package:flutter/material.dart';

import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/onboarding_page.dart';
import '../../features/auth/presentation/pages/rider_login_page.dart';
import '../../features/auth/presentation/pages/rider_verify_page.dart';
import '../../features/auth/presentation/pages/rider_welcome_page.dart';
import '../../features/auth/presentation/pages/role_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/verify_page.dart';
import '../../features/rider/presentation/pages/rider_home_page.dart';
import '../../orders/screens/checkout_screen.dart';
import '../../shop/screens/main_shell.dart';
import '../widgets/placeholder_page.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page;
    switch (settings.name) {
      case AppRoutes.splash:
        page = const SplashPage();
      case AppRoutes.onboarding:
        page = const OnboardingPage();
      case AppRoutes.role:
        page = const RolePage();
      case AppRoutes.login:
        page = const LoginPage();
      case AppRoutes.signup:
        page = const SignupPage();
      case AppRoutes.verify:
        page = const VerifyPage();
      case AppRoutes.forgotPassword:
        page = const ForgotPasswordPage();
      case AppRoutes.riderWelcome:
        page = const RiderWelcomePage();
      case AppRoutes.riderLogin:
        page = const RiderLoginPage();
      case AppRoutes.riderVerify:
        page = const RiderVerifyPage();
      case AppRoutes.home:
        page = const MainShell();
      case AppRoutes.riderHome:
        page = const RiderHomePage();
      case AppRoutes.checkout:
        page = const CheckoutScreen();
      case AppRoutes.location:
        page = const CheckoutScreen(); // address is entered at checkout
      default:
        page = const PlaceholderPage(
          title: 'Page not found',
          note: 'This route does not exist yet.',
        );
    }
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }
}
