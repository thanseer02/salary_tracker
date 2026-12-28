import 'dart:math' as math;

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/design_tokens.dart';
import '../theme/app_colors.dart';

class DonutSplitChart extends StatefulWidget {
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
  State<DonutSplitChart> createState() => _DonutSplitChartState();
}

class _DonutSplitChartState extends State<DonutSplitChart>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _curve;

  double _fromEssentials = 0;
  double _fromSavings = 0;
  double _fromFlexible = 0;
  double _toEssentials = 0;
  double _toSavings = 0;
  double _toFlexible = 0;
  double _fromSweep = 0;
  double _toSweep = 1;

  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _toEssentials = widget.essentialsPercent / 100;
    _toSavings = widget.savingsPercent / 100;
    _toFlexible = widget.flexiblePercent / 100;
    _fromEssentials = _toEssentials;
    _fromSavings = _toSavings;
    _fromFlexible = _toFlexible;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _curve = CurvedAnimation(parent: _controller, curve: AppCurves.easeOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _fromSweep = 1;
      _controller.value = 1;
    } else {
      _fromSweep = 0;
      _toSweep = 1;
      _controller.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(covariant DonutSplitChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.essentialsPercent == widget.essentialsPercent &&
        oldWidget.savingsPercent == widget.savingsPercent &&
        oldWidget.flexiblePercent == widget.flexiblePercent) {
      return;
    }

    final t = _curve.value;
    _fromEssentials = _lerp(_fromEssentials, _toEssentials, t);
    _fromSavings = _lerp(_fromSavings, _toSavings, t);
    _fromFlexible = _lerp(_fromFlexible, _toFlexible, t);
    _fromSweep = _lerp(_fromSweep, _toSweep, t);

    _toEssentials = widget.essentialsPercent / 100;
    _toSavings = widget.savingsPercent / 100;
    _toFlexible = widget.flexiblePercent / 100;
    _toSweep = 1;

    if (MediaQuery.disableAnimationsOf(context)) {
      _fromEssentials = _toEssentials;
      _fromSavings = _toSavings;
      _fromFlexible = _toFlexible;
      _fromSweep = 1;
      _controller.value = 1;
    } else {
      _controller
        ..duration = AppDurations.normal
        ..forward(from: 0);
    }
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _curve,
          builder: (context, _) {
            final t = _curve.value;
            return CustomPaint(
              painter: _DonutPainter(
                essentials: _lerp(_fromEssentials, _toEssentials, t),
                savings: _lerp(_fromSavings, _toSavings, t),
                flexible: _lerp(_fromFlexible, _toFlexible, t),
                sweepFactor: _lerp(_fromSweep, _toSweep, t),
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
  const _DonutPainter({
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
    if (radius <= 0) return;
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

    final nonZeroCount = segments.where((s) => s.$1 > 0.001).length;
    final gap = nonZeroCount > 1 ? 0.03 * sweepFactor : 0.0;

    for (final (fraction, color) in segments) {
      if (fraction <= 0.001) continue;
      final rawSweep = 2 * math.pi * fraction * sweepFactor;
      final drawSweep = math.max(0.0, rawSweep - gap);
      if (drawSweep > 0) {
        final paint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;
        canvas.drawArc(
          rect,
          startAngle + (gap / 2),
          drawSweep,
          false,
          paint,
        );
      }
      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.essentials != essentials ||
        oldDelegate.savings != savings ||
        oldDelegate.flexible != flexible ||
        oldDelegate.sweepFactor != sweepFactor ||
        oldDelegate.essentialsColor != essentialsColor ||
        oldDelegate.savingsColor != savingsColor ||
        oldDelegate.flexibleColor != flexibleColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
