import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class AuthGateScreen extends StatelessWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = NovaStoreScope.of(context);

    if (app.currentUser == null) {
      return const LoginScreen();
    }

    return const HomeScreen();
  }
}
