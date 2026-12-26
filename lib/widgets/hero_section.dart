import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'brand_icons.dart';
import 'portfolio_widgets.dart';

/// Full-viewport cinematic Hero section over hero_bg.jpg with floating glass avatar,
/// magnetic buttons, forward-only typing headline, and minimal floating stats rail.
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

class _HeroSectionState extends State<HeroSection>
    with TickerProviderStateMixin {
  late final AnimationController _ringCtrl;
  late final AnimationController _floatCtrl;
  bool _avatarHovered = false;

  @override
  void initState() {
    super.initState();
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 960;
    final minHeight = math.max(size.height, isWide ? 760.0 : 680.0);
    final profile = widget.profile;

    return CinematicBackdrop(
      assetPath: 'assets/images/hero_bg.jpg',
      opacity: 0.88,
      scrollOffset: widget.scrollOffset,
      topFade: 0.28,
      bottomFade: 0.92,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isWide ? 48 : 22,
            isWide ? 124 : 108,
            isWide ? 48 : 22,
            40,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1360),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(height: isWide ? 36 : 12),
                  Flex(
                    direction: isWide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: isWide
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      if (!isWide) ...[
                        Center(child: _buildAvatarOrb(200)),
                        const SizedBox(height: 36),
                      ],
                      Expanded(
                        flex: isWide ? 7 : 0,
                        child: StaggerReveal(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (profile.availableForWork)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.success
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.success
                                          .withValues(alpha: 0.42),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: const BoxDecoration(
                                          color: AppColors.success,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      Text(
                                        '3RD SEM CSE • OPEN FOR ENGINEERING ROLES',
                                        style: AppTheme.mono(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.success,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const SizedBox(height: 28),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: isWide ? 148 : 96,
                                ),
                                child: ForwardTypewriter(
                                  lines: [
                                    'Hi There!',
                                    "I'm ${profile.fullName},",
                                    profile.headline,
                                  ],
                                  gradient: AppGradients.primary,
                                  showWaveOnFirstLine: true,
                                  style: AppTheme.display(
                                    fontSize: isWide ? 56 : 32,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 620),
                                child: Text(
                                  profile.subheadline,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        fontSize: isWide ? 19 : 16,
                                      ),
                                ),
                              ),
                              const SizedBox(height: 36),
                              Wrap(
                                spacing: 14,
                                runSpacing: 14,
                                children: [
                                  MagneticButton(
                                    label: 'Explore Flagship Work',
                                    icon: Icons.arrow_downward_rounded,
                                    onPressed: widget.onExploreTap,
                                  ),
                                  MagneticButton(
                                    label: 'Start a Conversation',
                                    icon: Icons.north_east_rounded,
                                    secondary: true,
                                    onPressed: widget.onContactTap,
                                  ),
                                  if (profile.resumeUrl.isNotEmpty)
                                    MagneticButton(
                                      label: 'Resume',
                                      icon: Icons.download_rounded,
                                      secondary: true,
                                      onPressed: () =>
                                          launchExternalUrl(profile.resumeUrl),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 32),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  _GlassIconLink(
                                    child: GitHubIcon(
                                      size: 16,
                                      color: Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? AppColors.textPrimary
                                          : AppColors.lightTextPrimary,
                                    ),
                                    label: 'GitHub',
                                    onTap: () =>
                                        launchExternalUrl(profile.githubUrl),
                                  ),
                                  _GlassIconLink(
                                    child: const LinkedInIcon(size: 16),
                                    label: 'LinkedIn',
                                    onTap: () =>
                                        launchExternalUrl(profile.linkedinUrl),
                                  ),
                                  _GlassIconLink(
                                    child: const Icon(
                                      Icons.alternate_email_rounded,
                                      size: 16,
                                      color: AppColors.accent,
                                    ),
                                    label: profile.email,
                                    onTap: () => launchExternalUrl(
                                      'https://mail.google.com/mail/?view=cm&to=${profile.email}',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (isWide) ...[
                        const SizedBox(width: 56),
                        Expanded(
                          flex: 4,
                          child: Center(child: _buildAvatarOrb(320)),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: isWide ? 64 : 44),
                  // Minimal horizontal floating glass metrics rail (NOT heavy cards)
                  _buildMetricsRail(context, isWide),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsRail(BuildContext context, bool isWide) {
    final items = [
      ('12+', 'Production Builds'),
      ('2', 'Flagship AI Systems'),
      ('15+', 'GitHub Repositories'),
      ('3+', 'Core Certifications'),
      ('150+', 'Problems Solved'),
    ];

    return GlassSurface(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 20,
        vertical: 20,
      ),
      borderRadius: 20,
      fillOpacity: 0.34,
      child: Wrap(
        alignment: WrapAlignment.spaceAround,
        spacing: 28,
        runSpacing: 16,
        children: items
            .map(
              (m) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    m.$1,
                    style: AppTheme.display(
                      fontSize: isWide ? 28 : 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    m.$2,
                    style: AppTheme.mono(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildAvatarOrb(double size) {
    final profile = widget.profile;
    return Semantics(
      label: '${profile.fullName} profile photo',
      child: RepaintBoundary(
        child: MouseRegion(
          onEnter: (_) => setState(() => _avatarHovered = true),
          onExit: (_) => setState(() => _avatarHovered = false),
          child: AnimatedBuilder(
            animation: _floatCtrl,
            builder: (context, child) {
              final dy = math.sin(_floatCtrl.value * math.pi) * 10;
              return Transform.translate(
                offset: Offset(0, -dy),
                child: AnimatedScale(
                  scale: _avatarHovered ? 1.04 : 1.0,
                  duration: const Duration(milliseconds: 240),
                  child: child,
                ),
              );
            },
            child: SizedBox(
              width: size + 36,
              height: size + 36,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Soft outer atmospheric bloom
                  Container(
                    width: size + 24,
                    height: size + 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(
                            alpha: _avatarHovered ? 0.55 : 0.36,
                          ),
                          blurRadius: _avatarHovered ? 72 : 52,
                          spreadRadius: 4,
                        ),
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.28),
                          blurRadius: 42,
                        ),
                      ],
                    ),
                  ),
                  // Moving neon gradient ring
                  AnimatedBuilder(
                    animation: _ringCtrl,
                    builder: (_, __) => Transform.rotate(
                      angle: _ringCtrl.value * 2 * math.pi,
                      child: Container(
                        width: size,
                        height: size,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: SweepGradient(
                            colors: [
                              AppColors.accent,
                              AppColors.primary,
                              AppColors.secondary,
                              Color(0x0029D8FF),
                              AppColors.accent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Circular glass frame + local avatar.png + reflection
                  Container(
                    width: size - 8,
                    height: size - 8,
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.72),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.glassHighlight,
                        width: 1,
                      ),
                    ),
                    child: ClipOval(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/avatar.png',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _fallbackAvatar(profile.fullName),
                          ),
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: size * 0.34,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.16),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fallbackAvatar(String name) {
    final initials = name
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();
    return Container(
      decoration: const BoxDecoration(gradient: AppGradients.brand),
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? 'NM' : initials,
        style: AppTheme.display(fontSize: 54, color: AppColors.textPrimary),
      ),
    );
  }
}

class _GlassIconLink extends StatefulWidget {
  final Widget child;
  final String label;
  final VoidCallback onTap;

  const _GlassIconLink({
    required this.child,
    required this.label,
    required this.onTap,
  });

  @override
  State<_GlassIconLink> createState() => _GlassIconLinkState();
}

class _GlassIconLinkState extends State<_GlassIconLink> {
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
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: (isDark ? AppColors.surface : Colors.white)
                .withValues(alpha: _hovered ? 0.85 : 0.45),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _hovered
                  ? AppColors.accent.withValues(alpha: 0.65)
                  : (isDark ? AppColors.glassBorder : AppColors.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.child,
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _hovered
                      ? (isDark
                          ? AppColors.textPrimary
                          : AppColors.lightTextPrimary)
                      : (isDark
                          ? AppColors.textSecondary
                          : AppColors.lightTextSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
