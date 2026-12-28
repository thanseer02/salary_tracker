import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/design_tokens.dart';
import '../core/theme/app_colors.dart';
import '../l10n/app_localizations.dart';

class DisclaimerCard extends StatelessWidget {
  const DisclaimerCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = context.tokens;
    final text = context.text;

    return Container(
      padding: EdgeInsets.all(AppSpacing.sm.spMin),
      decoration: BoxDecoration(
        color: tokens.surfaceSubtle,
        borderRadius: BorderRadius.circular(AppRadius.md.spMin),
        border: Border.all(color: tokens.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16.spMin,
            color: tokens.textMuted,
          ),
          SizedBox(width: AppSpacing.xs.spMin),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.disclaimerTitle,
                  style: text.labelMedium,
                ),
                SizedBox(height: AppSpacing.xxs.spMin),
                Text(
                  l10n.disclaimerBody,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
