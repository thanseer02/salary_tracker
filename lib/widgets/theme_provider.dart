import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';

/// Persists light/dark theme preference in SharedPreferences.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._prefs) {
    final saved = _prefs.getString(AppConstants.themeModePrefKey);
    _themeMode = switch (saved) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  final SharedPreferences _prefs;
  late ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> toggleTheme(Brightness currentBrightness) async {
    _themeMode = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await _prefs.setString(
      AppConstants.themeModePrefKey,
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
    notifyListeners();
  }
}
