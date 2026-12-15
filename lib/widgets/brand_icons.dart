import 'package:flutter/material.dart';

class GitHubIcon extends StatelessWidget {
  final double size;
  final Color color;

  const GitHubIcon({
    super.key,
    this.size = 18,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GitHubPainter(color),
    );
  }
}

class _GitHubPainter extends CustomPainter {
  final Color color;

  const _GitHubPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    final path = Path()
      ..moveTo(12, 0.5)
      ..cubicTo(5.37, 0.5, 0, 5.87, 0, 12.5)
      ..cubicTo(0, 17.8, 3.44, 22.3, 8.21, 23.89)
      ..cubicTo(8.81, 24, 9.03, 23.63, 9.03, 23.31)
      ..cubicTo(9.03, 23.02, 9.02, 22.07, 9.02, 21.06)
      ..cubicTo(6, 21.62, 5.22, 20.32, 4.98, 19.65)
      ..cubicTo(4.84, 19.3, 4.26, 18.23, 3.75, 17.95)
      ..cubicTo(3.33, 17.72, 2.73, 17.16, 3.74, 17.15)
      ..cubicTo(4.69, 17.13, 5.37, 18.02, 5.6, 18.39)
      ..cubicTo(6.69, 20.22, 8.43, 19.7, 9.12, 19.39)
      ..cubicTo(9.23, 18.6, 9.54, 18.07, 9.89, 17.77)
      ..cubicTo(7.22, 17.47, 4.43, 16.44, 4.43, 11.85)
      ..cubicTo(4.43, 10.55, 4.89, 9.47, 5.66, 8.64)
      ..cubicTo(5.54, 8.34, 5.12, 7.11, 5.78, 5.45)
      ..cubicTo(5.78, 5.45, 6.78, 5.13, 9.07, 6.68)
      ..cubicTo(10.03, 6.41, 11.05, 6.28, 12.07, 6.28)
      ..cubicTo(13.09, 6.28, 14.11, 6.41, 15.07, 6.68)
      ..cubicTo(17.36, 5.12, 18.36, 5.45, 18.36, 5.45)
      ..cubicTo(19.02, 7.11, 18.6, 8.34, 18.48, 8.64)
      ..cubicTo(19.25, 9.47, 19.71, 10.54, 19.71, 11.85)
      ..cubicTo(19.71, 16.45, 16.91, 17.47, 14.24, 17.77)
      ..cubicTo(14.68, 18.15, 15.06, 18.88, 15.06, 20.02)
      ..cubicTo(15.06, 21.65, 15.05, 22.96, 15.05, 23.31)
      ..cubicTo(15.05, 23.63, 15.27, 24.01, 15.88, 23.89)
      ..cubicTo(20.57, 22.3, 24, 17.8, 24, 12.5)
      ..cubicTo(24, 5.87, 18.63, 0.5, 12, 0.5)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GitHubPainter oldDelegate) =>
      oldDelegate.color != color;
}

class LinkedInIcon extends StatelessWidget {
  final double size;
  final Color color;

  const LinkedInIcon({
    super.key,
    this.size = 18,
    this.color = const Color(0xFF0A66C2),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LinkedInPainter(color),
    );
  }
}

class _LinkedInPainter extends CustomPainter {
  final Color color;

  const _LinkedInPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    // Outer rounded square
    final bgRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(1, 1, 22, 22),
      const Radius.circular(4),
    );
    canvas.drawRRect(bgRect, Paint()..color = color);

    final white = Paint()..color = Colors.white;
    // Dot of 'i'
    canvas.drawCircle(const Offset(6.5, 6.8), 1.65, white);
    // Stem of 'i'
    canvas.drawRect(const Rect.fromLTWH(5.0, 9.8, 3.0, 9.2), white);

    // 'n'
    final nPath = Path()
      ..moveTo(10.4, 9.8)
      ..lineTo(13.2, 9.8)
      ..lineTo(13.2, 11.1)
      ..cubicTo(13.8, 10.1, 15.0, 9.5, 16.4, 9.5)
      ..cubicTo(18.8, 9.5, 19.6, 11.1, 19.6, 13.4)
      ..lineTo(19.6, 19.0)
      ..lineTo(16.6, 19.0)
      ..lineTo(16.6, 14.0)
      ..cubicTo(16.6, 12.7, 16.1, 12.0, 15.0, 12.0)
      ..cubicTo(13.9, 12.0, 13.4, 12.8, 13.4, 14.0)
      ..lineTo(13.4, 19.0)
      ..lineTo(10.4, 19.0)
      ..close();
    canvas.drawPath(nPath, white);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LinkedInPainter oldDelegate) =>
      oldDelegate.color != color;
}
