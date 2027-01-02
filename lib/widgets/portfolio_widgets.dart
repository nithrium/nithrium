import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';

/// Launches an external URL using platform default handling.
Future<void> launchExternalUrl(String url) async {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return;
  final uri = Uri.tryParse(trimmed);
  if (uri != null) {
    await launchUrl(uri, mode: LaunchMode.platformDefault);
  }
}

/// Procedural architectural drafting surface with subtle dot/grid lines,
/// scroll-parallax registration crosshairs, and an optional faint tint band.
/// Zero heavy backdrop photos; crisp adaptation to both Light and Dark modes.
class DraftingCanvas extends StatelessWidget {
  final Widget child;
  final double scrollOffset;
  final bool showGrid;
  final Color? tint;
  final bool showDots;
  final bool showCrosshairs;
  final double gridSpacing;
  final double parallaxFactor;
  final bool showAccentBand;

  const DraftingCanvas({
    super.key,
    required this.child,
    this.scrollOffset = 0,
    this.showGrid = true,
    this.tint,
    this.showDots = true,
    this.showCrosshairs = true,
    this.gridSpacing = 48,
    this.parallaxFactor = 0.05,
    this.showAccentBand = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final baseColor = AppColors.bgOf(context);
    final bandTint = tint ?? AppColors.secondary;

    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: baseColor,
                    gradient: (showAccentBand || tint != null)
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              bandTint.withValues(alpha: isDark ? 0.06 : 0.035),
                              baseColor.withValues(alpha: 0.0),
                              bandTint.withValues(alpha: isDark ? 0.035 : 0.02),
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          )
                        : null,
                  ),
                  child: (showGrid || showDots || showCrosshairs)
                      ? CustomPaint(
                          painter: _DraftingGridPainter(
                            isDark: isDark,
                            scrollOffset: scrollOffset,
                            gridSpacing: gridSpacing,
                            parallaxFactor: parallaxFactor,
                            showLines: showGrid,
                            showDots: showDots,
                            showCrosshairs: showCrosshairs,
                            accentColor: tint ?? AppColors.primary,
                          ),
                        )
                      : null,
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

class _DraftingGridPainter extends CustomPainter {
  final bool isDark;
  final double scrollOffset;
  final double gridSpacing;
  final double parallaxFactor;
  final bool showLines;
  final bool showDots;
  final bool showCrosshairs;
  final Color accentColor;

