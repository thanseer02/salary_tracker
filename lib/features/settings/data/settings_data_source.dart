import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants.dart';
import '../../../core/theme/app_colors.dart';
import '../model/app_settings.dart';

abstract class SettingsDataSource {
  AppSettings readSettings();
  Future<void> saveThemeMode(ThemeMode mode);
  Future<void> saveAccent(AppAccent accent);
}

class SharedPreferencesSettingsDataSource implements SettingsDataSource {
  SharedPreferencesSettingsDataSource(this._prefs);

  static const String _accentPrefKey = 'app_accent_color';
  final SharedPreferences _prefs;

  @override
  AppSettings readSettings() {
    final savedMode = _prefs.getString(AppConstants.themeModePrefKey);
    final mode = switch (savedMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    final savedAccent = _prefs.getString(_accentPrefKey);
    final accent = AppAccent.values.firstWhere(
      (a) => a.name == savedAccent,
      orElse: () => AppAccent.emerald,
    );

    return AppSettings(themeMode: mode, accent: accent);
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(AppConstants.themeModePrefKey, value);
  }

  @override
  Future<void> saveAccent(AppAccent accent) async {
    await _prefs.setString(_accentPrefKey, accent.name);
  }
}
