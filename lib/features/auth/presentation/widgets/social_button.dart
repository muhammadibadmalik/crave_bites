import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class SocialButton extends StatelessWidget {
  const SocialButton({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(width: 72, height: 54, child: Center(child: child)),
      ),
    );
  }
}
