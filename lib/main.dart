import 'package:flutter/material.dart';

import 'app/app_controller.dart';
import 'app/app_scope.dart';
import 'screens/auth_gate_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NovaStoreBootstrap());
}

class NovaStoreBootstrap extends StatefulWidget {
  const NovaStoreBootstrap({super.key});

  @override
  State<NovaStoreBootstrap> createState() => _NovaStoreBootstrapState();
}

class _NovaStoreBootstrapState extends State<NovaStoreBootstrap> {
  late final NovaStoreController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NovaStoreController();
    _controller.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return NovaStoreScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!_controller.isReady) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              home: const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
            );
          }

          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: _controller.text('appTitle'),
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _controller.themeMode,
            home: const AuthGateScreen(),
          );
        },
      ),
    );
  }
}
