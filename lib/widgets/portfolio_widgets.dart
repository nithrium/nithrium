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

/// Full-bleed photorealistic section background with seamless top/bottom feathering
/// and subtle vertical parallax.
class CinematicBackdrop extends StatelessWidget {
  final String assetPath;
  final Widget child;
  final double opacity;
  final double scrollOffset;
  final double parallaxFactor;
  final double topFade;
  final double bottomFade;

  const CinematicBackdrop({
    super.key,
    required this.assetPath,
    required this.child,
    this.opacity = 0.72,
    this.scrollOffset = 0,
    this.parallaxFactor = 0.04,
    this.topFade = 0.78,
    this.bottomFade = 0.84,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.lightBackground;
    final shift = ((scrollOffset * parallaxFactor) % 60) - 30;

    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            top: -40,
            bottom: -40,
            child: IgnorePointer(
              child: RepaintBoundary(
                child: Transform.translate(
                  offset: Offset(0, shift),
                  child: Opacity(
                    opacity: isDark ? opacity : opacity * 0.28,
                    child: Image.asset(
                      assetPath,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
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
                      bg.withValues(alpha: isDark ? topFade : 0.88),
                      bg.withValues(alpha: isDark ? 0.16 : 0.68),
                      bg.withValues(alpha: isDark ? 0.20 : 0.72),
                      bg.withValues(alpha: isDark ? bottomFade : 0.92),
                    ],
                    stops: const [0.0, 0.22, 0.78, 1.0],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Editorial minimalist section header (no generic boxed badges).
class EditorialHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final bool centered;

  const EditorialHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final align =
        centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 24,
              height: 1.5,
              decoration: const BoxDecoration(gradient: AppGradients.brand),
            ),
            const SizedBox(width: 10),
            Text(
              eyebrow.toUpperCase(),
              style: AppTheme.mono(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.accent : AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: textAlign,
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: MediaQuery.of(context).size.width >= 900 ? 44 : 30,
              ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              subtitle!,
              textAlign: textAlign,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ],
    );
  }
}

/// Handcrafted translucent glass surface with specular edge highlight & optional 3D tilt.
class GlassSurface extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color glowColor;
  final double borderRadius;
  final bool enableTilt;
  final double fillOpacity;

  const GlassSurface({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(24),
    this.glowColor = AppColors.primary,
    this.borderRadius = 24,
    this.enableTilt = false,
    this.fillOpacity = 0.44,
  });

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface> {
  bool _hovered = false;
  Offset _pointer = const Offset(0.5, 0.5);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tiltX =
        widget.enableTilt && _hovered ? (_pointer.dy - 0.5) * 0.065 : 0.0;
    final tiltY =
        widget.enableTilt && _hovered ? -(_pointer.dx - 0.5) * 0.065 : 0.0;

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
        scale: _hovered ? 1.012 : 1.0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(tiltX)
            ..rotateY(tiltY),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  splashColor: widget.glowColor.withValues(alpha: 0.14),
                  highlightColor: widget.glowColor.withValues(alpha: 0.05),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    padding: widget.padding,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                AppColors.card.withValues(
                                  alpha: _hovered
                                      ? (widget.fillOpacity + 0.16)
                                          .clamp(0.0, 0.86)
                                      : widget.fillOpacity,
                                ),
                                AppColors.surface.withValues(
                                  alpha: _hovered
                                      ? (widget.fillOpacity + 0.18)
                                          .clamp(0.0, 0.88)
                                      : (widget.fillOpacity + 0.08)
                                          .clamp(0.0, 0.82),
                                ),
                              ]
                            : [
                                Colors.white.withValues(
                                  alpha: _hovered ? 0.92 : 0.78,
                                ),
                                AppColors.lightCard.withValues(alpha: 0.66),
                              ],
                      ),
                      border: Border.all(
                        color: _hovered
                            ? widget.glowColor.withValues(alpha: 0.55)
                            : (isDark
                                ? AppColors.cardBorder
                                : AppColors.lightBorder),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _hovered
                              ? widget.glowColor.withValues(alpha: 0.22)
                              : Colors.black
                                  .withValues(alpha: isDark ? 0.28 : 0.06),
                          blurRadius: _hovered ? 38 : 20,
                          offset: Offset(0, _hovered ? 14 : 8),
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

/// Sleek magnetic pill button with animated glow and subtle cursor pull.
class MagneticButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final VoidCallback onPressed;
  final bool secondary;
  final bool compact;

  const MagneticButton({
    super.key,
    required this.label,
    this.icon,
    this.iconWidget,
    required this.onPressed,
    this.secondary = false,
    this.compact = false,
  });

  @override
  State<MagneticButton> createState() => _MagneticButtonState();
}

class _MagneticButtonState extends State<MagneticButton> {
  bool _hovered = false;
  Offset _offset = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = widget.secondary
        ? (isDark ? AppColors.textPrimary : AppColors.lightTextPrimary)
        : AppColors.textPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _offset = Offset.zero;
      }),
      onHover: (e) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null && box.size.width > 0 && box.size.height > 0) {
          setState(() {
            _offset = Offset(
              (e.localPosition.dx / box.size.width - 0.5) * 7,
              (e.localPosition.dy / box.size.height - 0.5) * 5,
            );
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(_offset.dx, _offset.dy, 0),
        child: AnimatedScale(
          scale: _hovered ? 1.035 : 1.0,
          duration: const Duration(milliseconds: 180),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: widget.secondary ? null : AppGradients.button,
              color: widget.secondary
                  ? (isDark
                      ? AppColors.surface.withValues(alpha: _hovered ? 0.85 : 0.52)
                      : Colors.white.withValues(alpha: 0.85))
                  : null,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: _hovered
                    ? AppColors.accent.withValues(alpha: 0.75)
                    : (widget.secondary
                        ? (isDark
                            ? AppColors.glassHighlight
                            : AppColors.lightBorder)
                        : Colors.white.withValues(alpha: 0.18)),
                width: 1,
              ),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: (widget.secondary
                                ? AppColors.accent
                                : AppColors.primary)
                            .withValues(alpha: 0.42),
                        blurRadius: 28,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: isDark ? 0.25 : 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onPressed,
                borderRadius: BorderRadius.circular(999),
                splashColor: Colors.white.withValues(alpha: 0.18),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.compact ? 16 : 24,
                    vertical: widget.compact ? 10 : 15,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.iconWidget != null) ...[
                        widget.iconWidget!,
                        const SizedBox(width: 9),
                      ] else if (widget.icon != null) ...[
                        Icon(widget.icon, size: widget.compact ? 15 : 18, color: fg),
                        const SizedBox(width: 9),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: fg,
                          fontSize: widget.compact ? 13 : 14.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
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

/// High-contrast frosted pill suitable even over bright images.
class FrostedPill extends StatelessWidget {
  final String label;
  final Color color;
  final bool darkOverlay;

  const FrostedPill({
    super.key,
    required this.label,
    this.color = AppColors.accent,
    this.darkOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: darkOverlay
            ? AppColors.background.withValues(alpha: 0.78)
            : color.withValues(alpha: isDark ? 0.14 : 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: darkOverlay
              ? color.withValues(alpha: 0.55)
              : color.withValues(alpha: 0.28),
        ),
      ),
      child: Text(
        label,
        style: AppTheme.mono(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: darkOverlay ? AppColors.textPrimary : (isDark ? color : color.withValues(alpha: 0.92)),
        ),
      ),
    );
  }
}

/// Staggered entrance reveal.
class StaggerReveal extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const StaggerReveal({
    super.key,
    required this.child,
    this.delayMs = 0,
  });

  @override
  State<StaggerReveal> createState() => _StaggerRevealState();
}

class _StaggerRevealState extends State<StaggerReveal> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 50 + widget.delayMs), () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _shown ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : const Offset(0, 0.035),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Forward-only typewriter animation with native emoji outside ShaderMask and no trailing underscore.
class ForwardTypewriter extends StatefulWidget {
  final List<String> lines;
  final TextStyle style;
  final Gradient? gradient;
  final bool showWaveOnFirstLine;

