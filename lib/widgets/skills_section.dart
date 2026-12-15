import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

class SkillsSection extends StatefulWidget {
  final List<SkillItem> skills;

  const SkillsSection({super.key, required this.skills});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final categories = ['All', ...widget.skills.map((s) => s.category).toSet()];
    final visibleSkills = _selectedFilter == 'All'
        ? widget.skills
        : widget.skills.where((s) => s.category == _selectedFilter).toList();

    final grouped = <String, List<SkillItem>>{};
    for (final s in visibleSkills) {
      grouped.putIfAbsent(s.category, () => []).add(s);
    }

    final width = MediaQuery.of(context).size.width;
    final cols = width >= 1060 ? 3 : (width >= 680 ? 2 : 1);

    return RevealSection(
      delayMs: 100,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  tag: 'TECHNICAL ARSENAL',
                  title: 'Skills & Engineering Stack',
                  subtitle:
                      'Interactive breakdown across programming languages, Flutter, cloud backends, AI/ML, and cybersecurity.',
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: categories.map((cat) {
                    final selected = cat == _selectedFilter;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: AppColors.primary.withValues(alpha: 0.25),
                      side: BorderSide(
                        color: selected
                            ? AppColors.accent
                            : AppColors.glassBorder,
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.sky
                            : Theme.of(context).textTheme.bodyMedium?.color,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _selectedFilter = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  child: GridView.builder(
                    key: ValueKey(_selectedFilter),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols == 1 ? 1 : grouped.length.clamp(1, cols),
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      mainAxisExtent: 380,
                    ),
                    itemCount: grouped.length,
                    itemBuilder: (context, index) {
                      final entry = grouped.entries.elementAt(index);
                      final style = _categoryStyle(entry.key, index);
                      final avg = entry.value.isEmpty
                          ? 85
                          : (entry.value
                                      .map((e) => e.proficiency)
                                      .reduce((a, b) => a + b) /
                                  entry.value.length)
                              .round();

                      return GlassHoverCard(
                        enableTilt: true,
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
                                      color:
                                          style.color.withValues(alpha: 0.38),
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
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                _CircularGauge(
                                  percent: avg,
                                  color: style.color,
                                ),
                              ],
                            ),
                            const Divider(
                                color: AppColors.cardBorder, height: 24),
                            ...entry.value.take(5).map(
                                  (skill) => _AnimatedSkillBar(
                                    name: skill.name,
                                    proficiency: skill.proficiency,
                                    color: style.color,
                                  ),
                                ),
                            const Spacer(),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: entry.value
                                  .take(3)
                                  .map((s) => TechBadge(
                                        label: s.name.split(' ').first,
                                        color: style.color,
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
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
      return const _CategoryStyle(
          Icons.psychology_outlined, AppColors.secondary);
    }
    const palette = [AppColors.primary, AppColors.secondary, AppColors.sky];
    return _CategoryStyle(Icons.code_rounded, palette[index % palette.length]);
  }
}

class _CategoryStyle {
  final IconData icon;
  final Color color;

  const _CategoryStyle(this.icon, this.color);
}

class _CircularGauge extends StatelessWidget {
  final int percent;
  final Color color;

  const _CircularGauge({required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: percent / 100),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) {
        return SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: val,
                strokeWidth: 3.5,
                backgroundColor: AppColors.cardBorder,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
              Text(
                '${(val * 100).round()}%',
                style: AppTheme.mono(fontSize: 10, color: color),
              ),
            ],
          ),
        );
      },
    );
  }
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
      padding: const EdgeInsets.only(bottom: 12),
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
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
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
                  backgroundColor: AppColors.cardBorder.withValues(alpha: 0.45),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
