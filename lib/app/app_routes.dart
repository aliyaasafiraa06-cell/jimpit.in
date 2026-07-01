import 'package:flutter/material.dart';

import '../features/auth/views/login_view.dart';
import '../views/connection_test/connection_test_view.dart';

class AppRoutes {
  AppRoutes._();

  static const login = '/login';
  static const connectionTest = '/connection-test';

  static Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginView(),
    connectionTest: (context) => const ConnectionTestView(),
  };
}
