import 'package:flutter/material.dart';

enum AppLanguage { en, tr }

String appLanguageKey(AppLanguage language) {
  switch (language) {
    case AppLanguage.en:
      return 'en';
    case AppLanguage.tr:
      return 'tr';
  }
}

String themeModeKey(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.light:
      return 'light';
    case ThemeMode.dark:
      return 'dark';
    case ThemeMode.system:
      return 'system';
  }
}