  const _DraftingGridPainter({
    required this.isDark,
    required this.scrollOffset,
    required this.gridSpacing,
    required this.parallaxFactor,
    required this.showLines,
    required this.showDots,
    required this.showCrosshairs,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final step = gridSpacing.clamp(24.0, 128.0);
    final shiftY = (scrollOffset * parallaxFactor) % step;
    final majorStep = step * 4;
    final majorShiftY = (scrollOffset * parallaxFactor * 1.15) % majorStep;

    // Very faint architectural drafting rules (every major cell for restraint)
    if (showLines) {
      final linePaint = Paint()
        ..color = (isDark ? AppColors.cardBorder : AppColors.lightBorder)
            .withValues(alpha: isDark ? 0.42 : 0.45)
        ..strokeWidth = 1.0;

      for (double x = 0; x <= size.width; x += majorStep) {
        final px = x.floorToDouble() + 0.5;
        canvas.drawLine(Offset(px, 0), Offset(px, size.height), linePaint);
      }
      for (double y = -majorShiftY; y <= size.height; y += majorStep) {
        if (y < 0) continue;
        final py = y.floorToDouble() + 0.5;
        canvas.drawLine(Offset(0, py), Offset(size.width, py), linePaint);
      }
    }

    // Fine drafting dot matrix at grid intersections
    if (showDots) {
      final dotPaint = Paint()
        ..color = (isDark ? AppColors.textMuted : AppColors.lightTextMuted)
            .withValues(alpha: isDark ? 0.16 : 0.22)
        ..style = PaintingStyle.fill;
      for (double x = step * 0.5; x < size.width; x += step) {
        for (double y = (step * 0.5) - shiftY; y < size.height; y += step) {
          if (y < 0) continue;
          canvas.drawRect(Rect.fromLTWH(x - 0.5, y - 0.5, 1.5, 1.5), dotPaint);
        }
      }
    }

    // Subtle registration `+` crosshairs at major intersections
    if (showCrosshairs) {
      final crossPaint = Paint()
        ..color = (isDark ? AppColors.glassHighlight : const Color(0xFFB6B6AA))
            .withValues(alpha: isDark ? 0.65 : 0.7)
        ..strokeWidth = 1.0;
      final accentTickPaint = Paint()
        ..color = accentColor.withValues(alpha: isDark ? 0.55 : 0.5)
        ..strokeWidth = 1.0;

      int colIdx = 0;
      for (double x = 0; x <= size.width; x += majorStep) {
        final px = x.floorToDouble() + 0.5;
        int rowIdx = 0;
        for (double y = -majorShiftY; y <= size.height; y += majorStep) {
          if (y >= 0) {
            final py = y.floorToDouble() + 0.5;
            final isAccentNode = (colIdx + rowIdx) % 5 == 1 && colIdx > 0;
            final p = isAccentNode ? accentTickPaint : crossPaint;
            const arm = 4.5;
            canvas.drawLine(Offset(px - arm, py), Offset(px + arm, py), p);
            canvas.drawLine(Offset(px, py - arm), Offset(px, py + arm), p);
          }
          rowIdx++;
        }
        colIdx++;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DraftingGridPainter old) =>
      old.isDark != isDark ||
      (old.scrollOffset - scrollOffset).abs() > 0.5 ||
      old.gridSpacing != gridSpacing ||
      old.showLines != showLines ||
      old.showDots != showDots ||
      old.showCrosshairs != showCrosshairs ||
      old.accentColor != accentColor;
}

/// Swiss typographic section header with Signal Orange square marker,
/// uppercase JetBrains Mono eyebrow, bold Space Grotesk title, optional
/// subtitle, and optional right-side metadata widget.
class BlueprintHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool centered;
  final String? indexLabel;
  final Color? accentColor;

  const BlueprintHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
    this.centered = false,
    this.indexLabel,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final markerColor = accentColor ?? AppColors.primary;
    final align =
        centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;
    final screenWidth = MediaQuery.of(context).size.width;
    final titleSize = screenWidth >= 960
        ? 44.0
        : screenWidth >= 600
            ? 36.0
            : 29.0;

    final mainColumn = Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: markerColor,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 10),
            if (indexLabel != null && indexLabel!.isNotEmpty) ...[
              Text(
                indexLabel!,
                style: AppTheme.mono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMutedOf(context),
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '/',
                style: AppTheme.mono(
                  fontSize: 11.5,
                  color: AppColors.borderOf(context),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              eyebrow.toUpperCase(),
              style: AppTheme.mono(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: markerColor,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: textAlign,
          style: AppTheme.heading(
            fontSize: titleSize,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryOf(context),
            letterSpacing: titleSize >= 40 ? -1.4 : -0.9,
            height: 1.08,
          ),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(
              subtitle!,
              textAlign: textAlign,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondaryOf(context),
                  ),
            ),
          ),
        ],
      ],
    );

    if (trailing == null) return mainColumn;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (centered || constraints.maxWidth < 720) {
          return Column(
            crossAxisAlignment: align,
            mainAxisSize: MainAxisSize.min,
            children: [
              mainColumn,
              const SizedBox(height: 18),
              trailing!,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: mainColumn),
            const SizedBox(width: 24),
            trailing!,
          ],
        );
      },
    );
  }
}

