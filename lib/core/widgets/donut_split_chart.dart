import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/design_tokens.dart';
import '../theme/app_colors.dart';

class DonutSplitChart extends StatelessWidget {
  const DonutSplitChart({
    super.key,
    required this.essentialsPercent,
    required this.savingsPercent,
    required this.flexiblePercent,
    this.size = 160,
  });

  final int essentialsPercent;
  final int savingsPercent;
  final int flexiblePercent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return RepaintBoundary(
      child: SizedBox(
        width: size.spMin,
        height: size.spMin,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: disableAnimations ? Duration.zero : AppDurations.slow,
          curve: AppCurves.easeOut,
          builder: (context, sweepFactor, _) {
            return CustomPaint(
              painter: _DonutPainter(
                essentials: essentialsPercent / 100,
                savings: savingsPercent / 100,
                flexible: flexiblePercent / 100,
                sweepFactor: sweepFactor,
                essentialsColor: tokens.essentials,
                savingsColor: tokens.savings,
                flexibleColor: tokens.flexible,
                trackColor: tokens.surfaceSubtle,
                strokeWidth: 20.spMin,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.essentials,
    required this.savings,
    required this.flexible,
    required this.sweepFactor,
    required this.essentialsColor,
    required this.savingsColor,
    required this.flexibleColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double essentials;
  final double savings;
  final double flexible;
  final double sweepFactor;
  final Color essentialsColor;
  final Color savingsColor;
  final Color flexibleColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    var startAngle = -math.pi / 2;
    final segments = [
      (essentials, essentialsColor),
      (savings, savingsColor),
      (flexible, flexibleColor),
    ];

    for (final (fraction, color) in segments) {
      if (fraction <= 0) continue;
      final sweep = 2 * math.pi * fraction * sweepFactor;
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.essentials != essentials ||
        oldDelegate.savings != savings ||
        oldDelegate.flexible != flexible ||
        oldDelegate.sweepFactor != sweepFactor;
  }
}
