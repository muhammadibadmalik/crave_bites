import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/routes/app_routes.dart';
import '../shop/providers/app_state.dart';

/// Back to the customer Home (Module B) and clear the screens above it.
void goHome(BuildContext context) {
  context.read<AppState>().goTab(0);
  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
}
