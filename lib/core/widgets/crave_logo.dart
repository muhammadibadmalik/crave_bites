import 'package:flutter/material.dart';

class CraveLogo extends StatelessWidget {
  const CraveLogo({super.key, this.height = 34});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/images/crave_logo.png', height: height);
  }
}
