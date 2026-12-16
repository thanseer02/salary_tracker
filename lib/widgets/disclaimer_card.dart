import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../utils/brand_colors.dart';
import '../utils/styles.dart';

class DisclaimerCard extends StatelessWidget {
  const DisclaimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brand = context.brand;

    return Container(
      padding: EdgeInsets.all(12.spMin),
      decoration: BoxDecoration(
        color: brand.surfaceContainer,
        borderRadius: BorderRadius.circular(12.spMin),
        border: Border.all(color: brand.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 18.spMin,
            color: brand.secondary,
          ),
          SizedBox(width: 10.spMin),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.disclaimerTitle,
                  style: tsS12W600.copyWith(color: brand.onSurface),
                ),
                SizedBox(height: 2.spMin),
                Text(
                  l10n.disclaimerBody,
                  style: tsS12W400.copyWith(color: brand.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
