import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedPortfolioBackground extends StatefulWidget {
  final double scrollOffset;
  final Offset pointerPosition;

  const AnimatedPortfolioBackground({
    super.key,
    this.scrollOffset = 0,
    this.pointerPosition = Offset.zero,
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
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final parallaxShift = -(widget.scrollOffset * 0.08).clamp(-160.0, 0.0);

    return RepaintBoundary(
      child: IgnorePointer(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: isDark
                    ? AppGradients.aurora
                    : const LinearGradient(
                        colors: [
                          Color(0xFFF3F6FC),
                          Color(0xFFE8EFFC),
                          Color(0xFFF3F6FC),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
              ),
            ),
            // Realistic Aurora Mountains Scenery with subtle parallax
            Transform.translate(
              offset: Offset(0, parallaxShift),
              child: Opacity(
                opacity: isDark ? 0.65 : 0.20,
                child: Image.asset(
                  'assets/images/aurora_backdrop.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            // Subtle atmospheric gradient veil so text contrast stays high
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isDark
                      ? [
                          AppColors.background.withValues(alpha: 0.18),
                          AppColors.background.withValues(alpha: 0.30),
                          AppColors.background.withValues(alpha: 0.52),
                        ]
                      : [
                          AppColors.lightBackground.withValues(alpha: 0.65),
                          AppColors.lightBackground.withValues(alpha: 0.78),
                          AppColors.lightBackground.withValues(alpha: 0.88),
                        ],
                ),
              ),
            ),
            // 60 FPS Aurora rays, stars, particles & cursor glow
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _CinematicBackdropPainter(
                    progress: _controller.value,
                    scrollOffset: widget.scrollOffset,
                    pointer: widget.pointerPosition,
                    isDark: isDark,
                  ),
                  size: Size.infinite,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CinematicBackdropPainter extends CustomPainter {
  final double progress;
  final double scrollOffset;
  final Offset pointer;
  final bool isDark;

  const _CinematicBackdropPainter({
    required this.progress,
    required this.scrollOffset,
    required this.pointer,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;

    // Subtle moving aurora light rays
    _drawGlow(
      canvas,
      Offset(
        size.width * (0.18 + 0.08 * math.cos(angle)),
        size.height * (0.2 + 0.06 * math.sin(angle)),
      ),
      size.shortestSide * 0.52,
      AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.08),
    );
    _drawGlow(
      canvas,
      Offset(
        size.width * (0.82 + 0.07 * math.sin(angle)),
        size.height * (0.28 + 0.08 * math.cos(angle)),
      ),
      size.shortestSide * 0.48,
      AppColors.secondary.withValues(alpha: isDark ? 0.16 : 0.06),
    );
    _drawGlow(
      canvas,
      Offset(
        size.width * (0.5 + 0.08 * math.cos(angle + 1.9)),
        size.height * (0.78 + 0.06 * math.sin(angle + 1.9)),
      ),
      size.shortestSide * 0.45,
      AppColors.accent.withValues(alpha: isDark ? 0.14 : 0.05),
    );

    // Subtle cursor follower ambient light
    if (pointer != Offset.zero) {
      _drawGlow(
        canvas,
        pointer,
        220,
        AppColors.sky.withValues(alpha: isDark ? 0.09 : 0.06),
      );
    }

    // Stars & floating particles
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 34; i++) {
      final seed = i * 1.618;
      final px = ((math.sin(seed * 7.3) * 0.5 + 0.5) * size.width +
              math.cos(angle + seed) * 14) %
          size.width;
      final py = ((math.cos(seed * 4.9) * 0.5 + 0.5) * size.height +
              math.sin(angle + seed) * 18 -
              (scrollOffset * 0.03)) %
          size.height;
      final alpha = (isDark ? 0.22 : 0.14) +
          0.24 * (0.5 + 0.5 * math.sin(angle * 2 + seed));
      starPaint.color = (i % 3 == 0
              ? AppColors.sky
              : i % 2 == 0
                  ? AppColors.secondary
                  : AppColors.accent)
          .withValues(alpha: alpha);
      canvas.drawCircle(Offset(px, py), (i % 3) * 0.7 + 1.0, starPaint);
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
  bool shouldRepaint(covariant _CinematicBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.scrollOffset != scrollOffset ||
      oldDelegate.pointer != pointer ||
      oldDelegate.isDark != isDark;
}
