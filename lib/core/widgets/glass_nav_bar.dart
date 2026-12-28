import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'animated_nav_icon.dart';
import 'glass_surface.dart';

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int badgeCount;

  const NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.badgeCount = 0,
  });
}

class _DropState {
  const _DropState({
    required this.head,
    required this.tail,
    required this.pressed,
  });

  final double head;
  final double tail;
  final bool pressed;
}

class GlassNavBar extends StatefulWidget {
  const GlassNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.isCompact = false,
  });

  final List<NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isCompact;

  @override
  State<GlassNavBar> createState() => _GlassNavBarState();
}

class _GlassNavBarState extends State<GlassNavBar>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  late final ValueNotifier<_DropState> _dropState;

  double _head = 0;
  double _headVel = 0;
  double _tail = 0;
  double _tailVel = 0;
  double _targetPos = 0;
  bool _isDragging = false;

  // Dual-spring tuning: stiffer head leads, softer tail trails to stretch like liquid.
  static const double _headStiffness = 150;
  static const double _headDamping = 14.5;
  static const double _tailSnapStiffness = 80;
  static const double _tailSnapDamping = 10.5;
  static const double _tailDragStiffness = 140;
  static const double _tailDragDamping = 16;

  @override
  void initState() {
    super.initState();
    final initial = widget.currentIndex.toDouble();
    _head = initial;
    _tail = initial;
    _targetPos = initial;
    _dropState = ValueNotifier(
      _DropState(head: _head, tail: _tail, pressed: false),
    );
    _ticker = createTicker(_onTick);
  }

  @override
  void didUpdateWidget(GlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex && !_isDragging) {
      _animateTo(widget.currentIndex.toDouble());
    }
  }

  void _ensureTicking() {
    if (!_ticker.isActive) {
      _lastElapsed = Duration.zero;
      _ticker.start();
    }
  }

  void _onTick(Duration elapsed) {
    final rawDt = _lastElapsed == Duration.zero
        ? 1 / 60.0
        : (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    final dt = rawDt.clamp(0.001, 0.032);

    if (!_isDragging) {
      final headForce =
          (_targetPos - _head) * _headStiffness - _headVel * _headDamping;
      _headVel += headForce * dt;
      _head += _headVel * dt;
    }

    final tailGoal = _isDragging ? _head : _targetPos;
    final tailK = _isDragging ? _tailDragStiffness : _tailSnapStiffness;
    final tailD = _isDragging ? _tailDragDamping : _tailSnapDamping;
    final tailForce = (tailGoal - _tail) * tailK - _tailVel * tailD;
    _tailVel += tailForce * dt;
    _tail += _tailVel * dt;

    _dropState.value = _DropState(
      head: _head,
      tail: _tail,
      pressed: _isDragging,
    );

    if (!_isDragging) {
      final settled = (_targetPos - _head).abs() < 0.0008 &&
          (_targetPos - _tail).abs() < 0.0008 &&
          _headVel.abs() < 0.005 &&
          _tailVel.abs() < 0.005;
      if (settled) {
        _head = _targetPos;
        _tail = _targetPos;
        _headVel = 0;
        _tailVel = 0;
        _dropState.value = _DropState(
          head: _head,
          tail: _tail,
          pressed: false,
        );
        _ticker.stop();
      }
    }
  }

  void _animateTo(double target, {double initialVelocity = 0}) {
    _targetPos = target.clamp(0.0, (widget.items.length - 1).toDouble());
    if (initialVelocity != 0) {
      _headVel = initialVelocity;
    }
    _ensureTicking();
  }

  void _onDragStart(DragStartDetails details, double itemWidth) {
    _isDragging = true;
    final maxIdx = (widget.items.length - 1).toDouble();
    final fingerPos =
        ((details.localPosition.dx / itemWidth) - 0.5).clamp(0.0, maxIdx);
    _head = fingerPos;
    _headVel = 0;
    _dropState.value = _DropState(
      head: _head,
      tail: _tail,
      pressed: true,
    );
    _ensureTicking();
  }

  void _onDragUpdate(DragUpdateDetails details, double itemWidth) {
    final maxIdx = (widget.items.length - 1).toDouble();
    final next = (_head + details.delta.dx / itemWidth).clamp(0.0, maxIdx);
    _head = next;
    _headVel = 0;
    _dropState.value = _DropState(
      head: _head,
      tail: _tail,
      pressed: true,
    );
    _ensureTicking();

    final nearest = next.round();
    if (nearest != widget.currentIndex) {
      HapticFeedback.selectionClick();
      widget.onTap(nearest);
    }
  }

  void _onDragEnd(DragEndDetails details, double itemWidth) {
    _isDragging = false;
    final maxIdx = (widget.items.length - 1).toDouble();
    final velocityItemsPerSec =
        ((details.primaryVelocity ?? 0) / itemWidth).clamp(-6.0, 6.0);
    final projected = (_head + velocityItemsPerSec * 0.08).clamp(0.0, maxIdx);
    final targetIdx = projected.round();

    if (targetIdx != widget.currentIndex) {
      HapticFeedback.selectionClick();
      widget.onTap(targetIdx);
    }
    _animateTo(
      targetIdx.toDouble(),
      initialVelocity: velocityItemsPerSec * 0.65,
    );
  }

  void _onDragCancel() {
    _isDragging = false;
    _animateTo(_head.round().toDouble());
  }

  @override
  void dispose() {
    _ticker.dispose();
    _dropState.dispose();
    super.dispose();
  }

  Widget _buildIconRow({
    required ColorScheme cs,
    required bool isLensLayer,
  }) {
    return Row(
      children: List.generate(widget.items.length, (i) {
        final item = widget.items[i];
        final isActive = i == widget.currentIndex;
        final color = isLensLayer
            ? cs.primary
            : cs.primary.withValues(alpha: isActive ? 0.0 : 0.6);

        return Expanded(
          child: Center(
            child: AnimatedNavIcon(
              icon: isLensLayer ? item.activeIcon : item.icon,
              activeIcon: item.activeIcon,
              isSelected: isLensLayer || isActive,
              color: color,
              badgeCount: item.badgeCount,
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final height = widget.isCompact ? 60.spMin : 66.spMin;
    final innerPad = 6.spMin;
    final dropRise = widget.isCompact ? 2.spMin : 3.spMin;
    final dropBottomBleed = widget.isCompact ? 0.spMin : 1.spMin;
    final lensHeight = height + dropRise + dropBottomBleed;

    return SafeArea(
      top: false,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.fromLTRB(
          widget.isCompact ? 24.spMin : 16.spMin,
          0,
          widget.isCompact ? 24.spMin : 16.spMin,
          16.spMin,
        ),
        child: LayoutBuilder(
          builder: (context, outerConstraints) {
            final innerWidth =
                math.max(0.0, outerConstraints.maxWidth - innerPad * 2);
            final itemWidth = innerWidth / widget.items.length;

            return GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: (d) => _onDragStart(d, itemWidth),
              onHorizontalDragUpdate: (d) => _onDragUpdate(d, itemWidth),
              onHorizontalDragEnd: (d) => _onDragEnd(d, itemWidth),
              onHorizontalDragCancel: _onDragCancel,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  GlassSurface(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 450),
                      curve: Curves.easeInOutCubic,
                      height: height,
                      padding: EdgeInsets.all(innerPad),
                      child: _buildIconRow(cs: cs, isLensLayer: false),
                    ),
                  ),
                  Positioned(
                    left: innerPad,
                    right: innerPad,
                    top: -dropRise,
                    height: lensHeight,
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: ValueListenableBuilder<_DropState>(
                          valueListenable: _dropState,
                          builder: (context, drop, _) {
                            final geometry = _LiquidDropGeometry.compute(
                              head: drop.head,
                              tail: drop.tail,
                              itemWidth: itemWidth,
                              canvasSize: Size(innerWidth, lensHeight),
                              pressed: drop.pressed,
                            );
                            final lensScale = drop.pressed ? 1.18 : 1.12;
                            final pivotOffset = Offset(
                              geometry.centerX - innerWidth / 2,
                              0,
                            );

                            return Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CustomPaint(
                                  size: Size(innerWidth, lensHeight),
                                  painter: _LiquidDropShadowPainter(
                                    geometry: geometry,
                                    shadowColor: cs.shadow,
                                  ),
                                ),
                                ClipPath(
                                  clipper: _LiquidDropClipper(geometry),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 5.0,
                                      sigmaY: 5.0,
                                    ),
                                    child: Container(
                                      width: innerWidth,
                                      height: lensHeight,
                                      decoration: BoxDecoration(
                                        gradient: RadialGradient(
                                          center: Alignment(
                                            ((geometry.centerX /
                                                        math.max(
                                                          1.0,
                                                          innerWidth,
                                                        )) *
                                                    2 -
                                                1),
                                            -0.35,
                                          ),
                                          radius: 0.75,
                                          colors: [
                                            cs.onPrimary.withValues(
                                              alpha: drop.pressed ? 0.34 : 0.28,
                                            ),
                                            cs.primary.withValues(
                                              alpha: drop.pressed ? 0.14 : 0.10,
                                            ),
                                            cs.onPrimary.withValues(
                                              alpha: 0.06,
                                            ),
                                          ],
                                        ),
                                      ),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            left: 0,
                                            right: 0,
                                            top: dropRise,
                                            height: height,
                                            child: Transform.scale(
                                              scale: lensScale,
                                              alignment: Alignment.center,
                                              origin: pivotOffset,
                                              child: _buildIconRow(
                                                cs: cs,
                                                isLensLayer: true,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                CustomPaint(
                                  size: Size(innerWidth, lensHeight),
                                  painter: _LiquidDropOverlayPainter(
                                    geometry: geometry,
                                    pressed: drop.pressed,
                                    highlightColor: cs.onPrimary,
                                    primaryColor: cs.primary,
                                    refractColorA: cs.primaryContainer,
                                    refractColorB: cs.secondary,
                                    borderWidth: 1.1.spMin,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: innerPad,
                    right: innerPad,
                    top: 0,
                    height: height,
                    child: Row(
                      children: List.generate(widget.items.length, (i) {
                        final item = widget.items[i];
                        return Expanded(
                          child: Semantics(
                            label: item.label,
                            selected: i == widget.currentIndex,
                            button: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(999.spMin),
                              splashColor: cs.primary.withValues(alpha: 0.06),
                              highlightColor:
                                  cs.primary.withValues(alpha: 0.03),
                              onTap: () {
                                HapticFeedback.selectionClick();
                                _animateTo(i.toDouble());
                                widget.onTap(i);
                              },
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LiquidDropGeometry {
  const _LiquidDropGeometry({
    required this.path,
    required this.left,
    required this.right,
    required this.top,
    required this.bottom,
    required this.centerX,
    required this.dropWidth,
    required this.dropHeight,
    required this.leftRadius,
    required this.rightRadius,
  });

  final Path path;
  final double left;
  final double right;
  final double top;
  final double bottom;
  final double centerX;
  final double dropWidth;
  final double dropHeight;
  final double leftRadius;
  final double rightRadius;

  static _LiquidDropGeometry compute({
    required double head,
    required double tail,
    required double itemWidth,
    required Size canvasSize,
    required bool pressed,
  }) {
    final maxWidth = canvasSize.width;
    final horizontalInset = itemWidth * 0.04;
    final rawLeft = math.min(head, tail) * itemWidth + horizontalInset;
    final rawRight = (math.max(head, tail) + 1) * itemWidth - horizontalInset;
    final left = rawLeft.clamp(-2.0, maxWidth);
    final right = rawRight.clamp(0.0, maxWidth + 2.0);

    final baseWidth = math.max(1.0, itemWidth - horizontalInset * 2);
    final dropWidth = math.max(right - left, canvasSize.height * 0.78);
    final stretch = ((dropWidth - baseWidth) / baseWidth).clamp(0.0, 1.5);
    final delta = head - tail;
    final movingRight = delta > 0.01;
    final movingLeft = delta < -0.01;

    final verticalScale = (0.72 - stretch * 0.08).clamp(0.56, 0.72);
    final pressedBoost = pressed ? 1.08 : 1.0;
    final dropHeight = (canvasSize.height * verticalScale * pressedBoost)
        .clamp(canvasSize.height * 0.54, canvasSize.height * 0.82);
    final midY = canvasSize.height / 2;
    final top = midY - dropHeight / 2;
    final bottom = midY + dropHeight / 2;

    final taper = (stretch * 0.24).clamp(0.0, 0.26);
    final fullRadius = dropHeight / 2;
    final leftRadius = movingRight ? fullRadius * (1.0 - taper) : fullRadius;
    final rightRadius = movingLeft ? fullRadius * (1.0 - taper) : fullRadius;

    final adjustedRight = left + dropWidth;
    final path = _buildPath(
      left: left,
      right: adjustedRight,
      midY: midY,
      leftRadius: leftRadius,
      rightRadius: rightRadius,
    );

    return _LiquidDropGeometry(
      path: path,
      left: left,
      right: adjustedRight,
      top: top,
      bottom: bottom,
      centerX: (left + adjustedRight) / 2,
      dropWidth: dropWidth,
      dropHeight: dropHeight,
      leftRadius: leftRadius,
      rightRadius: rightRadius,
    );
  }

  static Path _buildPath({
    required double left,
    required double right,
    required double midY,
    required double leftRadius,
    required double rightRadius,
  }) {
    final lTop = midY - leftRadius;
    final lBottom = midY + leftRadius;
    final rTop = midY - rightRadius;
    final rBottom = midY + rightRadius;

    final lCx = left + leftRadius;
    final rCx = right - rightRadius;
    final span = math.max(0.0, rCx - lCx);

    final ctrl1X = lCx + span * 0.38;
    final ctrl2X = rCx - span * 0.38;
    const k = 0.55228475;

    return Path()
      ..moveTo(lCx, lTop)
      ..cubicTo(ctrl1X, lTop, ctrl2X, rTop, rCx, rTop)
      ..cubicTo(
        rCx + rightRadius * k,
        rTop,
        right,
        midY - rightRadius * k,
        right,
        midY,
      )
      ..cubicTo(
        right,
        midY + rightRadius * k,
        rCx + rightRadius * k,
        rBottom,
        rCx,
        rBottom,
      )
      ..cubicTo(ctrl2X, rBottom, ctrl1X, lBottom, lCx, lBottom)
      ..cubicTo(
        lCx - leftRadius * k,
        lBottom,
        left,
        midY + leftRadius * k,
        left,
        midY,
      )
      ..cubicTo(
        left,
        midY - leftRadius * k,
        lCx - leftRadius * k,
        lTop,
        lCx,
        lTop,
      )
      ..close();
  }
}

class _LiquidDropClipper extends CustomClipper<Path> {
  _LiquidDropClipper(this.geometry);

  final _LiquidDropGeometry geometry;

  @override
  Path getClip(Size size) => geometry.path;

  @override
  bool shouldReclip(_LiquidDropClipper oldClipper) =>
      oldClipper.geometry.left != geometry.left ||
      oldClipper.geometry.right != geometry.right ||
      oldClipper.geometry.dropHeight != geometry.dropHeight ||
      oldClipper.geometry.leftRadius != geometry.leftRadius ||
      oldClipper.geometry.rightRadius != geometry.rightRadius;
}

class _LiquidDropShadowPainter extends CustomPainter {
  _LiquidDropShadowPainter({
    required this.geometry,
    required this.shadowColor,
  });

  final _LiquidDropGeometry geometry;
  final Color shadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPath = geometry.path.shift(const Offset(0, 6));
    final paint = Paint()
      ..color = shadowColor.withValues(alpha: 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawPath(shadowPath, paint);
  }

  @override
  bool shouldRepaint(_LiquidDropShadowPainter oldDelegate) =>
      oldDelegate.geometry.left != geometry.left ||
      oldDelegate.geometry.right != geometry.right ||
      oldDelegate.geometry.dropHeight != geometry.dropHeight ||
      oldDelegate.shadowColor != shadowColor;
}

class _LiquidDropOverlayPainter extends CustomPainter {
  _LiquidDropOverlayPainter({
    required this.geometry,
    required this.pressed,
    required this.highlightColor,
    required this.primaryColor,
    required this.refractColorA,
    required this.refractColorB,
    required this.borderWidth,
  });

  final _LiquidDropGeometry geometry;
  final bool pressed;
  final Color highlightColor;
  final Color primaryColor;
  final Color refractColorA;
  final Color refractColorB;
  final double borderWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTRB(
      geometry.left,
      geometry.top,
      geometry.right,
      geometry.bottom,
    );

    canvas.save();
    canvas.clipPath(geometry.path);

    final sheenHeight = geometry.dropHeight * 0.34;
    final sheenRect = Rect.fromLTWH(
      geometry.left + geometry.dropHeight * 0.22,
      geometry.top + borderWidth * 2.2,
      math.max(0.0, geometry.dropWidth - geometry.dropHeight * 0.44),
      sheenHeight,
    );
    if (sheenRect.width > 4) {
      final sheenPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            highlightColor.withValues(alpha: pressed ? 0.58 : 0.46),
            highlightColor.withValues(alpha: 0.0),
          ],
        ).createShader(sheenRect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(sheenRect, Radius.circular(sheenHeight / 2)),
        sheenPaint,
      );
    }

    final refractPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth * 2.6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2)
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          refractColorA.withValues(alpha: 0.42),
          highlightColor.withValues(alpha: 0.05),
          refractColorB.withValues(alpha: 0.32),
        ],
      ).createShader(rect);
    canvas.drawPath(geometry.path, refractPaint);

    final innerGlowRect = Rect.fromLTWH(
      geometry.left + geometry.dropHeight * 0.24,
      geometry.bottom - geometry.dropHeight * 0.28,
      math.max(0.0, geometry.dropWidth - geometry.dropHeight * 0.48),
      geometry.dropHeight * 0.22,
    );
    if (innerGlowRect.width > 4) {
      final innerGlowPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            highlightColor.withValues(alpha: 0.24),
            highlightColor.withValues(alpha: 0.0),
          ],
        ).createShader(innerGlowRect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          innerGlowRect,
          Radius.circular(innerGlowRect.height / 2),
        ),
        innerGlowPaint,
      );
    }

    canvas.restore();

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          highlightColor.withValues(alpha: pressed ? 0.92 : 0.78),
          primaryColor.withValues(alpha: pressed ? 0.38 : 0.28),
          highlightColor.withValues(alpha: 0.45),
        ],
      ).createShader(rect);
    canvas.drawPath(geometry.path, borderPaint);
  }

  @override
  bool shouldRepaint(_LiquidDropOverlayPainter oldDelegate) =>
      oldDelegate.geometry.left != geometry.left ||
      oldDelegate.geometry.right != geometry.right ||
      oldDelegate.geometry.dropHeight != geometry.dropHeight ||
      oldDelegate.pressed != pressed ||
      oldDelegate.highlightColor != highlightColor ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.refractColorA != refractColorA ||
      oldDelegate.refractColorB != refractColorB ||
      oldDelegate.borderWidth != borderWidth;
}
