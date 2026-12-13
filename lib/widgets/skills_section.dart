import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

class SkillsSection extends StatelessWidget {
  final List<SkillItem> skills;

  const SkillsSection({super.key, required this.skills});

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<SkillItem>>{};
    for (final s in skills) {
      grouped.putIfAbsent(s.category, () => []).add(s);
    }

    final width = MediaQuery.of(context).size.width;
    final cols = width >= 1060 ? 3 : (width >= 680 ? 2 : 1);

    return RevealSection(
      delayMs: 120,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  tag: '02 // TECHNICAL ARSENAL',
                  title: 'Skills & Engineering Stack',
                  subtitle:
                      'Languages, cross-platform frameworks, cloud backends, and cybersecurity tooling.',
                ),
                const SizedBox(height: 32),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    mainAxisExtent: 340,
                  ),
                  itemCount: grouped.length,
                  itemBuilder: (context, index) {
                    final entry = grouped.entries.elementAt(index);
                    final style = _categoryStyle(entry.key, index);
                    return GlassHoverCard(
                      glowColor: style.color,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: style.color.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: style.color.withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Icon(
                                  style.icon,
                                  color: style.color,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: Theme.of(context).textTheme.titleLarge,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const Divider(color: AppColors.cardBorder, height: 24),
                          ...entry.value.take(5).map(
                                (skill) => _AnimatedSkillBar(
                                  name: skill.name,
                                  proficiency: skill.proficiency,
                                  color: style.color,
                                ),
                              ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _CategoryStyle _categoryStyle(String category, int index) {
    final lower = category.toLowerCase();
    if (lower.contains('security')) {
      return const _CategoryStyle(Icons.shield_outlined, AppColors.success);
    }
    if (lower.contains('framework') || lower.contains('cloud')) {
      return const _CategoryStyle(Icons.cloud_done_outlined, AppColors.accent);
    }
    if (lower.contains('ai')) {
      return const _CategoryStyle(Icons.psychology_outlined, AppColors.secondary);
    }
    const palette = [AppColors.primary, AppColors.secondary, AppColors.accent];
    return _CategoryStyle(Icons.code_rounded, palette[index % palette.length]);
  }
}

class _CategoryStyle {
  final IconData icon;
  final Color color;

  const _CategoryStyle(this.icon, this.color);
}

class _AnimatedSkillBar extends StatelessWidget {
  final String name;
  final int proficiency;
  final Color color;

  const _AnimatedSkillBar({
    required this.name,
    required this.proficiency,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: proficiency.toDouble()),
        duration: const Duration(milliseconds: 950),
        curve: Curves.easeOutCubic,
        builder: (context, val, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${val.round()}%',
                    style: AppTheme.mono(fontSize: 11.5, color: color),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (val / 100).clamp(0.0, 1.0),
                  backgroundColor: AppColors.surface,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6.5,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
