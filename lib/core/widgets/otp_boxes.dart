import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Row of boxes that shows the digits typed so far. The next empty box is
/// highlighted in yellow.
class OtpBoxes extends StatelessWidget {
  const OtpBoxes({super.key, required this.code, this.length = 4});

  final String code;
  final int length;

  @override
  Widget build(BuildContext context) {
    final boxWidth = length > 4 ? 42.0 : 52.0;
    final horizontalMargin = length > 4 ? 3.0 : 6.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (i) {
        final active = i == code.length;
        final digit = i < code.length ? code[i] : '';
        return Container(
          width: boxWidth,
          height: 58,
          margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.yellowSoft : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? AppColors.yellow : AppColors.line,
              width: active ? 2 : 1,
            ),
          ),
          child: Text(
            digit,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
        );
      }),
    );
  }
}