/// Crisp 1px bordered architectural card with sharp 10-14px radius,
/// subtle mechanical hover lift, optional top accent bar, and corner ticks.
/// Deliberately avoids blurry glassmorphism.
class SheetCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? accentColor;
  final bool elevated;
  final double borderRadius;
  final bool showTopAccentBar;
  final bool showCornerTicks;
  final Color? backgroundColor;

  const SheetCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(24),
    this.accentColor,
    this.elevated = false,
    this.borderRadius = 12,
    this.showTopAccentBar = false,
    this.showCornerTicks = true,
    this.backgroundColor,
  });

  @override
  State<SheetCard> createState() => _SheetCardState();
}

class _SheetCardState extends State<SheetCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final accent = widget.accentColor ?? AppColors.primary;
    final baseBorder = AppColors.borderOf(context);
    final fillColor = widget.backgroundColor ??
        (widget.elevated
            ? AppColors.surfaceOf(context)
            : (isDark ? AppColors.surface : AppColors.lightSurface));

    final isInteractive = widget.onTap != null;
    final lift = (_hovered && isInteractive) ? -2.5 : (_hovered ? -1.0 : 0.0);

    final borderColor = _hovered
        ? (isInteractive ? accent : AppColors.strongBorderOf(context))
        : baseBorder;

    final boxShadows = widget.elevated || _hovered
        ? [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isDark
                    ? (_hovered ? 0.38 : 0.24)
                    : (_hovered ? 0.08 : 0.04),
              ),
              blurRadius: _hovered ? 16 : 8,
              offset: Offset(0, _hovered ? 6 : 2),
            ),
          ]
        : const <BoxShadow>[];

    final content = widget.showTopAccentBar
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                height: 2,
                color: _hovered ? accent : accent.withValues(alpha: 0.65),
              ),
              Padding(padding: widget.padding, child: widget.child),
            ],
          )
        : Padding(padding: widget.padding, child: widget.child);

    return MouseRegion(
      cursor: isInteractive ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, lift, 0),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(color: borderColor, width: 1),
          boxShadow: boxShadows,
        ),
        child: CustomPaint(
          foregroundPainter: widget.showCornerTicks
              ? _CornerTicksPainter(
                  color: _hovered
                      ? accent
                      : AppColors.strongBorderOf(context)
                          .withValues(alpha: isDark ? 0.5 : 0.45),
                  radius: widget.borderRadius,
                  visible: _hovered || widget.elevated,
                  tickLength: _hovered ? 9.0 : 6.0,
                )
              : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              widget.borderRadius > 1 ? widget.borderRadius - 1 : 0,
            ),
            child: Material(
              color: Colors.transparent,
              child: isInteractive
                  ? InkWell(
                      onTap: widget.onTap,
                      splashColor: accent.withValues(alpha: 0.08),
                      highlightColor: accent.withValues(alpha: 0.04),
                      child: content,
                    )
                  : content,
            ),
          ),
        ),
      ),
    );
  }
}

class _CornerTicksPainter extends CustomPainter {
  final Color color;
  final double radius;
  final bool visible;
  final double tickLength;

  const _CornerTicksPainter({
    required this.color,
    required this.radius,
    required this.visible,
    required this.tickLength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible || size.width < 28 || size.height < 28) return;
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    const inset = 6.0;
    final len = tickLength;
    // Top-left L tick
    canvas.drawLine(
      const Offset(inset, inset + 0.5),
      Offset(inset + len, inset + 0.5),
      p,
    );
    canvas.drawLine(
      const Offset(inset + 0.5, inset),
      Offset(inset + 0.5, inset + len),
      p,
    );
    // Bottom-right L tick
    canvas.drawLine(
      Offset(size.width - inset, size.height - inset - 0.5),
      Offset(size.width - inset - len, size.height - inset - 0.5),
      p,
    );
    canvas.drawLine(
      Offset(size.width - inset - 0.5, size.height - inset),
      Offset(size.width - inset - 0.5, size.height - inset - len),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerTicksPainter old) =>
      old.color != color ||
      old.visible != visible ||
      old.tickLength != tickLength ||
      old.radius != radius;
}

/// Tactile hardware-inspired action button with crisp 1px edge,
/// subtle mechanical hover/press offset, and Signal Orange / Ink / Hairline variants.
class TacticalButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Widget? iconWidget;
  final VoidCallback? onPressed;
  final bool secondary;
  final bool inkStyle;
  final bool compact;
  final bool fullWidth;
  final bool trailingArrow;

