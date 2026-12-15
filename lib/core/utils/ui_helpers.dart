import 'package:flutter/material.dart';

/// Floating message that sits above the bottom button instead of covering it.
void showAppSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 96),
        duration: const Duration(seconds: 3),
      ),
    );
}
