import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

Future<void> launchExternalUrl(String url) async {
  if (url.trim().isEmpty) return;
  final uri = Uri.tryParse(url.trim());
  if (uri != null) {
    await launchUrl(uri, mode: LaunchMode.platformDefault);
  }
}

class SectionScenery extends StatelessWidget {
  final String assetPath;
  final Widget child;
  final double opacity;

  const SectionScenery({
    super.key,
    required this.assetPath,
    required this.child,
    this.opacity = 0.28,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.lightBackground;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: isDark ? opacity : opacity * 0.35,
              child: Image.asset(
                assetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    bg.withValues(alpha: 0.92),
                    bg.withValues(alpha: 0.45),
                    bg.withValues(alpha: 0.45),
                    bg.withValues(alpha: 0.94),
                  ],
                  stops: const [0.0, 0.22, 0.78, 1.0],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String tag;
  final String title;
  final String? subtitle;
  final bool centered;

  const SectionHeader({
    super.key,
    required this.tag,
    required this.title,
    this.subtitle,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: isDark ? 0.22 : 0.12),
                AppColors.secondary.withValues(alpha: isDark ? 0.16 : 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.45),
            ),
          ),
          child: Text(
            tag,
            style: AppTheme.mono(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.sky : AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Text(
              subtitle!,
              textAlign: centered ? TextAlign.center : TextAlign.start,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ],
    );
  }
}

class TechBadge extends StatelessWidget {
  final String label;
  final Color color;

  const TechBadge({
    super.key,
    required this.label,
    this.color = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.12 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Text(
        label,
        style: AppTheme.mono(
          fontSize: 11.5,
          color: isDark ? color : color.withValues(alpha: 0.9),
        ),
      ),
    );
  }
}

class GlassHoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color glowColor;
  final bool enableTilt;

  const GlassHoverCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(24),
    this.glowColor = AppColors.primary,
    this.enableTilt = false,
  });

  @override
  State<GlassHoverCard> createState() => _GlassHoverCardState();
}

class _GlassHoverCardState extends State<GlassHoverCard> {
  bool _hovered = false;
  Offset _pointer = const Offset(0.5, 0.5);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tiltX =
        widget.enableTilt && _hovered ? (_pointer.dy - 0.5) * 0.08 : 0.0;
    final tiltY =
        widget.enableTilt && _hovered ? -(_pointer.dx - 0.5) * 0.08 : 0.0;

