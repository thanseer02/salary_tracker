import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.accent = AppAccent.emerald,
  });

  final ThemeMode themeMode;
  final AppAccent accent;

  AppSettings copyWith({
    ThemeMode? themeMode,
    AppAccent? accent,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      accent: accent ?? this.accent,
    );
  }
}
