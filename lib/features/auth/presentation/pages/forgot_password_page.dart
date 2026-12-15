import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/ui_helpers.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_page_scaffold.dart';

enum _ResetMethod { email, phone }

/// Screen 7: forgot password. Email reset uses Firebase; the phone option
/// follows the design and is planned for Week 14 (needs Firebase phone auth).
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _value = TextEditingController();
  _ResetMethod _method = _ResetMethod.email;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _choose(_ResetMethod method) {
    setState(() {
      _method = method;
      _value.clear();
    });
    _formKey.currentState?.reset();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_method == _ResetMethod.email) {
      final auth = context.read<AuthProvider>();
      final ok = await auth.sendPasswordReset(_value.text);
      if (!mounted) return;
      if (!ok) {
        showAppSnackBar(context, auth.error ?? 'Could not send reset email');
        return;
      }
      showAppSnackBar(context, 'Password reset email sent. Check your inbox.');
    } else {
      // Phone reset needs Firebase phone auth (planned for Week 14).
      showAppSnackBar(
        context,
        'Phone reset is coming in Week 14. Please use email for now.',
      );
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.select<AuthProvider, bool>((a) => a.loading);
    final isEmail = _method == _ResetMethod.email;

    return AuthPageScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Forgot Password',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose how we should send your reset details',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          _OptionCard(
            icon: Icons.mail_outline,
            title: 'Email',
            subtitle: 'Send to your email',
            selected: isEmail,
            onTap: () => _choose(_ResetMethod.email),
          ),
          const SizedBox(height: 12),
          _OptionCard(
            icon: Icons.phone_outlined,
            title: 'Phone Number',
            subtitle: 'Send to your phone number',
            selected: !isEmail,
            onTap: () => _choose(_ResetMethod.phone),
          ),
          const SizedBox(height: 16),
          Form(
            key: _formKey,
            child: AppTextField(
              key: ValueKey(_method),
              controller: _value,
              hint: isEmail ? 'Email' : '03XX XXXXXXX',
              keyboardType: isEmail
                  ? TextInputType.emailAddress
                  : TextInputType.phone,
              inputFormatters: isEmail
                  ? null
                  : [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                      LengthLimitingTextInputFormatter(12),
                    ],
              validator: isEmail ? Validators.email : Validators.phone,
            ),
          ),
        ],
      ),
      footer: PrimaryButton(
        label: 'Continue',
        loading: loading,
        onPressed: _submit,
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.yellowSoft : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? AppColors.ink : AppColors.line,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : AppColors.field,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
