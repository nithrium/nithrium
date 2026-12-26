import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

/// Editorial asymmetric About & Story Timeline over about_bg.jpg (observatory).
/// Replaces boring paragraphs with mission pull-quote, pillar callouts, and glowing timeline.
class AboutTimelineSection extends StatelessWidget {
  final ProfileSettings profile;
  final List<EducationItem> education;
  final int projectCount;
  final double scrollOffset;

  const AboutTimelineSection({
    super.key,
    required this.profile,
    required this.education,
    required this.projectCount,
    this.scrollOffset = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 960;

    return CinematicBackdrop(
      assetPath: 'assets/images/about_bg.jpg',
      opacity: 0.78,
      scrollOffset: scrollOffset,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 48 : 22,
          vertical: isWide ? 112 : 72,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const EditorialHeader(
                  eyebrow: 'About & Journey',
                  title: 'Engineering with curiosity, rigor, and restraint.',
                ),
                const SizedBox(height: 44),
                // Asymmetric editorial split: Oversized mission quote left, 3 story highlights right
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: isWide ? 6 : 0,
                      child: StaggerReveal(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '“I build software that protects users, solves real-world bottlenecks, and feels effortless at every frame.”',
                              style: AppTheme.heading(
                                fontSize: isWide ? 30 : 22,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              profile.aboutText,
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 28),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: const [
                                FrostedPill(
                                  label: '3rd Sem B.E. CSE',
                                  color: AppColors.accent,
                                ),
                                FrostedPill(
                                  label: 'VVCE, Mysuru',
                                  color: AppColors.primary,
                                ),
                                FrostedPill(
                                  label: 'Security-First',
                                  color: AppColors.success,
                                ),
                                FrostedPill(
                                  label: 'AI Systems',
                                  color: AppColors.secondary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isWide)
                      const SizedBox(width: 48)
                    else
                      const SizedBox(height: 36),
                    Expanded(
                      flex: isWide ? 5 : 0,
                      child: Column(
                        children: const [
                          _StoryPillar(
                            icon: Icons.radar_rounded,
                            color: AppColors.success,
                            title: 'Mission',
                            body:
                                'Pair ethical hacking intuition with production full-stack engineering to ship trustworthy software.',
                          ),
                          SizedBox(height: 16),
                          _StoryPillar(
                            icon: Icons.auto_awesome_rounded,
                            color: AppColors.accent,
                            title: 'Focus',
                            body:
                                'Applied AI products (WeedGuard AI, Hydro IQ), graph algorithms (Nexus Graph), and IoT telemetry.',
                          ),
                          SizedBox(height: 16),
                          _StoryPillar(
                            icon: Icons.flag_outlined,
                            color: AppColors.warning,
                            title: 'Career Goal',
                            body:
                                'Contribute to high-impact engineering teams building resilient AI, cloud, and security-critical systems.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 68),
                // Horizontal alternating / glowing connector timeline
                Text(
                  'Milestones & Education',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 28),
                ..._buildMilestones(context, isWide),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildMilestones(BuildContext context, bool isWide) {
    final entries = [
      ...education.map(
        (e) => _Milestone(
          label: 'Education',
          period: '${e.startYear} – ${e.endYear}',
          title: e.institution,
          subtitle: '${e.degree} • ${e.fieldOfStudy}',
          body: e.description,
          icon: Icons.school_rounded,
          color: AppColors.accent,
        ),
      ),
      const _Milestone(
        label: 'Building',
        period: '2025 – Present',
        title: 'Flagship AI & Cloud Products',
        subtitle: 'WeedGuard AI • Hydro IQ • Smart Grain IoT',
        body:
            'End-to-end architecture across Flutter, TypeScript, computer vision pipelines, and real-time telemetry.',
        icon: Icons.layers_rounded,
        color: AppColors.primary,
      ),
      const _Milestone(
        label: 'Achievement',
        period: '2025 – 2026',
        title: 'OpenEnv Hackathon & Security Tooling',
        subtitle: 'Snake OpenEnv • PhishEye • Nexus Graph',
        body:
            'Delivered reinforcement-learning benchmarks, URL phishing heuristics, and interactive BFS/DFS graph engines.',
        icon: Icons.emoji_events_rounded,
        color: AppColors.secondary,
      ),
    ];

    return List.generate(entries.length, (i) {
      final m = entries[i];
      final isLast = i == entries.length - 1;
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: m.color.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: m.color.withValues(alpha: 0.72),
                        width: 1.4,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: m.color.withValues(alpha: 0.35),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Icon(m.icon, size: 17, color: m.color),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 1.8,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              m.color.withValues(alpha: 0.8),
                              AppColors.cardBorder,
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 22),
                child: GlassSurface(
                  glowColor: m.color,
                  fillOpacity: 0.38,
                  padding: const EdgeInsets.all(24),
                  child: Flex(
                    direction: isWide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: isWide
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: isWide ? 170 : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FrostedPill(label: m.label, color: m.color),
                            const SizedBox(height: 8),
                            Text(
                              m.period,
                              style: AppTheme.mono(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isWide)
                        const SizedBox(width: 24)
                      else
                        const SizedBox(height: 12),
                      Expanded(
                        flex: isWide ? 1 : 0,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.title,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.subtitle,
                              style: TextStyle(
                                fontSize: 13.5,
                                color: m.color,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              m.body,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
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

class _StoryPillar extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _StoryPillar({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      glowColor: color,
      fillOpacity: 0.36,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 17,
                      ),
                ),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Milestone {
  final String label;
  final String period;
  final String title;
  final String subtitle;
  final String body;
  final IconData icon;
  final Color color;

  const _Milestone({
    required this.label,
    required this.period,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.icon,
    required this.color,
  });
}
