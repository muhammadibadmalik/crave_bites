import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/user_role.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_page_scaffold.dart';
import '../widgets/link_text.dart';
import '../widgets/social_button.dart';

/// Screen 4: customer login (Firebase email + password).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signIn(_email.text, _password.text);
    if (!mounted) return;
    if (ok) {
      final isRider = auth.currentUser?.role == UserRole.rider;
      Navigator.of(context).pushNamedAndRemoveUntil(
        isRider ? AppRoutes.riderHome : AppRoutes.home,
        (route) => false,
      );
    } else {
      showAppSnackBar(context, auth.error ?? 'Login failed');
    }
  }

  Future<void> _google() async {
    final auth = context.read<AuthProvider>();
    final ok = await auth.signInWithGoogle();
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    } else {
      showAppSnackBar(context, auth.error ?? 'Google sign-in failed');
    }
  }

  void _apple() => showAppSnackBar(context, 'Apple sign-in needs an iPhone build and is planned for later');

  @override
  Widget build(BuildContext context) {
    final loading = context.select<AuthProvider, bool>((a) => a.loading);

    return AuthPageScaffold(
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            const Text('Welcome back', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text(
              'Sign in to your account',
              style: TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            const SizedBox(height: 24),
            AppTextField(
              controller: _email,
              hint: 'Email',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: Validators.email,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _password,
              hint: 'Password',
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: Validators.password,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
                child: const Text(
                  'Forgot Password?',
                  style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.link),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Expanded(child: Divider(color: AppColors.line)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'Or continue with',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
                Expanded(child: Divider(color: AppColors.line)),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SocialButton(
                  onTap: _google,
                  child: const Text(
                    'G',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF4285F4),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                SocialButton(onTap: _apple, child: const Icon(Icons.apple, size: 26)),
              ],
            ),
            const SizedBox(height: 18),
            LinkText(
              prefix: "Don't have an account?",
              action: 'Sign Up',
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.signup),
            ),
          ],
        ),
      ),
      footer: PrimaryButton(label: 'Login', loading: loading, onPressed: _submit),
    );
  }
}
