import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// On-screen keypad: 1-9, C (clear), 0 and backspace.
class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.onDigit,
    required this.onClear,
    required this.onBackspace,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onClear;
  final VoidCallback onBackspace;

  @override
  Widget build(BuildContext context) {
    Widget key(Widget child, VoidCallback onTap) => Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Center(child: child),
          ),
        );

    Widget digit(String d) => key(
          Text(d, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          () => onDigit(d),
        );

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.1,
      children: [
        for (final d in ['1', '2', '3', '4', '5', '6', '7', '8', '9']) digit(d),
        key(
          const Text('C', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          onClear,
        ),
        digit('0'),
        key(const Icon(Icons.backspace_outlined, size: 20), onBackspace),
      ],
    );
  }
}
