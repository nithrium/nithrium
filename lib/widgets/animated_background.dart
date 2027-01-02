import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Ultra-light precision CAD atmosphere overlay: pointer-following hairline
/// crosshair, localized drafting dot illumination, and micro scroll-linked edge
/// ruler ticks. Repaints strictly on pointer, scroll, or theme changes (zero
/// idle CPU spin, zero neon orbs).
class DraftingAtmosphereLayer extends StatelessWidget {
  final Offset pointerPosition;
  final double scrollOffset;
  final bool showCrosshair;
  final bool showDotIllumination;
  final bool showMarginRuler;

  const DraftingAtmosphereLayer({
    super.key,
    required this.pointerPosition,
    required this.scrollOffset,
    this.showCrosshair = true,
    this.showDotIllumination = true,
    this.showMarginRuler = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return RepaintBoundary(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _DraftingAtmospherePainter(
            pointer: pointerPosition,
            scrollOffset: scrollOffset,
            isDark: isDark,
            showCrosshair: showCrosshair,
            showDotIllumination: showDotIllumination,
            showMarginRuler: showMarginRuler,
          ),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _DraftingAtmospherePainter extends CustomPainter {
  final Offset pointer;
  final double scrollOffset;
  final bool isDark;
  final bool showCrosshair;
  final bool showDotIllumination;
  final bool showMarginRuler;

  const _DraftingAtmospherePainter({
    required this.pointer,
    required this.scrollOffset,
    required this.isDark,
    required this.showCrosshair,
    required this.showDotIllumination,
    required this.showMarginRuler,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final hasPointer = pointer != Offset.zero &&
        pointer.dx >= 0 &&
        pointer.dy >= 0 &&
        pointer.dx <= size.width &&
        pointer.dy <= size.height;

    if (showMarginRuler && size.width >= 960) {
      _paintMarginRuler(canvas, size);
    }

    if (!hasPointer) return;

    if (showDotIllumination) {
      _paintLocalDots(canvas, size);
    }

    if (showCrosshair) {
      _paintPointerCrosshair(canvas, size);
    }
  }

  void _paintLocalDots(Canvas canvas, Size size) {
    const step = 48.0;
    const radius = 156.0;
    final shiftY = (scrollOffset * 0.05) % step;

    final startX = (((pointer.dx - radius) / step).floor() * step) + step * 0.5;
    final endX = math.min(size.width, pointer.dx + radius);
    final startY =
        (((pointer.dy - radius + shiftY) / step).floor() * step) +
            step * 0.5 -
            shiftY;
    final endY = math.min(size.height, pointer.dy + radius);

    final paint = Paint()..style = PaintingStyle.fill;
    for (double x = math.max(0.0, startX); x <= endX; x += step) {
      for (double y = math.max(0.0, startY); y <= endY; y += step) {
        final dist = (Offset(x, y) - pointer).distance;
        if (dist > radius) continue;
        final t = 1.0 - (dist / radius);
        final alpha = t * t * (isDark ? 0.34 : 0.28);
        paint.color = AppColors.primary.withValues(alpha: alpha);
        final s = 1.5 + t * 1.3;
        canvas.drawRect(
          Rect.fromCenter(center: Offset(x, y), width: s, height: s),
          paint,
        );
      }
    }
  }

  void _paintPointerCrosshair(Canvas canvas, Size size) {
    final px = pointer.dx.floorToDouble() + 0.5;
    final py = pointer.dy.floorToDouble() + 0.5;
    final guideColor = (isDark ? AppColors.textMuted : AppColors.lightTextMuted)
        .withValues(alpha: isDark ? 0.08 : 0.07);
    final linePaint = Paint()
      ..color = guideColor
      ..strokeWidth = 1.0;

    // Faint full-axis guides with a short reticle gap at cursor
    const gap = 14.0;
    if (px > gap) {
      canvas.drawLine(Offset(0, py), Offset(px - gap, py), linePaint);
    }
    if (px + gap < size.width) {
      canvas.drawLine(Offset(px + gap, py), Offset(size.width, py), linePaint);
    }
    if (py > gap) {
      canvas.drawLine(Offset(px, 0), Offset(px, py - gap), linePaint);
    }
    if (py + gap < size.height) {
      canvas.drawLine(Offset(px, py + gap), Offset(px, size.height), linePaint);
    }

    // Subtle precision reticle ticks in Signal Orange
    final reticlePaint = Paint()
      ..color = AppColors.primary.withValues(alpha: isDark ? 0.32 : 0.28)
      ..strokeWidth = 1.0;
    const arm = 7.0;
    canvas.drawLine(Offset(px - arm, py), Offset(px + arm, py), reticlePaint);
    canvas.drawLine(Offset(px, py - arm), Offset(px, py + arm), reticlePaint);
  }

  void _paintMarginRuler(Canvas canvas, Size size) {
    const tickSpacing = 24.0;
    final offsetY = (scrollOffset * 0.18) % tickSpacing;
    final baseColor = (isDark ? AppColors.textMuted : AppColors.lightTextMuted)
        .withValues(alpha: isDark ? 0.22 : 0.26);
    final tickPaint = Paint()
      ..color = baseColor
      ..strokeWidth = 1.0;

    int idx = ((scrollOffset * 0.18) / tickSpacing).floor();
    for (double y = -offsetY; y <= size.height; y += tickSpacing) {
      if (y >= 0) {
        final py = y.floorToDouble() + 0.5;
        final isMajor = idx % 5 == 0;
        final len = isMajor ? 10.0 : 4.5;
        // Left margin vernier tick
        canvas.drawLine(Offset(0, py), Offset(len, py), tickPaint);
        // Right margin vernier tick
        canvas.drawLine(
          Offset(size.width - len, py),
          Offset(size.width, py),
          tickPaint,
        );
      }
      idx++;
    }
  }

  @override
  bool shouldRepaint(covariant _DraftingAtmospherePainter old) =>
      old.pointer != pointer ||
      (old.scrollOffset - scrollOffset).abs() > 0.5 ||
      old.isDark != isDark ||
      old.showCrosshair != showCrosshair ||
      old.showDotIllumination != showDotIllumination ||
      old.showMarginRuler != showMarginRuler;
}
