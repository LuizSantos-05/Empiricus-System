import 'package:flutter/material.dart';

import '../controllers/sistema_controller.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String home = '/home';

  static Map<String, WidgetBuilder> routes(SistemaController controller) => {
    login: (_) => LoginScreen(controller: controller),
    home: (_) => HomeScreen(controller: controller),
  };
}
