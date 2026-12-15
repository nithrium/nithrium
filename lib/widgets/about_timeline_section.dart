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
    final isWide = MediaQuery.of(context).size.width >= 940;

    return RevealSection(
      delayMs: 80,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  tag: 'ABOUT & TIMELINE',
                  title: 'Engineering Profile & Journey',
                  subtitle:
                      'Computer Science undergraduate focused on ethical hacking, AI-powered mobile products, and resilient full-stack systems.',
                ),
                const SizedBox(height: 32),
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: isWide ? 5 : 0,
                      child: GlassHoverCard(
                        glowColor: AppColors.secondary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    gradient: AppGradients.button,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.auto_awesome_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Engineering Philosophy',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Text(
                              profile.aboutText,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 22),
                            const Divider(color: AppColors.cardBorder),
                            const SizedBox(height: 16),
                            _highlightRow(
                              context,
                              Icons.security_rounded,
                              'Security-First Architecture: Malware analysis, URL threat heuristics & Linux systems.',
                              AppColors.success,
                            ),
                            const SizedBox(height: 12),
                            _highlightRow(
                              context,
                              Icons.biotech_rounded,
                              'Applied AI Products: Precision agriculture (WeedGuard AI) & water telemetry (Hydro IQ).',
                              AppColors.sky,
                            ),
                            const SizedBox(height: 12),
                            _highlightRow(
                              context,
                              Icons.devices_rounded,
                              'Full-Stack Craft: High-performance Flutter Mobile & Web backed by cloud infrastructure.',
                              AppColors.secondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isWide)
                      const SizedBox(width: 32)
                    else
                      const SizedBox(height: 32),
                    Expanded(
                      flex: isWide ? 7 : 0,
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

  Widget _highlightRow(
    BuildContext context,
    IconData icon,
    String text,
    Color color,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 14),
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
          color: AppColors.sky,
          icon: Icons.school_rounded,
        ),
      ),
      const _TimelineEntry(
        badge: 'EXPERIENCE',
        period: '2025 – Present',
        title: 'AI & Full-Stack Product Builder',
        subtitle: 'WeedGuard AI & Hydro IQ • Independent Engineering',
        description:
            'Designed and shipped end-to-end Flutter & cloud applications solving precision agriculture and smart water conservation.',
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
              width: 36,
              child: Column(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: item.color.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: item.color.withValues(alpha: 0.75),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: item.color.withValues(alpha: 0.25),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: Icon(item.icon, size: 16, color: item.color),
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
                              item.color.withValues(alpha: 0.8),
                              AppColors.cardBorder,
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                child: GlassHoverCard(
                  glowColor: item.color,
                  padding: const EdgeInsets.all(20),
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
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontSize: 17,
                            ),
                      ),
                      const SizedBox(height: 4),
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
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontSize: 13),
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
