import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../model/app_settings.dart';
import '../repository/settings_repository.dart';

/// Manages app-wide theme mode and accent color.
/// Loaded synchronously from the repository before the first frame to avoid flash.
class ThemeViewModel extends ChangeNotifier {
  ThemeViewModel(this._repository) : _settings = _repository.loadSettings();

  final SettingsRepository _repository;
  AppSettings _settings;

  ThemeMode get themeMode => _settings.themeMode;
  AppAccent get accent => _settings.accent;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_settings.themeMode == mode) return;
    _settings = _settings.copyWith(themeMode: mode);
    notifyListeners();
    await _repository.saveThemeMode(mode);
  }

  Future<void> setAccent(AppAccent accent) async {
    if (_settings.accent == accent) return;
    _settings = _settings.copyWith(accent: accent);
    notifyListeners();
    await _repository.saveAccent(accent);
  }
}
