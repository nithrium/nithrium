import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

class AboutTimelineSection extends StatelessWidget {
  final ProfileSettings profile;
  final List<EducationItem> education;
  final int projectCount;

  const AboutTimelineSection({
    super.key,
    required this.profile,
    required this.education,
    required this.projectCount,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 940;

    return RevealSection(
      delayMs: 80,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  tag: '01 // ABOUT & TIMELINE',
                  title: 'Engineering Profile & Journey',
                  subtitle:
                      'Computer Science undergraduate focused on ethical hacking, AI-powered mobile products, and resilient full-stack architecture.',
                ),
                const SizedBox(height: 32),
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: isWide ? 5 : 0,
                      child: Column(
                        children: [
                          GlassHoverCard(
                            glowColor: AppColors.secondary,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        gradient: AppGradients.button,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.person_outline_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Career Objective',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  profile.aboutText,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 18),
                                const Divider(color: AppColors.cardBorder),
                                const SizedBox(height: 14),
                                _highlightRow(
                                  Icons.security_rounded,
                                  'Security-First Mindset: Malware analysis, phishing detection & Linux tooling.',
                                ),
                                const SizedBox(height: 10),
                                _highlightRow(
                                  Icons.auto_awesome_rounded,
                                  'Applied AI Builder: Precision agriculture (WeedGuard AI) & water telemetry (Hydro IQ).',
                                ),
                                const SizedBox(height: 10),
                                _highlightRow(
                                  Icons.devices_rounded,
                                  'Cross-Platform Craft: High-performance Flutter Mobile & Web + Supabase.',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.55,
                            children: [
                              _AnimatedStatCard(
                                target: projectCount,
                                suffix: '+',
                                label: 'Featured Builds',
                                color: AppColors.primary,
                              ),
                              const _AnimatedStatCard(
                                target: 2,
                                suffix: '',
                                label: 'Flagship AI Systems',
                                color: AppColors.accent,
                              ),
                              const _AnimatedStatCard(
                                target: 14,
                                suffix: '+',
                                label: 'GitHub Repos',
                                color: AppColors.secondary,
                              ),
                              const _AnimatedStatCard(
                                target: 60,
                                suffix: ' FPS',
                                label: 'Flutter Web UI',
                                color: AppColors.success,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isWide)
                      const SizedBox(width: 32)
                    else
                      const SizedBox(height: 32),
                    Expanded(
                      flex: isWide ? 6 : 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Education, Experience & Milestones',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 18),
                          ..._buildTimelineNodes(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _highlightRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.accent),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildTimelineNodes(BuildContext context) {
    final entries = <_TimelineEntry>[
      ...education.map(
        (e) => _TimelineEntry(
          badge: 'EDUCATION',
          period: '${e.startYear} – ${e.endYear}',
          title: e.institution,
          subtitle: '${e.degree} • ${e.fieldOfStudy}',
          description: e.description,
          bullets: e.highlights,
          color: AppColors.accent,
          icon: Icons.school_rounded,
        ),
      ),
      const _TimelineEntry(
        badge: 'EXPERIENCE',
        period: '2025 – Present',
        title: 'Flagship AI & Full-Stack Builder',
        subtitle: 'WeedGuard AI & Hydro IQ • Independent Engineering',
        description:
            'Designed and shipped end-to-end Flutter & Supabase applications solving precision agriculture and smart water conservation.',
        bullets: [
          'Architected real-time telemetry, computer vision workflows, and RLS-secured Postgres schemas.',
        ],
        color: AppColors.primary,
        icon: Icons.rocket_launch_rounded,
      ),
      const _TimelineEntry(
        badge: 'ACHIEVEMENT',
        period: '2025 – 2026',
        title: 'OpenEnv Hackathon & Security Research',
        subtitle: 'OpenEnv RL + PhishEye Threat Detection',
        description:
            'Built reinforcement-learning environments in Python (snake-openenv) and mobile phishing heuristics (PhishEye).',
        bullets: [
          '14+ public repositories spanning Dart, Python, C/C++, and EJS.',
        ],
        color: AppColors.secondary,
        icon: Icons.emoji_events_rounded,
      ),
    ];

    return List.generate(entries.length, (index) {
      final item = entries[index];
      final isLast = index == entries.length - 1;
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 34,
              child: Column(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: item.color.withValues(alpha: 0.7),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(item.icon, size: 15, color: item.color),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              item.color.withValues(alpha: 0.7),
                              AppColors.cardBorder,
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                child: GlassHoverCard(
                  glowColor: item.color,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          TechBadge(label: item.badge, color: item.color),
                          Text(
                            item.period,
                            style: AppTheme.mono(
                              fontSize: 11.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.subtitle,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: item.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.description.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          item.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                      if (item.bullets.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        ...item.bullets.map(
                          (b) => Padding(
                            padding: const EdgeInsets.only(bottom: 3),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: item.color,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    b,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _TimelineEntry {
  final String badge;
  final String period;
  final String title;
  final String subtitle;
  final String description;
  final List<String> bullets;
  final Color color;
  final IconData icon;

  const _TimelineEntry({
    required this.badge,
    required this.period,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.bullets,
    required this.color,
    required this.icon,
  });
}

class _AnimatedStatCard extends StatelessWidget {
  final int target;
  final String suffix;
  final String label;
  final Color color;

  const _AnimatedStatCard({
    required this.target,
    required this.suffix,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassHoverCard(
      glowColor: color,
      padding: const EdgeInsets.all(16),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target.toDouble()),
        duration: const Duration(milliseconds: 1100),
        curve: Curves.easeOutCubic,
        builder: (context, val, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${val.round()}$suffix',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        },
      ),
    );
  }
}