  const TacticalButton({
    super.key,
    required this.label,
    this.icon,
    this.iconWidget,
    required this.onPressed,
    this.secondary = false,
    this.inkStyle = false,
    this.compact = false,
    this.fullWidth = false,
    this.trailingArrow = false,
  });

  @override
  State<TacticalButton> createState() => _TacticalButtonState();
}

class _TacticalButtonState extends State<TacticalButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final enabled = widget.onPressed != null;
    final radius = widget.compact ? 7.0 : 8.0;

    Color bgColor;
    Color fgColor;
    Color borderColor;

    if (widget.secondary) {
      bgColor = _hovered && enabled
          ? AppColors.recessedOf(context)
          : AppColors.surfaceOf(context);
      fgColor = AppColors.textPrimaryOf(context);
      borderColor = _hovered && enabled
          ? AppColors.strongBorderOf(context)
          : AppColors.borderOf(context);
    } else if (widget.inkStyle) {
      if (isDark) {
        bgColor = _hovered && enabled
            ? const Color(0xFFFFFFFF)
            : AppColors.textPrimary;
        fgColor = AppColors.background;
        borderColor = bgColor;
      } else {
        bgColor = _hovered && enabled
            ? const Color(0xFF262624)
            : AppColors.lightTextPrimary;
        fgColor = AppColors.lightSurface;
        borderColor = bgColor;
      }
    } else {
      bgColor = _hovered && enabled
          ? AppColors.primaryHover
          : AppColors.primary;
      fgColor = const Color(0xFFFFFFFF);
      borderColor = _hovered && enabled
          ? AppColors.primaryHover
          : const Color(0xFFC93D10);
    }

    if (!enabled) {
      bgColor = bgColor.withValues(alpha: 0.45);
      fgColor = fgColor.withValues(alpha: 0.55);
      borderColor = borderColor.withValues(alpha: 0.4);
    }

    final translateY = !enabled
        ? 0.0
        : _pressed
            ? 1.0
            : (_hovered ? -1.5 : 0.0);

    final shadowOffset = _pressed ? 0.5 : (_hovered ? 3.0 : 1.5);

    final inner = Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.iconWidget != null) ...[
          widget.iconWidget!,
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          Icon(
            widget.icon,
            size: widget.compact ? 14.5 : 16.5,
            color: fgColor,
          ),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: TextStyle(
            color: fgColor,
            fontSize: widget.compact ? 12.5 : 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
            height: 1.0,
          ),
        ),
        if (widget.trailingArrow) ...[
          const SizedBox(width: 6),
          Icon(
            Icons.arrow_outward_rounded,
            size: widget.compact ? 13.5 : 15,
            color: fgColor.withValues(alpha: 0.85),
          ),
        ],
      ],
    );

    return MouseRegion(
      cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, translateY, 0),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: widget.secondary
                          ? Colors.black.withValues(alpha: isDark ? 0.35 : 0.08)
                          : (widget.inkStyle
                              ? Colors.black
                                  .withValues(alpha: isDark ? 0.3 : 0.16)
                              : const Color(0xFF9E2F0A)
                                  .withValues(alpha: isDark ? 0.45 : 0.25)),
                      offset: Offset(0, shadowOffset),
                      blurRadius: 0,
                    ),
                  ]
                : const [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onPressed,
              borderRadius: BorderRadius.circular(radius - 1),
              splashColor: fgColor.withValues(alpha: 0.12),
              highlightColor: Colors.transparent,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.compact ? 14 : 20,
                  vertical: widget.compact ? 9 : 13,
                ),
                child: inner,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Crisp rectangular engineering specification tag with 1px hairline border
