import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

class CertificateItem {
  final String title;
  final String organization;
  final String date;
  final String credentialType;
  final String summary;
  final List<String> skills;
  final IconData icon;
  final Color color;

  const CertificateItem({
    required this.title,
    required this.organization,
    required this.date,
    required this.credentialType,
    required this.summary,
    required this.skills,
    required this.icon,
    required this.color,
  });
}

/// Luxury Credentials & Recognition section with an animated horizontal timeline rail
/// on desktop (vertical on mobile), glass tilt cards, and interactive preview folio.
class CertificatesSection extends StatefulWidget {
  final double scrollOffset;

  const CertificatesSection({
    super.key,
    this.scrollOffset = 0,
  });

  @override
  State<CertificatesSection> createState() => _CertificatesSectionState();
}

class _CertificatesSectionState extends State<CertificatesSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  static const List<CertificateItem> _items = [
    CertificateItem(
      title: 'Flutter & Dart Cross-Platform Engineering',
      organization: 'Mobile & Web Architecture',
      date: '2025',
      credentialType: 'Specialization',
      summary:
          'Production Flutter UI/UX, responsive web architecture, state management, custom canvas animations, and cloud database & auth integration.',
      skills: ['Flutter', 'Dart', 'Responsive Web', 'Cloud Auth'],
      icon: Icons.flutter_dash_rounded,
      color: AppColors.primary,
    ),
    CertificateItem(
      title: 'OpenEnv Hackathon — RL Agent Environment',
      organization: 'OpenEnv / Python AI',
      date: '2026',
      credentialType: 'Hackathon Build',
      summary:
          'Engineered and shipped snake-openenv in Python for reinforcement learning agent evaluation, reward shaping, and benchmark loops.',
      skills: ['Python', 'RL Agents', 'Simulation', 'Benchmarks'],
      icon: Icons.emoji_events_outlined,
      color: AppColors.secondary,
    ),
    CertificateItem(
      title: 'Ethical Hacking & Cyber Security Foundations',
      organization: 'Security & Penetration Testing Track',
      date: '2026',
      credentialType: 'Security Track',
      summary:
          'Hands-on foundations in reconnaissance, vulnerability assessment, phishing analysis, network defense, and Kali Linux hardening.',
      skills: ['Kali Linux', 'Recon', 'Phishing Defense', 'Hardening'],
      icon: Icons.verified_user_outlined,
      color: AppColors.success,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 980;
    final bg = isDark ? AppColors.background : AppColors.lightBackground;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            bg,
            isDark ? const Color(0xFF0B1630) : const Color(0xFFE6EEFB),
            isDark ? const Color(0xFF09142B) : const Color(0xFFEBF1FC),
            bg,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Soft ambient light orbs for depth without repeating photography
          Positioned(
            top: 40,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 420,
                height: 420,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.secondary.withValues(alpha: isDark ? 0.14 : 0.08),
                      AppColors.secondary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            right: -100,
            child: IgnorePointer(
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.accent.withValues(alpha: isDark ? 0.11 : 0.06),
                      AppColors.accent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 48 : 22,
              vertical: isWide ? 112 : 76,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditorialHeader(
                      eyebrow: 'Certificates & Recognition',
                      title: 'Verified milestones across security, AI, and engineering.',
                      subtitle:
                          'Select any credential to inspect skills covered and track details.',
                    ),
                    const SizedBox(height: 52),
                    if (isWide)
                      _buildHorizontalTimeline(context)
                    else
                      _buildVerticalTimeline(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalTimeline(BuildContext context) {
    return Column(
      children: [
        // Animated horizontal milestone rail
        SizedBox(
          height: 36,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    height: 2,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0x004F8CFF),
                          AppColors.primary,
                          AppColors.secondary,
                          AppColors.success,
                          Color(0x0014D27D),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                children: _items
                    .map(
                      (cert) => Expanded(
                        child: Center(
                          child: AnimatedBuilder(
                            animation: _pulseCtrl,
                            builder: (_, __) {
                              final glow = 0.25 + 0.3 * _pulseCtrl.value;
                              return Container(
                                width: 16,
                                height: 16,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: cert.color,
                                  border: Border.all(
                                    color: AppColors.textPrimary,
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: cert.color.withValues(alpha: glow),
                                      blurRadius: 18,
                                      spreadRadius: 3,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < _items.length; i++) ...[
                if (i > 0) const SizedBox(width: 22),
                Expanded(
                  child: StaggerReveal(
                    delayMs: i * 110,
                    child: _CertificateCard(
                      cert: _items[i],
                      onTap: () => _showCertificatePopup(context, _items[i]),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalTimeline(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < _items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      const SizedBox(height: 28),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _items[i].color,
                          border: Border.all(
                            color: AppColors.textPrimary,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _items[i].color.withValues(alpha: 0.45),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                      ),
                      if (i < _items.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  _items[i].color.withValues(alpha: 0.65),
                                  _items[i + 1].color.withValues(alpha: 0.35),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: StaggerReveal(
                      delayMs: i * 90,
                      child: _CertificateCard(
                        cert: _items[i],
                        onTap: () => _showCertificatePopup(context, _items[i]),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _showCertificatePopup(BuildContext context, CertificateItem cert) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Certificate Preview',
      barrierColor: AppColors.background.withValues(alpha: 0.72),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, _, __) => Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Material(
            color: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(28),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                AppColors.card.withValues(alpha: 0.94),
                                AppColors.surface.withValues(alpha: 0.96),
                              ]
                            : [
                                AppColors.lightSurface.withValues(alpha: 0.98),
                                AppColors.lightCard.withValues(alpha: 0.96),
                              ],
                      ),
                      border: Border.all(
                        color: cert.color.withValues(alpha: 0.45),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cert.color.withValues(alpha: 0.24),
                          blurRadius: 56,
                          offset: const Offset(0, 20),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Luxury credential folio banner
                        Container(
                          height: 148,
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                cert.color.withValues(alpha: 0.26),
                                AppColors.background.withValues(alpha: 0.65),
                              ],
                            ),
                            border: Border.all(
                              color: cert.color.withValues(alpha: 0.38),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 74,
                                height: 74,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: cert.color.withValues(alpha: 0.16),
                                  border: Border.all(
                                    color: cert.color.withValues(alpha: 0.55),
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: cert.color.withValues(alpha: 0.32),
                                      blurRadius: 24,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  cert.icon,
                                  size: 36,
                                  color: cert.color,
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    FrostedPill(
                                      label: cert.credentialType.toUpperCase(),
                                      color: cert.color,
                                      darkOverlay: true,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Issued ${cert.date}',
                                      style: AppTheme.mono(
                                        fontSize: 12.5,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'Nitin Mahadev • nithrium',
                                      style: AppTheme.mono(
                                        fontSize: 11.5,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          cert.title,
                          style: AppTheme.heading(
                            fontSize: 22,
                            color: isDark
                                ? AppColors.textPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cert.organization,
                          style: AppTheme.mono(
                            fontSize: 12.5,
                            color: cert.color,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          cert.summary,
                          style: Theme.of(ctx).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: cert.skills
                              .map(
                                (skill) => FrostedPill(
                                  label: skill,
                                  color: cert.color,
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 26),
                        Align(
                          alignment: Alignment.centerRight,
                          child: MagneticButton(
                            label: 'Close Preview',
                            icon: Icons.check_rounded,
                            compact: true,
                            onPressed: () => Navigator.pop(ctx),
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
      ),
      transitionBuilder: (ctx, anim, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.92, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  final CertificateItem cert;
  final VoidCallback onTap;

  const _CertificateCard({
    required this.cert,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GlassSurface(
      enableTilt: true,
      glowColor: cert.color,
      fillOpacity: 0.48,
      borderRadius: 24,
      padding: const EdgeInsets.all(26),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          cert.color.withValues(alpha: 0.28),
                          cert.color.withValues(alpha: 0.08),
                        ],
                      ),
                      border: Border.all(
                        color: cert.color.withValues(alpha: 0.48),
                      ),
                    ),
                    child: Icon(cert.icon, color: cert.color, size: 26),
                  ),
                  const Spacer(),
                  FrostedPill(label: cert.date, color: cert.color),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                cert.organization.toUpperCase(),
                style: AppTheme.mono(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: cert.color,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                cert.title,
                style: AppTheme.display(
                  fontSize: 20,
                  letterSpacing: -0.4,
                  color: isDark
                      ? AppColors.textPrimary
                      : AppColors.lightTextPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                cert.summary,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: cert.skills
                    .take(3)
                    .map((s) => FrostedPill(label: s, color: cert.color))
                    .toList(),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    'Inspect Credential',
                    style: TextStyle(
                      color: cert.color,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_outward_rounded,
                      size: 15, color: cert.color),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
