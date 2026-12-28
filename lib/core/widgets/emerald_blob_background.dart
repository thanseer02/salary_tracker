import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Static, subtle accent-driven radial blobs behind glass surfaces.
class EmeraldBlobBackground extends StatelessWidget {
  const EmeraldBlobBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;
    final baseColor = isDark ? AppColors.bgDark : AppColors.bgLight;
    final blobSoft = colors.primaryContainer.withValues(
      alpha: isDark ? 0.45 : 0.72,
    );
    final blobAccent = colors.primary.withValues(alpha: 0.14);

    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: ColoredBox(
              color: baseColor,
              child: Stack(
                children: [
                  Positioned(
                    top: -80.spMin,
                    right: -60.spMin,
                    child: _SoftBlob(size: 260.spMin, color: blobSoft),
                  ),
                  Positioned(
                    top: 280.spMin,
                    left: -100.spMin,
                    child: _SoftBlob(size: 280.spMin, color: blobAccent),
                  ),
                  Positioned(
                    bottom: 60.spMin,
                    right: -70.spMin,
                    child: _SoftBlob(size: 220.spMin, color: blobSoft),
                  ),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _SoftBlob extends StatelessWidget {
  const _SoftBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}