/// and tabular JetBrains Mono 11px label.
class SpecTag extends StatelessWidget {
  final String label;
  final Color? color;
  final bool solidOverlay;
  final bool showDot;
  final double borderRadius;
  final bool uppercase;

  const SpecTag({
    super.key,
    required this.label,
    this.color,
    this.solidOverlay = false,
    this.showDot = false,
    this.borderRadius = 4,
    this.uppercase = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final hasAccent = color != null;
    final accent = color ?? AppColors.textMutedOf(context);
    final displayText = uppercase ? label.toUpperCase() : label;

    final Color bg;
    final Color borderColor;
    final Color textColor;

    if (solidOverlay) {
      bg = const Color(0xFF111110).withValues(alpha: 0.88);
      borderColor = hasAccent
          ? accent.withValues(alpha: 0.72)
          : const Color(0xFFFFFFFF).withValues(alpha: 0.24);
      textColor = AppColors.textPrimary;
    } else if (hasAccent) {
      bg = accent.withValues(alpha: isDark ? 0.14 : 0.08);
      borderColor = accent.withValues(alpha: isDark ? 0.38 : 0.28);
      textColor = isDark
          ? Color.lerp(accent, const Color(0xFFFFFFFF), 0.22)!
          : Color.lerp(accent, const Color(0xFF111110), 0.14)!;
    } else {
      bg = isDark ? AppColors.card : AppColors.lightCard;
      borderColor = AppColors.borderOf(context);
      textColor = AppColors.textSecondaryOf(context);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 5.5,
              height: 5.5,
              decoration: BoxDecoration(
                color: solidOverlay ? (hasAccent ? accent : AppColors.success) : accent,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            displayText,
            style: AppTheme.mono(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textColor,
              letterSpacing: uppercase ? 0.6 : 0.2,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-width 1px architectural hairline section divider with precision
/// registration ticks and an optional etched coordinate label.
class SectionRule extends StatelessWidget {
  final String? label;
  final bool showCenterTick;
  final bool showEdgeTicks;
  final EdgeInsetsGeometry padding;
  final double? maxWidth;

  const SectionRule({
    super.key,
    this.label,
    this.showCenterTick = true,
    this.showEdgeTicks = true,
    this.padding = EdgeInsets.zero,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final border = AppColors.borderOf(context);
    final strong = AppColors.strongBorderOf(context);
    final muted = AppColors.textMutedOf(context);

    Widget buildTicks() {
      return SizedBox(
        height: 18,
        width: double.infinity,
        child: CustomPaint(
          painter: _SectionRuleTicksPainter(
            tickColor: strong,
            accentColor: AppColors.primary,
            showCenterTick: showCenterTick && label == null,
            showEdgeTicks: showEdgeTicks,
          ),
          child: label != null
              ? Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    color: AppColors.bgOf(context),
                    child: Text(
                      label!.toUpperCase(),
                      style: AppTheme.mono(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: muted,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                )
              : null,
        ),
      );
    }

    return Padding(
      padding: padding,
      child: SizedBox(
        height: 18,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(height: 1, width: double.infinity, color: border),
            if (maxWidth != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth!),
                child: buildTicks(),
              )
            else
              buildTicks(),
          ],
        ),
      ),
    );
  }
}

class _SectionRuleTicksPainter extends CustomPainter {
  final Color tickColor;
  final Color accentColor;
  final bool showCenterTick;
  final bool showEdgeTicks;

  const _SectionRuleTicksPainter({
    required this.tickColor,
    required this.accentColor,
    required this.showCenterTick,
    required this.showEdgeTicks,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cy = (size.height / 2).floorToDouble() + 0.5;
    final p = Paint()
      ..color = tickColor
      ..strokeWidth = 1.0;

    if (showEdgeTicks) {
      // Left crosshair
      canvas.drawLine(Offset(0.5, cy - 5), Offset(0.5, cy + 5), p);
      // Right crosshair
      final rx = size.width - 0.5;
      canvas.drawLine(Offset(rx, cy - 5), Offset(rx, cy + 5), p);
    }

    if (showCenterTick) {
      final cx = (size.width / 2).floorToDouble() + 0.5;
      canvas.drawLine(Offset(cx, cy - 5.5), Offset(cx, cy + 5.5), p);
      canvas.drawLine(Offset(cx - 5.5, cy), Offset(cx + 5.5, cy), p);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(cx, cy), width: 3, height: 3),
        Paint()..color = accentColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SectionRuleTicksPainter old) =>
      old.tickColor != tickColor ||
      old.accentColor != accentColor ||
      old.showCenterTick != showCenterTick ||
      old.showEdgeTicks != showEdgeTicks;
}

/// Smooth staggered entrance reveal (fade + crisp vertical slide).
class StaggerReveal extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final Duration duration;

  const StaggerReveal({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.duration = const Duration(milliseconds: 520),
  });

  @override
  State<StaggerReveal> createState() => _StaggerRevealState();
}

class _StaggerRevealState extends State<StaggerReveal> {
  bool _shown = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(Duration(milliseconds: 40 + widget.delayMs), () {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _shown ? 1.0 : 0.0,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _shown ? Offset.zero : const Offset(0, 0.025),
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Forward-only typewriter animation with native wave emoji rendered outside
/// any ShaderMask and NO trailing underscore cursor.
class ForwardTypewriter extends StatefulWidget {
  final List<String> lines;
  final TextStyle style;
  final Gradient? gradient;
  final bool showWaveOnFirstLine;
  final Duration charDelay;
  final Duration holdDuration;
  final bool loop;

  const ForwardTypewriter({
    super.key,
    required this.lines,
    required this.style,
    this.gradient,
    this.showWaveOnFirstLine = false,
    this.charDelay = const Duration(milliseconds: 54),
    this.holdDuration = const Duration(milliseconds: 1500),
    this.loop = true,
  });

  @override
  State<ForwardTypewriter> createState() => _ForwardTypewriterState();
}

class _ForwardTypewriterState extends State<ForwardTypewriter> {
  int _lineIndex = 0;
  int _charIndex = 0;
  bool _pausing = false;
  Timer? _timer;
  Timer? _holdTimer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(widget.charDelay, _tick);
  }

  void _tick(Timer timer) {
    if (!mounted || widget.lines.isEmpty || _pausing) return;
    final chars = widget.lines[_lineIndex].characters;
    if (_charIndex < chars.length) {
      setState(() => _charIndex++);
    } else if (widget.loop || _lineIndex < widget.lines.length - 1) {
      _pausing = true;
      _holdTimer = Timer(widget.holdDuration, () {
        if (!mounted) return;
        setState(() {
          _pausing = false;
          _charIndex = 0;
          _lineIndex = (_lineIndex + 1) % widget.lines.length;
        });
      });
    } else {
      timer.cancel();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _holdTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.lines.isEmpty) return const SizedBox.shrink();
    final safeIdx = _lineIndex % widget.lines.length;
    final chars = widget.lines[safeIdx].characters;
    final value = chars.take(_charIndex).toString();
    final showWave = widget.showWaveOnFirstLine &&
        safeIdx == 0 &&
        _charIndex >= chars.length;
    final fontSize = widget.style.fontSize ?? 44;

    Widget paintText(String text) {
      if (widget.gradient == null) {
        return Text(text, style: widget.style);
      }
      return ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) => widget.gradient!.createShader(bounds),
        child: Text(
          text,
          style: widget.style.copyWith(color: const Color(0xFFFFFFFF)),
        ),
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
