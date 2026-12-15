import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final on = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: on ? 26 : 7,
          height: 7,
          decoration: BoxDecoration(
            color: on ? AppColors.ink : AppColors.line,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}
