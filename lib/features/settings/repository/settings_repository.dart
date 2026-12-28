import 'package:material_ui/material_ui.dart';

import '../../../core/result.dart';
import '../../../core/theme/app_colors.dart';
import '../data/settings_data_source.dart';
import '../model/app_settings.dart';

abstract class SettingsRepository {
  AppSettings loadSettings();
  Future<Result<void>> saveThemeMode(ThemeMode mode);
  Future<Result<void>> saveAccent(AppAccent accent);
}

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dataSource);

  final SettingsDataSource _dataSource;

  @override
  AppSettings loadSettings() => _dataSource.readSettings();

  @override
  Future<Result<void>> saveThemeMode(ThemeMode mode) async {
    try {
      await _dataSource.saveThemeMode(mode);
      return const Success(null);
    } catch (e) {
      return Failure(AppFailure('Failed to save appearance setting', cause: e));
    }
  }

  @override
  Future<Result<void>> saveAccent(AppAccent accent) async {
    try {
      await _dataSource.saveAccent(accent);
      return const Success(null);
    } catch (e) {
      return Failure(AppFailure('Failed to save accent color', cause: e));
    }
  }
}
