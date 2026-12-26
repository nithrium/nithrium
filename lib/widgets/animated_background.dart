import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ambient starfield, aurora rays, and interactive cursor spotlight layered above section scenery.
class AmbientAtmosphereLayer extends StatefulWidget {
  final Offset pointerPosition;
  final double scrollOffset;

  const AmbientAtmosphereLayer({
    super.key,
    required this.pointerPosition,
    required this.scrollOffset,
  });

  @override
  State<AmbientAtmosphereLayer> createState() => _AmbientAtmosphereLayerState();
}

class _AmbientAtmosphereLayerState extends State<AmbientAtmosphereLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => CustomPaint(
            painter: _AtmospherePainter(
              progress: _ctrl.value,
              pointer: widget.pointerPosition,
              scrollOffset: widget.scrollOffset,
              isDark: isDark,
            ),
            size: Size.infinite,
          ),
        ),
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  final double progress;
  final Offset pointer;
  final double scrollOffset;
  final bool isDark;

  const _AtmospherePainter({
    required this.progress,
    required this.pointer,
    required this.scrollOffset,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;

    // Interactive mouse-follow spotlight
    if (pointer != Offset.zero) {
      _glow(
        canvas,
        pointer,
        290,
        AppColors.accent.withValues(alpha: isDark ? 0.11 : 0.06),
      );
      _glow(
        canvas,
        pointer,
        140,
        AppColors.primary.withValues(alpha: isDark ? 0.08 : 0.04),
      );
    }

    // Subtle floating starlight particles
    final p = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 32; i++) {
      final s = i * 1.6180339;
      final x = ((math.sin(s * 9.7) * 0.5 + 0.5) * size.width +
              math.cos(angle + s) * 16) %
          size.width;
      final y = ((math.cos(s * 5.3) * 0.5 + 0.5) * size.height +
              math.sin(angle + s) * 20 -
              (scrollOffset * 0.04)) %
          size.height;
      final alpha = (isDark ? 0.20 : 0.10) +
          0.26 * (0.5 + 0.5 * math.sin(angle * 2.2 + s));
      p.color = (i % 3 == 0
              ? AppColors.accent
              : i % 2 == 0
                  ? AppColors.primary
                  : AppColors.secondary)
          .withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), (i % 3) * 0.6 + 0.9, p);
    }
  }

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter old) =>
      old.progress != progress ||
      old.pointer != pointer ||
      old.scrollOffset != scrollOffset ||
      old.isDark != isDark;
}
