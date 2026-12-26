import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'brand_icons.dart';
import 'portfolio_widgets.dart';

/// Luxury glass contact panel over contact_bg.jpg (dark mountain cabin at night)
/// with floating-label animated fields, email copy/compose card, location tile,
/// and official GitHub & LinkedIn links.
class ContactSection extends StatelessWidget {
  final ProfileSettings profile;
  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController subjectCtrl;
  final TextEditingController messageCtrl;
  final bool sending;
  final double scrollOffset;
  final VoidCallback onSubmit;

  const ContactSection({
    super.key,
    required this.profile,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.subjectCtrl,
    required this.messageCtrl,
    required this.sending,
    this.scrollOffset = 0,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 960;

    return CinematicBackdrop(
      assetPath: 'assets/images/contact_bg.jpg',
      opacity: 0.78,
      scrollOffset: scrollOffset,
      topFade: 0.82,
      bottomFade: 0.68,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 48 : 22,
          vertical: isWide ? 116 : 76,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EditorialHeader(
                  eyebrow: 'Connect',
                  title: "Let's build something extraordinary.",
                  subtitle:
                      'Open to engineering internships, AI collaborations, full-stack product builds, and security research.',
                ),
                const SizedBox(height: 44),
                StaggerReveal(
                  child: GlassSurface(
                    fillOpacity: 0.50,
                    borderRadius: 30,
                    glowColor: AppColors.accent,
                    padding: EdgeInsets.zero,
                    child: isWide
                        ? IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: _buildConciergePane(
                                      context, isDark, isWide),
                                ),
                                Container(
                                  width: 1,
                                  decoration: const BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Color(0x004F8CFF),
                                        Color(0x444F8CFF),
                                        Color(0x5529D8FF),
                                        Color(0x447C5CFF),
                                        Color(0x007C5CFF),
                                      ],
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 6,
                                  child:
                                      _buildFormPane(context, isDark, isWide),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildConciergePane(context, isDark, isWide),
                              Container(
                                height: 1,
                                width: double.infinity,
                                decoration: const BoxDecoration(
                                  gradient: AppGradients.hairline,
                                ),
                              ),
                              _buildFormPane(context, isDark, isWide),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConciergePane(
    BuildContext context,
    bool isDark,
    bool isWide,
  ) {
    return Padding(
      padding: EdgeInsets.all(isWide ? 40 : 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FrostedPill(
                label: 'AVAILABLE FOR INTERNSHIPS & ROLES',
                color: AppColors.success,
              ),
              const SizedBox(height: 18),
              Text(
                'Start a conversation',
                style: AppTheme.display(
                  fontSize: isWide ? 28 : 24,
                  letterSpacing: -0.6,
                  color: isDark
                      ? AppColors.textPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Reach out directly via email or social channels — or send a brief message right here.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              _ChannelTile(
                icon: Icons.mail_outline_rounded,
                accent: AppColors.accent,
                label: 'EMAIL',
                value: profile.email,
                onTap: () => launchExternalUrl(
                  'https://mail.google.com/mail/?view=cm&to=${profile.email}',
                ),
                trailing: IconButton(
                  tooltip: 'Copy email address',
                  icon: const Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: AppColors.accent,
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: profile.email));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Email copied!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              _ChannelTile(
                icon: Icons.public_rounded,
                accent: AppColors.primary,
                label: 'WEBSITE',
                value: profile.websiteUrl,
                onTap: () => launchExternalUrl(profile.websiteUrl),
              ),
              const SizedBox(height: 10),
              _ChannelTile(
                iconWidget: GitHubIcon(
                  size: 18,
                  color: isDark
                      ? AppColors.textPrimary
                      : AppColors.lightTextPrimary,
                ),
                accent: AppColors.secondary,
                label: 'GITHUB',
                value: 'github.com/${profile.handle}',
                onTap: () => launchExternalUrl(profile.githubUrl),
              ),
              const SizedBox(height: 10),
              _ChannelTile(
                iconWidget: const LinkedInIcon(size: 18),
                accent: AppColors.sky,
                label: 'LINKEDIN',
                value: 'nitin-mahadev',
                onTap: () => launchExternalUrl(profile.linkedinUrl),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: (isDark ? AppColors.background : AppColors.lightCard)
                  .withValues(alpha: isDark ? 0.52 : 0.78),
              border: Border.all(
                color:
                    isDark ? AppColors.glassBorder : AppColors.lightBorder,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppGradients.button,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.location,
                        style: TextStyle(
                          color: isDark
                              ? AppColors.textPrimary
                              : AppColors.lightTextPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'IST (UTC +05:30) • Remote & On-Site',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormPane(
    BuildContext context,
    bool isDark,
    bool isWide,
  ) {
    return Padding(
      padding: EdgeInsets.all(isWide ? 40 : 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Send a Message',
            style: AppTheme.display(
              fontSize: isWide ? 24 : 21,
              letterSpacing: -0.4,
              color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Messages go straight to my private inbox.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          if (isWide)
            Row(
              children: [
                Expanded(
                  child: _FloatingGlassField(
                    controller: nameCtrl,
                    label: 'Your Name',
                    icon: Icons.person_outline_rounded,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _FloatingGlassField(
                    controller: emailCtrl,
                    label: 'Your Email',
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
              ],
            )
          else ...[
            _FloatingGlassField(
              controller: nameCtrl,
              label: 'Your Name',
              icon: Icons.person_outline_rounded,
            ),
            const SizedBox(height: 14),
            _FloatingGlassField(
              controller: emailCtrl,
              label: 'Your Email',
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
          const SizedBox(height: 14),
          _FloatingGlassField(
            controller: subjectCtrl,
            label: 'Subject',
            icon: Icons.subject_rounded,
          ),
          const SizedBox(height: 14),
          _FloatingGlassField(
            controller: messageCtrl,
            label: 'Tell me about your project or role',
            icon: Icons.chat_bubble_outline_rounded,
            maxLines: 5,
          ),
          const SizedBox(height: 26),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 12,
            children: [
              MagneticButton(
                label: sending ? 'Sending...' : 'Send Message',
                iconWidget: sending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.textPrimary,
                        ),
                      )
                    : null,
                icon: Icons.send_rounded,
                onPressed: sending ? () {} : onSubmit,
              ),
              Text(
                'Avg. response < 24h',
                style: AppTheme.mono(
                  fontSize: 11.5,
                  color: isDark
                      ? AppColors.textMuted
                      : AppColors.lightTextMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChannelTile extends StatefulWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final Color accent;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Widget? trailing;

  const _ChannelTile({
    this.icon,
    this.iconWidget,
    required this.accent,
    required this.label,
    required this.value,
    required this.onTap,
    this.trailing,
  });

  @override
  State<_ChannelTile> createState() => _ChannelTileState();
}

class _ChannelTileState extends State<_ChannelTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: _hovered
                ? widget.accent.withValues(alpha: 0.12)
                : Colors.transparent,
            border: Border.all(
              color: _hovered
                  ? widget.accent.withValues(alpha: 0.35)
                  : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: widget.accent.withValues(alpha: 0.30),
                  ),
                ),
                child: Center(
                  child: widget.iconWidget ??
                      Icon(widget.icon, size: 18, color: widget.accent),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: AppTheme.mono(
                        fontSize: 10.5,
                        color: isDark
                            ? AppColors.textMuted
                            : AppColors.lightTextMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.value,
                      style: TextStyle(
                        color: isDark
                            ? AppColors.textPrimary
                            : AppColors.lightTextPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (widget.trailing != null)
                widget.trailing!
              else
                Icon(
                  Icons.arrow_outward_rounded,
                  size: 16,
                  color: _hovered ? widget.accent : AppColors.textMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingGlassField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;
  final TextInputType? keyboardType;

  const _FloatingGlassField({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  State<_FloatingGlassField> createState() => _FloatingGlassFieldState();
}

class _FloatingGlassFieldState extends State<_FloatingGlassField> {
  final _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() => _focused = _focusNode.hasFocus);
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.22),
                  blurRadius: 20,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: TextField(
        focusNode: _focusNode,
        controller: widget.controller,
        maxLines: widget.maxLines,
        keyboardType: widget.keyboardType,
        style: TextStyle(
          color: isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
          fontSize: 14.5,
        ),
        decoration: InputDecoration(
          labelText: widget.label,
          alignLabelWithHint: widget.maxLines > 1,
          prefixIcon: widget.maxLines == 1
              ? Icon(
                  widget.icon,
                  size: 18,
                  color: _focused ? AppColors.accent : AppColors.textMuted,
                )
              : null,
        ),
      ),
    );
  }
}

/// Premium aurora footer over footer_bg.jpg with dual animated sine waves,
/// floating light particles, glass social buttons, and smooth Back-to-Top.
class PortfolioFooter extends StatefulWidget {
  final ProfileSettings profile;
  final double scrollOffset;
  final VoidCallback onBackToTop;
  final VoidCallback onAdminTap;

  const PortfolioFooter({
    super.key,
    required this.profile,
    this.scrollOffset = 0,
    required this.onBackToTop,
    required this.onAdminTap,
  });

  @override
  State<PortfolioFooter> createState() => _PortfolioFooterState();
}

class _PortfolioFooterState extends State<PortfolioFooter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveCtrl;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 820;

    return CinematicBackdrop(
      assetPath: 'assets/images/footer_bg.jpg',
      opacity: 0.78,
      scrollOffset: widget.scrollOffset,
      topFade: 0.65,
      bottomFade: 0.18,
      child: Column(
        children: [
          // Animated dual aurora waves
          SizedBox(
            height: 52,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _waveCtrl,
              builder: (_, __) => CustomPaint(
                painter: _AuroraWavePainter(progress: _waveCtrl.value),
              ),
            ),
          ),
          Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _waveCtrl,
                    builder: (_, __) => CustomPaint(
                      painter: _FooterParticlePainter(
                        progress: _waveCtrl.value,
                        isDark: isDark,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isWide ? 48 : 22,
                  26,
                  isWide ? 48 : 22,
                  36,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Column(
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 24,
                          runSpacing: 20,
                          children: [
                            // Brand lockup (plain nithrium wordmark)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(11),
                                  child: Image.asset(
                                    'assets/images/logo.png',
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.profile.handle,
                                      style: AppTheme.display(
                                        fontSize: 20,
                                        letterSpacing: -0.5,
                                        color: isDark
                                            ? AppColors.textPrimary
                                            : AppColors.lightTextPrimary,
                                      ),
                                    ),
                                    Text(
                                      '3rd Sem CSE • ${widget.profile.location}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            // Glass icon buttons & back-to-top
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                _GlassSocialIcon(
                                  tooltip: 'GitHub',
                                  onTap: () => launchExternalUrl(
                                    widget.profile.githubUrl,
                                  ),
                                  child: GitHubIcon(
                                    size: 18,
                                    color: isDark
                                        ? AppColors.textPrimary
                                        : AppColors.lightTextPrimary,
                                  ),
                                ),
                                _GlassSocialIcon(
                                  tooltip: 'LinkedIn',
                                  onTap: () => launchExternalUrl(
                                    widget.profile.linkedinUrl,
                                  ),
                                  child: const LinkedInIcon(size: 18),
                                ),
                                _GlassSocialIcon(
                                  tooltip: 'Email',
                                  onTap: () => launchExternalUrl(
                                    'https://mail.google.com/mail/?view=cm&to=${widget.profile.email}',
                                  ),
                                  child: Icon(
                                    Icons.mail_outline_rounded,
                                    size: 18,
                                    color: isDark
                                        ? AppColors.accent
                                        : AppColors.primary,
                                  ),
                                ),
                                _GlassSocialIcon(
                                  tooltip: 'Admin Portal',
                                  onTap: widget.onAdminTap,
                                  child: Icon(
                                    Icons.lock_outline_rounded,
                                    size: 17,
                                    color: isDark
                                        ? AppColors.textSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                MagneticButton(
                                  label: 'Back to Top',
                                  icon: Icons.arrow_upward_rounded,
                                  secondary: true,
                                  compact: true,
                                  onPressed: widget.onBackToTop,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Container(
                          height: 1,
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            gradient: AppGradients.hairline,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            Text(
                              '© ${DateTime.now().year} ${widget.profile.fullName}. All rights reserved.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: 12.5),
                            ),
                            Text(
                              'nithrium.duckdns.org',
                              style: AppTheme.mono(
                                fontSize: 11.5,
                                color: isDark
                                    ? AppColors.textMuted
                                    : AppColors.lightTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlassSocialIcon extends StatefulWidget {
  final String tooltip;
  final Widget child;
  final VoidCallback onTap;

  const _GlassSocialIcon({
    required this.tooltip,
    required this.child,
    required this.onTap,
  });

  @override
  State<_GlassSocialIcon> createState() => _GlassSocialIconState();
}

class _GlassSocialIconState extends State<_GlassSocialIcon> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: (isDark ? AppColors.surface : AppColors.lightSurface)
                  .withValues(alpha: _hovered ? 0.85 : 0.45),
              border: Border.all(
                color: _hovered
                    ? AppColors.accent.withValues(alpha: 0.65)
                    : (isDark
                        ? AppColors.glassBorder
                        : AppColors.lightBorder),
              ),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.25),
                        blurRadius: 16,
                      ),
                    ]
                  : null,
            ),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}

class _AuroraWavePainter extends CustomPainter {
  final double progress;

  const _AuroraWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final p = progress * 2 * math.pi;

    // Back wave
    final pathBack = Path()..moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 10) {
      final y = size.height * 0.52 +
          math.sin((x / size.width * 2.5 * math.pi) - p) * 10 +
          math.cos((x / size.width * 4 * math.pi) + p * 0.5) * 4;
      pathBack.lineTo(x, y);
    }
    pathBack.lineTo(size.width, size.height);
    pathBack.close();
    canvas.drawPath(
      pathBack,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x284F8CFF),
            Color(0x307C5CFF),
            Color(0x2829D8FF),
          ],
        ).createShader(Offset.zero & size),
    );

    // Front wave + luminous crest
    final pathFront = Path()..moveTo(0, size.height);
    final crest = Path();
    for (double x = 0; x <= size.width; x += 10) {
      final y = size.height * 0.62 +
          math.sin((x / size.width * 3.2 * math.pi) + p) * 8;
      pathFront.lineTo(x, y);
      if (x == 0) {
        crest.moveTo(x, y);
      } else {
        crest.lineTo(x, y);
      }
    }
    pathFront.lineTo(size.width, size.height);
    pathFront.close();
    canvas.drawPath(
      pathFront,
      Paint()
        ..shader = const LinearGradient(
          colors: [
            Color(0x1E29D8FF),
            Color(0x244F8CFF),
            Color(0x207C5CFF),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      crest,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = const LinearGradient(
          colors: [
            Color(0x004F8CFF),
            Color(0x9929D8FF),
            Color(0x997C5CFF),
            Color(0x007C5CFF),
          ],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _AuroraWavePainter old) =>
      old.progress != progress;
}

class _FooterParticlePainter extends CustomPainter {
  final double progress;
  final bool isDark;

  const _FooterParticlePainter({
    required this.progress,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final angle = progress * 2 * math.pi;
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 16; i++) {
      final seed = i * 2.13;
      final x = ((math.sin(seed * 7.1) * 0.5 + 0.5) * size.width +
              math.cos(angle + seed) * 14) %
          size.width;
      final y = ((math.cos(seed * 3.7) * 0.5 + 0.5) * size.height +
              math.sin(angle + seed) * 10) %
          size.height;
      final alpha = (isDark ? 0.16 : 0.08) +
          0.18 * (0.5 + 0.5 * math.sin(angle * 2 + seed));
      paint.color =
          (i % 2 == 0 ? AppColors.accent : AppColors.primary).withValues(
        alpha: alpha,
      );
      canvas.drawCircle(Offset(x, y), 1.0 + (i % 3) * 0.45, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FooterParticlePainter old) =>
      old.progress != progress || old.isDark != isDark;
}
