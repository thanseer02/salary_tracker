import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/emerald_blob_background.dart';
import '../../../core/widgets/glass_surface.dart';
import '../../../core/widgets/section_header.dart';
import '../../../l10n/app_localizations.dart';
import '../viewmodel/theme_viewmodel.dart';
import '../widgets/settings_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vm = context.watch<ThemeViewModel>();
    final topPadding = MediaQuery.paddingOf(context).top + kToolbarHeight;

    return EmeraldBlobBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: GlassAppBar(
          title: l10n.settingsTitle,
          actions: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md.spMin,
            topPadding + AppSpacing.md.spMin,
            AppSpacing.md.spMin,
            AppSpacing.xl.spMin,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(title: l10n.settingsAppearance),
              Row(
                children: [
                  Expanded(
                    child: ThemePreviewCard(
                      label: l10n.themeSystem,
                      mode: ThemeMode.system,
                      selected: vm.themeMode == ThemeMode.system,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        vm.setThemeMode(ThemeMode.system);
                      },
                    ),
                  ),
                  SizedBox(width: AppSpacing.xs.spMin),
                  Expanded(
                    child: ThemePreviewCard(
                      label: l10n.themeLight,
                      mode: ThemeMode.light,
                      selected: vm.themeMode == ThemeMode.light,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        vm.setThemeMode(ThemeMode.light);
                      },
                    ),
                  ),
                  SizedBox(width: AppSpacing.xs.spMin),
                  Expanded(
                    child: ThemePreviewCard(
                      label: l10n.themeDark,
                      mode: ThemeMode.dark,
                      selected: vm.themeMode == ThemeMode.dark,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        vm.setThemeMode(ThemeMode.dark);
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg.spMin),
              SectionHeader(title: l10n.settingsAccentColor),
              GlassCard(
                child: Wrap(
                  alignment: WrapAlignment.spaceAround,
                  spacing: AppSpacing.md.spMin,
                  runSpacing: AppSpacing.md.spMin,
                  children: AppAccent.values.map((accent) {
                    return AccentSwatch(
                      accent: accent,
                      label: _accentLabel(l10n, accent),
                      selected: vm.accent == accent,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        vm.setAccent(accent);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _accentLabel(AppLocalizations l10n, AppAccent accent) {
    return switch (accent) {
      AppAccent.emerald => l10n.accentEmerald,
      AppAccent.ocean => l10n.accentOcean,
      AppAccent.violet => l10n.accentViolet,
      AppAccent.rose => l10n.accentRose,
    };
  }
}