  const ForwardTypewriter({
    super.key,
    required this.lines,
    required this.style,
    this.gradient,
    this.showWaveOnFirstLine = false,
  });

  @override
  State<ForwardTypewriter> createState() => _ForwardTypewriterState();
}

class _ForwardTypewriterState extends State<ForwardTypewriter> {
  int _lineIndex = 0;
  int _charIndex = 0;
  bool _pausing = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 58), _tick);
  }

  void _tick(Timer timer) {
    if (!mounted || widget.lines.isEmpty || _pausing) return;
    final chars = widget.lines[_lineIndex].characters;
    if (_charIndex < chars.length) {
      setState(() => _charIndex++);
    } else {
      _pausing = true;
      Future.delayed(const Duration(milliseconds: 1400), () {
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
    final chars = widget.lines[_lineIndex].characters;
    final value = chars.take(_charIndex).toString();
    final showWave = widget.showWaveOnFirstLine &&
        _lineIndex == 0 &&
        _charIndex >= chars.length;
    final fontSize = widget.style.fontSize ?? 44;

    Widget paintText(String text) {
      final w = Text(text, style: widget.style);
      if (widget.gradient == null) return w;
      return ShaderMask(
        shaderCallback: (bounds) => widget.gradient!.createShader(bounds),
        child: w,
      );
    }

    if (!showWave) {
      return paintText(value);
    }

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        paintText(value),
        Text(
          '👋',
          style: TextStyle(
            fontSize: fontSize * 0.88,
            height: 1.08,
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
