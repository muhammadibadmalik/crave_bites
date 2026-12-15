import 'package:flutter/material.dart';

class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.label,
    required this.headline,
    required this.emoji,
    required this.background,
    required this.textColor,
    required this.labelColor,
    required this.arrowBackground,
    required this.arrowColor,
    required this.onTap,
  });

  final String label;
  final String headline;
  final String emoji;
  final Color background;
  final Color textColor;
  final Color labelColor;
  final Color arrowBackground;
  final Color arrowColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          height: 150,
          padding: const EdgeInsets.fromLTRB(20, 18, 14, 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: labelColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          headline,
                          style: TextStyle(
                            fontSize: 17,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(color: arrowBackground, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_forward, size: 18, color: arrowColor),
                    ),
                  ],
                ),
              ),
              Text(emoji, style: const TextStyle(fontSize: 64)),
            ],
          ),
        ),
      ),
    );
  }
}
