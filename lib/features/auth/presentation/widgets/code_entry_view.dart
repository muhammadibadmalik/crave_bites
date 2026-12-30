import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/number_pad.dart';
import '../../../../core/widgets/otp_boxes.dart';
import '../../../../core/widgets/primary_button.dart';
import 'auth_page_scaffold.dart';

/// Code screen with an on-screen keypad, shared by customer and rider flows.
class CodeEntryView extends StatefulWidget {
  const CodeEntryView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onSubmit,
    required this.onResend,
    this.codeLength = 4,
    this.loading = false,
  });

  final String title;
  final String subtitle;
  final String buttonLabel;
  final void Function(String code) onSubmit;
  final VoidCallback onResend;
  final int codeLength;
  final bool loading;

  @override
  State<CodeEntryView> createState() => _CodeEntryViewState();
}

class _CodeEntryViewState extends State<CodeEntryView> {
  String _code = '';

  void _add(String digit) {
    if (_code.length < widget.codeLength) {
      setState(() => _code += digit);
    }
  }

  void _backspace() {
    if (_code.isNotEmpty) {
      setState(() => _code = _code.substring(0, _code.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageScaffold(
      body: Column(
        children: [
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 24),
          OtpBoxes(code: _code, length: widget.codeLength),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              const Text(
                "Didn't receive a code? ",
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              GestureDetector(
                onTap: () {
                  setState(() => _code = '');
                  widget.onResend();
                },
                child: const Text(
                  'Resend',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.link,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          NumberPad(
            onDigit: _add,
            onClear: () => setState(() => _code = ''),
            onBackspace: _backspace,
          ),
        ],
      ),
      footer: PrimaryButton(
        label: widget.buttonLabel,
        loading: widget.loading,
        onPressed: () => widget.onSubmit(_code),
      ),
    );
  }
}