    return MouseRegion(
      cursor:
          widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pointer = const Offset(0.5, 0.5);
      }),
      onHover: widget.enableTilt
          ? (event) {
              final box = context.findRenderObject() as RenderBox?;
              if (box != null && box.size.width > 0 && box.size.height > 0) {
                setState(() {
                  _pointer = Offset(
                    (event.localPosition.dx / box.size.width).clamp(0.0, 1.0),
                    (event.localPosition.dy / box.size.height).clamp(0.0, 1.0),
                  );
                });
              }
            }
          : null,
      child: AnimatedScale(
        scale: _hovered ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(tiltX)
            ..rotateY(tiltY),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(22),
                  splashColor: widget.glowColor.withValues(alpha: 0.16),
                  highlightColor: widget.glowColor.withValues(alpha: 0.06),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: widget.padding,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [
                                AppColors.card
                                    .withValues(alpha: _hovered ? 0.88 : 0.72),
                                AppColors.surface.withValues(alpha: 0.82),
                              ]
                            : [
                                Colors.white
                                    .withValues(alpha: _hovered ? 0.96 : 0.84),
                                AppColors.lightCard.withValues(alpha: 0.72),
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: _hovered
                            ? widget.glowColor.withValues(alpha: 0.72)
                            : (isDark
                                ? AppColors.glassBorder
                                : AppColors.lightBorder),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _hovered
                              ? widget.glowColor.withValues(alpha: 0.24)
                              : Colors.black
                                  .withValues(alpha: isDark ? 0.34 : 0.07),
                          blurRadius: _hovered ? 34 : 18,
                          offset: Offset(0, _hovered ? 12 : 6),
                        ),
                      ],
                    ),
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GradientButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool outlined;

  const GradientButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.outlined = false,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton> {
  bool _hovered = false;
  Offset _magnetic = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = widget.outlined
        ? (isDark ? AppColors.textPrimary : AppColors.lightTextPrimary)
        : Colors.white;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _magnetic = Offset.zero;
      }),
      onHover: (event) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null && box.size.width > 0 && box.size.height > 0) {
          final dx = (event.localPosition.dx / box.size.width - 0.5) * 6;
          final dy = (event.localPosition.dy / box.size.height - 0.5) * 4;
          setState(() => _magnetic = Offset(dx, dy));
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        transform: Matrix4.translationValues(_magnetic.dx, _magnetic.dy, 0),
        child: AnimatedScale(
          scale: _hovered ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              gradient: widget.outlined ? null : AppGradients.button,
              color: widget.outlined
                  ? (isDark
                      ? AppColors.card.withValues(alpha: _hovered ? 0.92 : 0.65)
                      : Colors.white.withValues(alpha: 0.9))
                  : null,
              borderRadius: BorderRadius.circular(14),
              border: widget.outlined
                  ? Border.all(
                      color: _hovered
                          ? AppColors.accent.withValues(alpha: 0.8)
                          : (isDark
                              ? AppColors.glassBorder
                              : AppColors.lightBorder),
                      width: 1.3,
                    )
                  : null,
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: (widget.outlined
                                ? AppColors.accent
                                : AppColors.primary)
                            .withValues(alpha: 0.42),
                        blurRadius: 26,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: isDark ? 0.28 : 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onPressed,
                borderRadius: BorderRadius.circular(14),
                splashColor: Colors.white.withValues(alpha: 0.22),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: 18, color: textColor),
                      const SizedBox(width: 10),
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RevealSection extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const RevealSection({
    super.key,
    required this.child,
    this.delayMs = 0,
  });

  @override
  State<RevealSection> createState() => _RevealSectionState();
}

class _RevealSectionState extends State<RevealSection> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 60 + widget.delayMs), () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.04),
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

class TerminalTypingText extends StatefulWidget {
  final List<String> lines;
  final TextStyle style;
  final Gradient? textGradient;
  final bool showWaveOnFirstLine;

  const TerminalTypingText({
    super.key,
    required this.lines,
    required this.style,
    this.textGradient,
    this.showWaveOnFirstLine = false,
  });

  @override
  State<TerminalTypingText> createState() => _TerminalTypingTextState();
}

class _TerminalTypingTextState extends State<TerminalTypingText> {
  int _lineIndex = 0;
  int _charIndex = 0;
  bool _pausing = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 60), _tick);
  }

  void _tick(Timer timer) {
    if (!mounted || widget.lines.isEmpty || _pausing) return;
    final currentChars = widget.lines[_lineIndex].characters;
    if (_charIndex < currentChars.length) {
      setState(() => _charIndex++);
    } else {
      _pausing = true;
      Future.delayed(const Duration(milliseconds: 1300), () {
        if (mounted) {
          setState(() {
            _pausing = false;
            _charIndex = 0;
            _lineIndex = (_lineIndex + 1) % widget.lines.length;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentChars = widget.lines[_lineIndex].characters;
    final text = currentChars.take(_charIndex).toString();
    final showWave = widget.showWaveOnFirstLine &&
        _lineIndex == 0 &&
        _charIndex >= currentChars.length;
    final fontSize = widget.style.fontSize ?? 32;

    Widget buildStyledText(String value) {
      final textWidget = Text(value, style: widget.style);
      if (widget.textGradient == null) return textWidget;
      return ShaderMask(
        shaderCallback: (bounds) => widget.textGradient!.createShader(bounds),
        child: textWidget,
      );
    }

    if (!showWave) {
      return buildStyledText(text);
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 10,
      children: [
        buildStyledText(text),
        Text(
          '👋',
          style: TextStyle(
            fontSize: fontSize * 0.92,
            height: 1.1,
            fontFamily: 'Segoe UI Emoji',
            fontFamilyFallback: const [
              'Apple Color Emoji',
              'Noto Color Emoji',
              'sans-serif',
            ],
          ),
        ),
      ],
    );
  }
}
