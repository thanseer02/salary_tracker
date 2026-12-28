import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final tokens = context.tokens;
    final text = context.text;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: tokens.heroGradient),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md.spMin,
              vertical: AppSpacing.xl.spMin,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(height: AppSpacing.xl.spMin),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.92, end: 1),
                  duration:
                      disableAnimations ? Duration.zero : AppDurations.slow,
                  curve: AppCurves.easeOut,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 96.spMin,
                        height: 96.spMin,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppRadius.lg.spMin),
                          boxShadow: [
                            BoxShadow(
                              color: colors.shadow.withValues(alpha: 0.24),
                              blurRadius: 24.spMin,
                              offset: Offset(0, 10.spMin),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppRadius.lg.spMin),
                          child: Image.asset(
                            'assets/splash/app_icon.jpg',
                            fit: BoxFit.cover,
                            semanticLabel: l10n.appTitle,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.md.spMin),
                      Text(
                        l10n.appTitle,
                        style: text.headlineMedium?.copyWith(
                          color: AppColors.onHeroGradient,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xxs.spMin),
                      Text(
                        l10n.splashTagline,
                        style: text.bodyMedium?.copyWith(
                          color:
                              AppColors.onHeroGradient.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill.spMin),
                      child: SizedBox(
                        width: 48.spMin,
                        height: 4.spMin,
                        child: LinearProgressIndicator(
                          backgroundColor:
                              AppColors.onHeroGradient.withValues(alpha: 0.25),
                          color: AppColors.onHeroGradient,
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.xs.spMin),
                    Text(
                      l10n.splashFooter,
                      style: text.bodySmall?.copyWith(
                        color: AppColors.onHeroGradient.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
