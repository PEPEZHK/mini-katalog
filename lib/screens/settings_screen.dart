import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../models/app_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  bool _didInitControllers = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _cityController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitControllers) {
      return;
    }
    final app = NovaStoreScope.of(context);
    _nameController.text = app.effectiveProfileName;
    _cityController.text = app.profileCity;
    _didInitControllers = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    final app = NovaStoreScope.of(context);
    app.saveProfile(name: _nameController.text, city: _cityController.text);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(app.text('profileSaved'))));
  }

  @override
  Widget build(BuildContext context) {
    final app = NovaStoreScope.of(context);
    final user = app.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(app.text('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(app.text('settingsDescription')),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.text('appearanceTitle'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ThemeMode>(
                    initialValue: app.themeMode,
                    decoration: InputDecoration(labelText: app.text('themeLabel')),
                    items: [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text(app.text('themeSystem')),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text(app.text('themeLight')),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text(app.text('themeDark')),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        app.setThemeMode(value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<AppLanguage>(
                    initialValue: app.language,
                    decoration: InputDecoration(labelText: app.text('languageLabel')),
                    items: [
                      DropdownMenuItem(
                        value: AppLanguage.tr,
                        child: Text(app.text('languageTurkish')),
                      ),
                      DropdownMenuItem(
                        value: AppLanguage.en,
                        child: Text(app.text('languageEnglish')),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        app.setLanguage(value);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.text('accountTitle'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text('${app.text('signedInAs')}: ${user?.email ?? '-'}'),
                  const SizedBox(height: 4),
                  Text('${app.text('roleLabel')}: ${app.text(app.roleTextKey)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    app.text('profileTitle'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: app.text('profileNameLabel'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      labelText: app.text('profileCityLabel'),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: _saveProfile,
                    child: Text(app.text('save')),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
