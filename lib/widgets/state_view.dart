import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/brand_colors.dart';
import '../utils/styles.dart';

class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.isEmpty,
    required this.onRetry,
    required this.child,
  });

  final bool isLoading;
  final String? errorMessage;
  final bool isEmpty;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.spMin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 40.spMin, color: brand.danger),
              SizedBox(height: 12.spMin),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: tsS14W400.copyWith(color: brand.onSurface),
              ),
              SizedBox(height: 16.spMin),
              FilledButton(
                onPressed: onRetry,
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24.spMin),
          child: Text(
            l10n.emptyStateMessage,
            textAlign: TextAlign.center,
            style: tsS14W400.copyWith(color: brand.onSurfaceVariant),
          ),
        ),
      );
    }

    return child;
  }
}
