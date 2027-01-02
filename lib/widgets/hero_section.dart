import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'brand_icons.dart';
import 'portfolio_widgets.dart';

/// Asymmetric Swiss technical cover hero over a procedural DraftingCanvas,
/// pairing a forward-only headline column with a framed portrait dossier
/// and a full-width hairline engineering telemetry strip.
class HeroSection extends StatefulWidget {
  final ProfileSettings profile;
  final int projectCount;
  final double scrollOffset;
  final VoidCallback onExploreTap;
  final VoidCallback onContactTap;

  const HeroSection({
    super.key,
    required this.profile,
    required this.projectCount,
    required this.scrollOffset,
    required this.onExploreTap,
    required this.onContactTap,
  });

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  bool _dossierHovered = false;
  bool _emailCopied = false;
  Timer? _copyTimer;

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyEmail(String email) async {
    await Clipboard.setData(ClipboardData(text: email));
    if (!mounted) return;
    _copyTimer?.cancel();
    setState(() => _emailCopied = true);
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _emailCopied = false);
    });
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('Copied $email to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 960;
    final isCompact = size.width < 600;
    final isDark = AppColors.isDark(context);
    final profile = widget.profile;
    final minHeight = math.max(size.height, isWide ? 720.0 : 640.0);

    final displayName = profile.fullName.trim().isNotEmpty
        ? profile.fullName.trim()
        : 'Nitin Mahadev';
    final displayHeadline = profile.headline.trim().isNotEmpty
        ? profile.headline.trim()
        : 'Ethical Hacker & Full Stack Developer';

    final headlineSize = size.width >= 1240
        ? 58.0
        : size.width >= 960
            ? 48.0
            : size.width >= 600
                ? 42.0
                : 33.0;

    final leftColumn = StaggerReveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (profile.availableForWork) ...[
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const SpecTag(
                  label: '3RD SEM CSE • OPEN FOR INTERNSHIPS',
                  showDot: true,
                  color: AppColors.success,
                ),
                if (!isCompact)
                  Text(
                    'DOC // 001',
                    style: AppTheme.mono(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMutedOf(context),
                      letterSpacing: 0.8,
                    ),
                  ),
              ],
            ),
            SizedBox(height: isWide ? 24 : 20),
          ],
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: isWide
                  ? 138
                  : isCompact
                      ? 112
                      : 124,
            ),
            child: Align(
              alignment: Alignment.topLeft,
              child: ForwardTypewriter(
                lines: [
                  'Hi There!',
                  "I'm $displayName,",
                  displayHeadline,
                ],
                gradient: isDark
                    ? const LinearGradient(
                        colors: [Color(0xFFFFFFFF), Color(0xFFC8CDD4)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                showWaveOnFirstLine: true,
                style: AppTheme.display(
                  fontSize: headlineSize,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryOf(context),
                  letterSpacing: isWide ? -2.2 : -1.2,
                  height: 1.06,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Text(
              profile.subheadline,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: isWide ? 17.5 : 15.5,
                    color: AppColors.textSecondaryOf(context),
                    height: 1.62,
                  ),
            ),
          ),
          SizedBox(height: isWide ? 30 : 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              TacticalButton(
                label: 'Explore Projects',
                trailingArrow: true,
                onPressed: widget.onExploreTap,
              ),
              TacticalButton(
                label: 'Get in Touch',
                icon: Icons.mail_outline_rounded,
                secondary: true,
                onPressed: widget.onContactTap,
              ),
              if (profile.resumeUrl.isNotEmpty)
                TacticalButton(
                  label: 'Resume',
                  icon: Icons.download_rounded,
                  secondary: true,
                  onPressed: () => launchExternalUrl(profile.resumeUrl),
                ),
            ],
          ),
          SizedBox(height: isWide ? 28 : 22),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _SocialChip(
                icon: GitHubIcon(
                  size: 15,
                  color: AppColors.textPrimaryOf(context),
                ),
                label: 'GitHub',
                onTap: () => launchExternalUrl(profile.githubUrl),
              ),
              if (profile.linkedinUrl.isNotEmpty)
                _SocialChip(
                  icon: const LinkedInIcon(size: 15),
                  label: 'LinkedIn',
                  onTap: () => launchExternalUrl(profile.linkedinUrl),
                ),
              _EmailChip(
                email: profile.email,
                copied: _emailCopied,
                onCompose: () => launchExternalUrl(
                  'https://mail.google.com/mail/?view=cm&to=${profile.email}',
                ),
                onCopy: () => _copyEmail(profile.email),
              ),
            ],
          ),
        ],
      ),
    );

    final dossierFrame = StaggerReveal(
      delayMs: 90,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isWide ? 380 : 340),
          child: _buildDossierFrame(context, profile),
        ),
      ),
    );

    return DraftingCanvas(
      scrollOffset: widget.scrollOffset,
      showGrid: true,
      showDots: true,
      showCrosshairs: true,
      showAccentBand: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isWide ? 40 : 20,
            isWide ? 104 : 88,
            isWide ? 40 : 20,
            isWide ? 44 : 36,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: isWide ? 24 : 8),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 7, child: leftColumn),
                        const SizedBox(width: 48),
                        Expanded(flex: 5, child: dossierFrame),
                      ],
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        leftColumn,
                        const SizedBox(height: 36),
                        dossierFrame,
                      ],
                    ),
                  SizedBox(height: isWide ? 52 : 36),
                  StaggerReveal(
                    delayMs: 160,
                    child: _buildTelemetryStrip(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDossierFrame(BuildContext context, ProfileSettings profile) {
    final isDark = AppColors.isDark(context);
    final border = AppColors.borderOf(context);
    final recessed = AppColors.recessedOf(context);
    final muted = AppColors.textMutedOf(context);
    final primaryText = AppColors.textPrimaryOf(context);
    final cornerColor = _dossierHovered
        ? AppColors.primary
        : AppColors.strongBorderOf(context);

    return Semantics(
      label: '${profile.fullName} portrait dossier',
      child: MouseRegion(
        onEnter: (_) => setState(() => _dossierHovered = true),
        onExit: (_) => setState(() => _dossierHovered = false),
        child: SheetCard(
          padding: EdgeInsets.zero,
          elevated: true,
          borderRadius: 12,
          showCornerTicks: false,
          accentColor: AppColors.primary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top dossier header bar
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: recessed.withValues(alpha: isDark ? 0.55 : 0.65),
                  border: Border(
                    bottom: BorderSide(color: border, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      'DOSSIER // NM-01',
                      style: AppTheme.mono(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: muted,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'VERIFIED',
                      style: AppTheme.mono(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
              // Matte portrait viewport with CAD corner registration marks
              Padding(
                padding: const EdgeInsets.all(14),
                child: CustomPaint(
                  foregroundPainter: _CadCornerMarksPainter(
                    color: cornerColor,
                    tickLength: _dossierHovered ? 14 : 11,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(7),
                    child: AspectRatio(
                      aspectRatio: 1.0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: recessed,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: border, width: 1),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Image.asset(
                            'assets/images/avatar.png',
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            errorBuilder: (_, _, _) =>
                                _fallbackAvatar(context, profile.fullName),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Thin spec caption bar underneath
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: recessed.withValues(alpha: isDark ? 0.35 : 0.4),
                  border: Border(
                    top: BorderSide(color: border, width: 1),
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const specs = [
                      'VVCE MYSURU',
                      '12.33°N 76.62°E',
                      'B.E. CSE',
                    ];
                    if (constraints.maxWidth < 275) {
                      return Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: specs
                            .map(
                              (s) => Text(
                                s,
                                style: AppTheme.mono(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: primaryText.withValues(alpha: 0.78),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            )
                            .toList(),
                      );
                    }
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (int i = 0; i < specs.length; i++) ...[
                          Text(
                            specs[i],
                            style: AppTheme.mono(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: i == 1
                                  ? muted
                                  : primaryText.withValues(alpha: 0.85),
                              letterSpacing: 0.5,
                            ),
                          ),
                          if (i < specs.length - 1)
                            Container(
                              width: 1,
                              height: 11,
                              color: border,
                            ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fallbackAvatar(BuildContext context, String name) {
    final initials = name
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return ColoredBox(
      color: AppColors.recessedOf(context),
      child: Center(
        child: Text(
          initials.isEmpty ? 'NM' : initials,
          style: AppTheme.display(
            fontSize: 52,
            color: AppColors.textPrimaryOf(context),
          ),
        ),
      ),
    );
  }

  Widget _buildTelemetryStrip(BuildContext context) {
    final border = AppColors.borderOf(context);
    final metrics = [
      (
        value: '${widget.projectCount}+',
        label: 'PROJECTS BUILT',
        sub: 'Live portfolio index',
        accent: true,
      ),
      (
        value: '2',
        label: 'FLAGSHIP SYSTEMS',
        sub: 'WeedGuard AI · HydroIQ',
        accent: false,
      ),
      (
        value: '15+',
        label: 'PUBLIC REPOS',
        sub: 'Open-source on GitHub',
        accent: false,
      ),
      (
        value: '3+',
        label: 'DOMAINS',
        sub: 'AI · Flutter · Sec',
        accent: false,
      ),
      (
        value: '150+',
        label: 'PROBLEMS SOLVED',
        sub: 'DSA & systems practice',
        accent: false,
      ),
    ];

    return SheetCard(
      padding: EdgeInsets.zero,
      borderRadius: 10,
      showCornerTicks: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 760) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < metrics.length; i++) ...[
                    Expanded(
                      child: _TelemetryCell(
                        value: metrics[i].value,
                        label: metrics[i].label,
                        sub: metrics[i].sub,
                        accent: metrics[i].accent,
                      ),
                    ),
                    if (i < metrics.length - 1)
                      Container(width: 1, color: border),
                  ],
                ],
              ),
            );
          }

          // Clean 2-column datasheet grid on narrow screens (odd last item spans full width)
          final halfWidth = (constraints.maxWidth - 1) / 2;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < metrics.length; i += 2) ...[
                if (i > 0) Container(height: 1, color: border),
                if (i + 1 < metrics.length)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: halfWidth,
                          child: _TelemetryCell(
                            value: metrics[i].value,
                            label: metrics[i].label,
                            sub: metrics[i].sub,
                            accent: metrics[i].accent,
                            compact: true,
                          ),
                        ),
                        Container(width: 1, color: border),
                        Expanded(
                          child: _TelemetryCell(
                            value: metrics[i + 1].value,
                            label: metrics[i + 1].label,
                            sub: metrics[i + 1].sub,
                            accent: metrics[i + 1].accent,
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  _TelemetryCell(
                    value: metrics[i].value,
                    label: metrics[i].label,
                    sub: metrics[i].sub,
                    accent: metrics[i].accent,
                    compact: true,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TelemetryCell extends StatelessWidget {
  final String value;
  final String label;
  final String sub;
  final bool accent;
  final bool compact;

  const _TelemetryCell({
    required this.value,
    required this.label,
    required this.sub,
    this.accent = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final primaryText = AppColors.textPrimaryOf(context);
    final secondaryText = AppColors.textSecondaryOf(context);
    final mutedText = AppColors.textMutedOf(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 22,
        vertical: compact ? 14 : 18,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                value,
                style: AppTheme.display(
                  fontSize: compact ? 24 : 28,
                  fontWeight: FontWeight.w700,
                  color: primaryText,
                  letterSpacing: -1.0,
                  height: 1.05,
                ),
              ),
              if (accent) ...[
                const SizedBox(width: 7),
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: AppTheme.mono(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: secondaryText,
              letterSpacing: 0.7,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  color: mutedText,
                  height: 1.3,
                ),
          ),
        ],
      ),
    );
  }
}

class _CadCornerMarksPainter extends CustomPainter {
  final Color color;
  final double tickLength;

  const _CadCornerMarksPainter({
    required this.color,
    this.tickLength = 11,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.square
      ..style = PaintingStyle.stroke;

    final l = tickLength;
    // Top-left
    canvas.drawLine(const Offset(0.5, 0.5), Offset(l, 0.5), p);
    canvas.drawLine(const Offset(0.5, 0.5), Offset(0.5, l), p);
    // Top-right
    canvas.drawLine(
      Offset(size.width - l, 0.5),
      Offset(size.width - 0.5, 0.5),
      p,
    );
    canvas.drawLine(
      Offset(size.width - 0.5, 0.5),
      Offset(size.width - 0.5, l),
      p,
    );
    // Bottom-left
    canvas.drawLine(
      Offset(0.5, size.height - l),
      Offset(0.5, size.height - 0.5),
      p,
    );
    canvas.drawLine(
      Offset(0.5, size.height - 0.5),
      Offset(l, size.height - 0.5),
      p,
    );
    // Bottom-right
    canvas.drawLine(
      Offset(size.width - l, size.height - 0.5),
      Offset(size.width - 0.5, size.height - 0.5),
      p,
    );
    canvas.drawLine(
      Offset(size.width - 0.5, size.height - l),
      Offset(size.width - 0.5, size.height - 0.5),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant _CadCornerMarksPainter old) =>
      old.color != color || old.tickLength != tickLength;
}

class _SocialChip extends StatefulWidget {
  final Widget icon;
  final String label;
  final VoidCallback onTap;

  const _SocialChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_SocialChip> createState() => _SocialChipState();
}

class _SocialChipState extends State<_SocialChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final border = _hovered
        ? AppColors.strongBorderOf(context)
        : AppColors.borderOf(context);
    final bg = _hovered
        ? AppColors.recessedOf(context)
        : AppColors.surfaceOf(context);
    final fg = _hovered
        ? AppColors.textPrimaryOf(context)
        : AppColors.textSecondaryOf(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: border, width: 1),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                widget.icon,
                const SizedBox(width: 8),
                Text(
                  widget.label,
                  style: AppTheme.mono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: fg,
                    letterSpacing: 0.15,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmailChip extends StatefulWidget {
  final String email;
  final bool copied;
  final VoidCallback onCompose;
  final VoidCallback onCopy;

  const _EmailChip({
    required this.email,
    required this.copied,
    required this.onCompose,
    required this.onCopy,
  });

  @override
  State<_EmailChip> createState() => _EmailChipState();
}

class _EmailChipState extends State<_EmailChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final border = widget.copied
        ? AppColors.success
        : (_hovered
            ? AppColors.strongBorderOf(context)
            : AppColors.borderOf(context));
    final bg = _hovered
        ? AppColors.recessedOf(context)
        : AppColors.surfaceOf(context);
    final fg = _hovered
        ? AppColors.textPrimaryOf(context)
        : AppColors.textSecondaryOf(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: border, width: 1),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: 'Compose email in Gmail',
              child: InkWell(
                onTap: widget.onCompose,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(5),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.alternate_email_rounded,
                        size: 14.5,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        widget.email,
                        style: AppTheme.mono(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: fg,
                          letterSpacing: 0.1,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              width: 1,
              height: 20,
              color: AppColors.borderOf(context),
            ),
            Tooltip(
              message: widget.copied ? 'Copied' : 'Copy email',
              child: InkWell(
                onTap: widget.onCopy,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(5),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 7.5),
                  child: Icon(
                    widget.copied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 13.5,
                    color: widget.copied
                        ? AppColors.success
                        : AppColors.textMutedOf(context),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
