import 'package:flutter/material.dart';

import '../../resources/preference_keys.dart';
import '../local_storage/shared_preference_manager.dart';

/// Stores the user's theme choice: follow the system, or force light/dark.
class ThemePreference {
  final SharedPreferenceManager prefs;

  const ThemePreference({required this.prefs});

  ThemeMode load() {
    final stored = prefs.getString(PrefKeys.themeMode);
    if (stored != null) {
      return ThemeMode.values
          .firstWhere((m) => m.name == stored, orElse: () => ThemeMode.system);
    }
    // Older versions only had a dark-mode switch. Keep dark for users who
    // turned it on; everyone else now follows the system.
    final legacyDark =
        prefs.getBool(PrefKeys.isDarkMode, defaultValue: false) == true;
    return legacyDark ? ThemeMode.dark : ThemeMode.system;
  }

  Future<void> save(ThemeMode mode) =>
      prefs.setString(PrefKeys.themeMode, mode.name);
}
