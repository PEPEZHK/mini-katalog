import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../models/app_preferences.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _rememberMe = true;
  String? _errorKey;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final app = NovaStoreScope.of(context);
    final result = await app.login(
      email: _emailController.text,
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );

    if (!mounted) {
      return;
    }

    if (!result.success) {
      setState(() {
        _errorKey = result.errorKey;
      });
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
    );
  }

  Widget _buildThemeSelector() {
    final app = NovaStoreScope.of(context);

    return DropdownButtonFormField<ThemeMode>(
      initialValue: app.themeMode,
      isExpanded: true,
      decoration: const InputDecoration(),
      items: [
        DropdownMenuItem(
          value: ThemeMode.system,
          child: Text(
            app.text('themeSystem'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem(
          value: ThemeMode.light,
          child: Text(
            app.text('themeLight'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem(
          value: ThemeMode.dark,
          child: Text(
            app.text('themeDark'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
      onChanged: (value) {
        if (value != null) {
          app.setThemeMode(value);
        }
      },
    );
  }

  Widget _buildLanguageSelector() {
    final app = NovaStoreScope.of(context);

    return DropdownButtonFormField<AppLanguage>(
      initialValue: app.language,
      isExpanded: true,
      decoration: const InputDecoration(),
      items: [
        DropdownMenuItem(
          value: AppLanguage.tr,
          child: Text(
            app.text('languageTurkish'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        DropdownMenuItem(
          value: AppLanguage.en,
          child: Text(
            app.text('languageEnglish'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
      onChanged: (value) {
        if (value != null) {
          app.setLanguage(value);
        }
      },
    );
  }

  Widget _buildTopControls() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 360;

        if (compact) {
          return Column(
            children: [
              _buildThemeSelector(),
              const SizedBox(height: 10),
              _buildLanguageSelector(),
            ],
          );
        }

        final controlsWidth =
            constraints.maxWidth > 360 ? 320.0 : constraints.maxWidth;
        return Align(
          alignment: Alignment.topRight,
          child: SizedBox(
            width: controlsWidth,
            child: Row(
              children: [
                Expanded(flex: 3, child: _buildThemeSelector()),
                const SizedBox(width: 10),
                Expanded(flex: 2, child: _buildLanguageSelector()),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = NovaStoreScope.of(context);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 30),
          children: [
            _buildTopControls(),
            const SizedBox(height: 160),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.text('appTitle'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      app.text('loginTitle'),
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    const SizedBox(height: 6),
                    Text(app.text('loginSubtitle')),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      decoration:
                          InputDecoration(labelText: app.text('emailLabel')),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration:
                          InputDecoration(labelText: app.text('passwordLabel')),
                    ),
                    const SizedBox(height: 6),
                    CheckboxListTile(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                      title: Text(app.text('rememberMe')),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                    if (_errorKey != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          app.text(_errorKey!),
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _submit,
                        child: Text(app.text('loginButton')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 6,
                      children: [
                        Text(app.text('signupPrompt')),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => const SignupScreen(),
                              ),
                            );
                          },
                          child: Text(app.text('signupLink')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
