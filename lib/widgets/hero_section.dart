import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';
import 'brand_icons.dart';

class HeroSection extends StatefulWidget {
  final ProfileSettings profile;
  final int projectCount;
  final VoidCallback onExploreTap;
  final VoidCallback onContactTap;

  const HeroSection({
    super.key,
    required this.profile,
    required this.projectCount,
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
      duration: const Duration(seconds: 9),
    )..repeat();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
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
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 960;
    final profile = widget.profile;

    return RevealSection(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          isWide ? 36 : 20,
          isWide ? 128 : 104,
          isWide ? 36 : 20,
          isWide ? 72 : 48,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Column(
              children: [
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: isWide
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    if (!isWide) ...[
                      Center(child: _buildFloatingAvatar(size: 196)),
                      const SizedBox(height: 32),
                    ],
                    Expanded(
                      flex: isWide ? 7 : 0,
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
                                color: AppColors.success.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color:
                                      AppColors.success.withValues(alpha: 0.45),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.success,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'AVAILABLE FOR ENGINEERING & SECURITY ROLES',
                                    style: AppTheme.mono(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 22),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: isWide ? 116 : 82,
                            ),
                            child: TerminalTypingText(
                              lines: [
                                'Hi There!',
                                "I'm ${profile.fullName},",
                                profile.headline,
                              ],
                              textGradient: AppGradients.primary,
                              showWaveOnFirstLine: true,
                              style: AppTheme.display(
                                fontSize: isWide ? 48 : 30,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            profile.subheadline,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      fontSize: isWide ? 19 : 16.5,
                                    ),
                          ),
                          const SizedBox(height: 28),
                          Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: [
                              GradientButton(
                                label: 'Explore Flagship Work',
                                icon: Icons.rocket_launch_rounded,
                                onPressed: widget.onExploreTap,
                              ),
                              GradientButton(
                                label: 'Contact Me',
                                icon: Icons.mail_outline_rounded,
                                outlined: true,
                                onPressed: widget.onContactTap,
                              ),
                              if (profile.resumeUrl.isNotEmpty)
                                GradientButton(
                                  label: 'Resume',
                                  icon: Icons.download_rounded,
                                  outlined: true,
                                  onPressed: () =>
                                      launchExternalUrl(profile.resumeUrl),
                                ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              _SocialPill(
                                iconWidget: GitHubIcon(
                                  size: 16,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.white
                                      : AppColors.lightTextPrimary,
                                ),
                                label: 'GitHub',
                                onTap: () =>
                                    launchExternalUrl(profile.githubUrl),
                              ),
                              _SocialPill(
                                iconWidget: const LinkedInIcon(size: 16),
                                label: 'LinkedIn',
                                onTap: () =>
                                    launchExternalUrl(profile.linkedinUrl),
                              ),
                              _SocialPill(
                                icon: Icons.alternate_email_rounded,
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
                    if (isWide) ...[
                      const SizedBox(width: 48),
                      Expanded(
                        flex: 4,
                        child: Center(child: _buildFloatingAvatar(size: 300)),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 52),
                _buildStatsRibbon(context, width),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRibbon(BuildContext context, double width) {
    final cols = width >= 1060 ? 5 : (width >= 680 ? 3 : 2);
    final stats = [
      _HeroStat('2+', 'Years Building', Icons.bolt_rounded, AppColors.sky),
      _HeroStat('${widget.projectCount}+', 'Shipped Projects',
          Icons.layers_rounded, AppColors.primary),
      const _HeroStat('3+', 'Certifications', Icons.verified_rounded,
          AppColors.success),
      const _HeroStat(
          '14+', 'GitHub Repos', Icons.code_rounded, AppColors.secondary),
      const _HeroStat('150+', 'Problems Solved', Icons.psychology_rounded,
          AppColors.warmHighlight),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 108,
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final s = stats[index];
        return GlassHoverCard(
          glowColor: s.color,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: s.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: s.color.withValues(alpha: 0.35)),
                ),
                child: Icon(s.icon, color: s.color, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      s.value,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      s.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFloatingAvatar({required double size}) {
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
              final dy = math.sin(_floatCtrl.value * math.pi) * 8;
              return Transform.translate(
                offset: Offset(0, -dy),
                child: AnimatedScale(
                  scale: _avatarHovered ? 1.04 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  child: child,
                ),
              );
            },
            child: SizedBox(
              width: size + 28,
              height: size + 28,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer neon aura
                  Container(
                    width: size + 18,
                    height: size + 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(
                            alpha: _avatarHovered ? 0.55 : 0.38,
                          ),
                          blurRadius: _avatarHovered ? 64 : 46,
                          spreadRadius: 4,
                        ),
                        BoxShadow(
                          color: AppColors.accent.withValues(alpha: 0.28),
                          blurRadius: 36,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  // Moving gradient ring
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
                              AppColors.sky,
                              AppColors.primary,
                              AppColors.secondary,
                              AppColors.accent,
                              AppColors.sky,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Glass inner frame + photo + specular reflection
                  Container(
                    width: size - 10,
                    height: size - 10,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                        width: 1.2,
                      ),
                    ),
                    child: ClipOval(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          profile.avatarUrl.isNotEmpty &&
                                  !profile.avatarUrl.contains('github.com/nithrium.png') &&
                                  !profile.avatarUrl.contains('avatars.githubusercontent.com/u/nithrium')
                              ? Image.network(
                                  profile.avatarUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Image.asset(
                                    'assets/images/avatar.png',
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _fallbackAvatar(profile.fullName),
                                  ),
                                )
                              : Image.asset(
                                  'assets/images/avatar.png',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _fallbackAvatar(profile.fullName),
                                ),
                          // Subtle top glass reflection
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: size * 0.35,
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
      decoration: const BoxDecoration(gradient: AppGradients.primary),
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? 'NM' : initials,
        style: const TextStyle(
          fontSize: 56,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _HeroStat {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _HeroStat(this.value, this.label, this.icon, this.color);
}

class _SocialPill extends StatefulWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback onTap;

  const _SocialPill({
    this.icon,
    this.iconWidget,
    required this.label,
    required this.onTap,
  });

  @override
  State<_SocialPill> createState() => _SocialPillState();
}

class _SocialPillState extends State<_SocialPill> {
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: (isDark ? AppColors.card : Colors.white)
                .withValues(alpha: _hovered ? 0.95 : 0.72),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _hovered
                  ? AppColors.accent.withValues(alpha: 0.7)
                  : (isDark ? AppColors.glassBorder : AppColors.lightBorder),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.iconWidget ??
                  Icon(
                    widget.icon,
                    size: 15,
                    color: _hovered ? AppColors.accent : AppColors.textMuted,
                  ),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  color: _hovered
                      ? (isDark
                          ? AppColors.textPrimary
                          : AppColors.lightTextPrimary)
                      : (isDark
                          ? AppColors.textSecondary
                          : AppColors.lightTextSecondary),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
