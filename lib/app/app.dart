import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/views/session_gate_view.dart';
import 'app_routes.dart';

class JimpitanApp extends StatelessWidget {
  const JimpitanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SessionGateView(),
      routes: AppRoutes.routes,
    );
  }
}
