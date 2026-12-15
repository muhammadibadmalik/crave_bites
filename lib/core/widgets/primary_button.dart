import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Full-width rounded button. Black by default, yellow when [yellow] is true.
class PrimaryButton
    extends
        StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading =
        false,
    this.yellow =
        false,
  });

  final String
  label;
  final VoidCallback?
  onPressed;
  final bool
  loading;
  final bool
  yellow;

  @override
  Widget
  build(
    BuildContext
    context,
  ) {
    final bg =
        yellow
        ? AppColors.yellow
        : AppColors.ink;
    final fg =
        yellow
        ? AppColors.ink
        : Colors.white;

    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: loading
            ? null
            : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: bg,
          disabledForegroundColor: fg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        child: loading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: fg,
                ),
              )
            : Text(label),
      ),
    );
  }
}
