import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/design_tokens.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/brand_colors.dart';
import '../../../utils/styles.dart';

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
    final brand = context.brand;
    final tokens = context.tokens;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg.spMin,
            vertical: AppSpacing.xxl.spMin,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(height: AppSpacing.xxl.spMin),
              Column(
                children: [
                  Container(
                    width: 96.spMin,
                    height: 96.spMin,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24.spMin),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [tokens.savings, brand.primary],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: brand.primary.withValues(alpha: 0.28),
                          blurRadius: 32.spMin,
                          offset: Offset(0, 12.spMin),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 48.spMin,
                      color: brand.onPrimary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg.spMin),
                  Text(
                    l10n.appTitle,
                    style: tsS22W700.copyWith(color: brand.onSurface),
                  ),
                  SizedBox(height: AppSpacing.xs.spMin),
                  Text(
                    l10n.splashTagline,
                    style: tsS16W600.copyWith(color: brand.onSurfaceVariant),
                  ),
                ],
              ),
              Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999.spMin),
                    child: SizedBox(
                      width: 40.spMin,
                      height: 4.spMin,
                      child: LinearProgressIndicator(
                        value: 0.5,
                        backgroundColor: tokens.surfaceSubtle,
                        color: brand.primary,
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm.spMin),
                  Text(
                    l10n.splashFooter,
                    style: tsS12W400.copyWith(color: brand.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
