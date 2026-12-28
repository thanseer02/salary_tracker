import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

class AnimatedNavIcon extends StatefulWidget {
  const AnimatedNavIcon({
    super.key,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.color,
    this.badgeCount = 0,
    this.shakeDuration = const Duration(milliseconds: 400),
    this.shakeAngle = 0.12,
  });

  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final Color color;
  final int badgeCount;
  final Duration shakeDuration;
  final double shakeAngle;

  @override
  State<AnimatedNavIcon> createState() => _AnimatedNavIconState();
}

class _AnimatedNavIconState extends State<AnimatedNavIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.shakeDuration,
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedNavIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isSelected && widget.isSelected) {
      if (!MediaQuery.disableAnimationsOf(context)) {
        HapticFeedback.selectionClick();
        _controller.forward(from: 0);
      }
    } else if (oldWidget.isSelected && !widget.isSelected) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context).textTheme.labelSmall;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return RepaintBoundary(
      child: SizedBox(
        width: 24.spMin,
        height: 24.spMin,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                if (disableAnimations || _controller.isDismissed) {
                  return child!;
                }
                final t = _controller.value;
                final decay = 1.0 - t;
                final angle =
                    math.sin(t * math.pi * 4) * widget.shakeAngle * decay;
                return Transform.rotate(angle: angle, child: child);
              },
              child: AnimatedSwitcher(
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 150),
                transitionBuilder: (child, anim) =>
                    FadeTransition(opacity: anim, child: child),
                child: Icon(
                  widget.isSelected ? widget.activeIcon : widget.icon,
                  key: ValueKey<bool>(widget.isSelected),
                  size: 20.spMin,
                  color: widget.color,
                ),
              ),
            ),
            if (widget.badgeCount > 0)
              Positioned(
                top: -4.spMin,
                right: -8.spMin,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 5.spMin,
                    vertical: 1.spMin,
                  ),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${widget.badgeCount}',
                    style: labelStyle?.copyWith(
                      color: cs.onPrimary,
                      fontSize: 10.spMin,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
