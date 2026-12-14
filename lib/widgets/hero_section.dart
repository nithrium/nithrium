import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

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
    with SingleTickerProviderStateMixin {
  late final AnimationController _ringCtrl;

  @override
  void initState() {
    super.initState();
    _ringCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _ringCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 920;
    final profile = widget.profile;

    return RevealSection(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          isWide ? 36 : 20,
          isWide ? 116 : 96,
          isWide ? 36 : 20,
          isWide ? 84 : 52,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Flex(
              direction: isWide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: isWide
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (!isWide) ...[
                  Center(child: _buildAvatarOrb(size: 190)),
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
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.4),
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
                                'OPEN TO INTERNSHIPS & SECURITY COLLABS',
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
                          minHeight: isWide ? 118 : 84,
                        ),
                        child: ShaderMask(
                          shaderCallback: (bounds) =>
                              AppGradients.primary.createShader(bounds),
                          child: TerminalTypingText(
                            lines: [
                              'Hi There! 👋',
                              "I'm ${profile.fullName},",
                              profile.headline,
                            ],
                            style: AppTheme.mono(
                              fontSize: isWide ? 42 : 27,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        profile.subheadline,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: isWide ? 19 : 16.5,
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 26),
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
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _SocialPill(
                            icon: Icons.code_rounded,
                            label: 'GitHub',
                            onTap: () => launchExternalUrl(profile.githubUrl),
                          ),
                          _SocialPill(
                            icon: Icons.work_outline_rounded,
                            label: 'LinkedIn',
                            onTap: () => launchExternalUrl(profile.linkedinUrl),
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
                    child: Center(child: _buildAvatarOrb(size: 290)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarOrb({required double size}) {
    final profile = widget.profile;
    return Semantics(
      label: '${profile.fullName} profile photo',
      child: RepaintBoundary(
        child: SizedBox(
          width: size + 24,
          height: size + 24,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer soft glow
              Container(
                width: size + 16,
                height: size + 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 48,
                      spreadRadius: 4,
                    ),
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.25),
                      blurRadius: 36,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              // Rotating gradient border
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
                          AppColors.primary,
                          AppColors.secondary,
                          AppColors.accent,
                          AppColors.success,
                          AppColors.primary,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Avatar container
              Container(
                width: size - 10,
                height: size - 10,
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: profile.avatarUrl.isNotEmpty
                      ? Image.network(
                          profile.avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _fallbackAvatar(profile.fullName),
                        )
                      : _fallbackAvatar(profile.fullName),
                ),
              ),
              // Floating status badge
              Positioned(
                bottom: 10,
                right: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.card.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.accent.withValues(alpha: 0.55),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        size: 14,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${widget.projectCount}+ Projects',
                        style: AppTheme.mono(
                          fontSize: 11.5,
                          color: AppColors.textPrimary,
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

class _SocialPill extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SocialPill({
    required this.icon,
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
            color: AppColors.card.withValues(alpha: _hovered ? 0.95 : 0.7),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: _hovered
                  ? AppColors.accent.withValues(alpha: 0.6)
                  : AppColors.glassBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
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
