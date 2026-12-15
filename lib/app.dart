import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/routes/app_router.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';

class CraveApp extends StatelessWidget {
  const CraveApp({super.key, required this.providers});

  final List<SingleChildWidget> providers;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: providers,
      child: MaterialApp(
        title: 'Crave Bites',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.onGenerateRoute,
        // Keeps the phone layout centred on wide screens (Chrome, tablets).
        builder: (context, child) {
          return ColoredBox(
            color: const Color(0xFFEDEAE3),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ClipRect(child: child ?? const SizedBox.shrink()),
              ),
            ),
          );
        },
      ),
    );
  }
}
