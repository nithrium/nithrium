import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedPortfolioBackground extends StatefulWidget {
  final double scrollOffset;

  const AnimatedPortfolioBackground({
    super.key,
    this.scrollOffset = 0,
  });

  @override
  State<AnimatedPortfolioBackground> createState() =>
      _AnimatedPortfolioBackgroundState();
}

class _AnimatedPortfolioBackgroundState
    extends State<AnimatedPortfolioBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _BackdropPainter(
                progress: _controller.value,
                scrollOffset: widget.scrollOffset,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  final double progress;
  final double scrollOffset;

  const _BackdropPainter({
    required this.progress,
    required this.scrollOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..color = AppColors.background,
    );

    // Subtle parallax grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.035)
      ..strokeWidth = 1;
    const step = 48.0;
    final yShift = (scrollOffset * 0.12) % step;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = -yShift; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Moving glowing gradient blobs
    final angle = progress * 2 * math.pi;
    _drawGlow(
      canvas,
      Offset(
        size.width * (0.2 + 0.08 * math.cos(angle)),
        size.height * (0.22 + 0.07 * math.sin(angle)),
      ),
      size.shortestSide * 0.48,
      AppColors.primary.withValues(alpha: 0.22),
    );
    _drawGlow(
      canvas,
      Offset(
        size.width * (0.82 + 0.07 * math.sin(angle)),
        size.height * (0.3 + 0.09 * math.cos(angle)),
      ),
      size.shortestSide * 0.44,
      AppColors.secondary.withValues(alpha: 0.18),
    );
    _drawGlow(
      canvas,
      Offset(
        size.width * (0.52 + 0.09 * math.cos(angle + 1.8)),
        size.height * (0.82 + 0.06 * math.sin(angle + 1.8)),
      ),
      size.shortestSide * 0.42,
      AppColors.accent.withValues(alpha: 0.14),
    );

    // Floating micro-particles
    final particlePaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 28; i++) {
      final seed = i * 1.618;
      final px = ((math.sin(seed * 7.3) * 0.5 + 0.5) * size.width +
              math.cos(angle + seed) * 18) %
          size.width;
      final py = ((math.cos(seed * 4.9) * 0.5 + 0.5) * size.height +
              math.sin(angle + seed) * 22) %
          size.height;
      final alpha = 0.18 + 0.25 * (0.5 + 0.5 * math.sin(angle * 2 + seed));
      particlePaint.color = (i % 3 == 0
              ? AppColors.accent
              : i % 2 == 0
                  ? AppColors.secondary
                  : AppColors.primary)
          .withValues(alpha: alpha);
      canvas.drawCircle(Offset(px, py), (i % 3) + 1.2, particlePaint);
    }
  }

  void _drawGlow(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.scrollOffset != scrollOffset;
}
