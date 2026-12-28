import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/design_tokens.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/empty_state.dart';
import '../l10n/app_localizations.dart';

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
    final tokens = context.tokens;
    final text = context.text;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.spMin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 40.spMin,
                color: tokens.error,
              ),
              SizedBox(height: AppSpacing.sm.spMin),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
              SizedBox(height: AppSpacing.md.spMin),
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
      return EmptyState(
        icon: Icons.inbox_outlined,
        title: l10n.emptyStateMessage,
      );
    }

    return child;
  }
}
