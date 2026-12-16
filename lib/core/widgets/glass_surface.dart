import 'dart:ui';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.sigma = 20.0,
    this.opacity = 0.12,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double sigma;
  final double opacity;

  // ~1.4x saturation boost matrix
  static const _saturationMatrix = <double>[
    1.28, -0.24, -0.04, 0, 0,
    -0.08, 1.16, -0.08, 0, 0,
    -0.04, -0.24, 1.28, 0, 0,
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final radius = borderRadius ?? BorderRadius.circular(999.spMin);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.12),
            blurRadius: 30.spMin,
            offset: Offset(0, 10.spMin),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.compose(
            outer: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            inner: const ColorFilter.matrix(_saturationMatrix),
          ),
          child: CustomPaint(
            painter: _GlassRimPainter(
              topLeftColor: cs.onPrimary.withValues(alpha: 0.55),
              bottomRightColor: cs.onPrimary.withValues(alpha: 0.05),
              radius: radius,
              strokeWidth: 1.spMin,
            ),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    cs.surface.withValues(alpha: opacity + 0.55),
                    cs.surface.withValues(alpha: opacity + 0.35),
                  ],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassRimPainter extends CustomPainter {
  const _GlassRimPainter({
    required this.topLeftColor,
    required this.bottomRightColor,
    required this.radius,
    required this.strokeWidth,
  });

  final Color topLeftColor;
  final Color bottomRightColor;
  final BorderRadius radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect).deflate(strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [topLeftColor, bottomRightColor],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_GlassRimPainter old) =>
      old.topLeftColor != topLeftColor ||
      old.bottomRightColor != bottomRightColor ||
      old.strokeWidth != strokeWidth;
}
