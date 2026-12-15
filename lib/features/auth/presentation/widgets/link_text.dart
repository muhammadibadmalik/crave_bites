import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

/// "Don't have an account? Sign Up" style line.
class LinkText extends StatelessWidget {
  const LinkText({super.key, required this.prefix, required this.action, required this.onTap});

  final String prefix;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(prefix, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onTap,
            child: Text(
              action,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.link,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
