import 'package:material_ui/material_ui.dart';

import '../constants/design_tokens.dart';
import '../currency_formatter.dart';

/// Displays an integer paise amount with tabular figures and a smooth count-up animation.
class MoneyText extends StatelessWidget {
  const MoneyText({
    super.key,
    required this.paise,
    this.style,
    this.showSymbol = true,
  });

  final int paise;
  final TextStyle? style;
  final bool showSymbol;

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final effectiveStyle = (style ?? Theme.of(context).textTheme.titleMedium!)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

    if (disableAnimations) {
      return Text(
        CurrencyFormatter.formatPaise(paise, showSymbol: showSymbol),
        style: effectiveStyle,
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: paise.toDouble()),
      duration: AppDurations.normal,
      curve: AppCurves.easeOut,
      builder: (context, value, _) {
        return Text(
          CurrencyFormatter.formatPaise(value.round(), showSymbol: showSymbol),
          style: effectiveStyle,
        );
      },
    );
  }
}
