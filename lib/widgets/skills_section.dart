import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

/// ZERO progress bars: Interactive Technology Orbit + Animated Circular Skill Charts
/// + Floating 3D glass skill spheres over skills_bg.jpg (blue nebula).
class SkillsSection extends StatefulWidget {
  final List<SkillItem> skills;
  final double scrollOffset;

  const SkillsSection({
    super.key,
    required this.skills,
    this.scrollOffset = 0,
  });

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitCtrl;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _orbitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 980;
    final categories = [
      'All',
      ...widget.skills.map((s) => s.category).toSet(),
    ];
    final filtered = _selectedCategory == 'All'
        ? widget.skills
        : widget.skills
            .where((s) => s.category == _selectedCategory)
            .toList();

    return CinematicBackdrop(
      assetPath: 'assets/images/skills_bg.jpg',
      opacity: 0.84,
      scrollOffset: widget.scrollOffset,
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
                  eyebrow: 'Skills & Stack',
                  title: 'A connected engineering orbit.',
                  subtitle:
                      'Core languages, cross-platform frameworks, cloud databases, and security disciplines — visualized interactively.',
                ),
                const SizedBox(height: 28),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: categories.map((cat) {
                    final selected = cat == _selectedCategory;
                    return InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _selectedCategory = cat),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          gradient: selected ? AppGradients.button : null,
                          color: selected
                              ? null
                              : AppColors.surface.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: selected
                                ? AppColors.accent.withValues(alpha: 0.7)
                                : AppColors.glassBorder,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 44),
                Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Interactive Tech Orbit visual
                    Expanded(
                      flex: isWide ? 5 : 0,
                      child: Center(
                        child: _buildTechOrbit(isWide ? 390 : 300),
                      ),
                    ),
                    if (isWide)
                      const SizedBox(width: 48)
                    else
                      const SizedBox(height: 44),
                    // Animated circular skill gauges (no progress bars)
                    Expanded(
                      flex: isWide ? 7 : 0,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Wrap(
                          key: ValueKey(_selectedCategory),
                          spacing: 16,
                          runSpacing: 16,
                          children: filtered
                              .map((skill) => _SkillSphereCard(
                                    skill: skill,
                                    color: _colorFor(skill.category),
                                  ))
                              .toList(),
                        ),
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

  Widget _buildTechOrbit(double size) {
    final nodes = const [
      ('Flutter', 0.30, 0.0, AppColors.accent),
      ('Dart', 0.30, 2.1, AppColors.primary),
      ('Python', 0.30, 4.2, AppColors.success),
      ('C++', 0.45, 0.6, AppColors.secondary),
      ('TS', 0.45, 1.9, AppColors.sky),
      ('Java', 0.45, 3.1, AppColors.warning),
      ('Linux', 0.45, 4.4, AppColors.success),
      ('SQL', 0.45, 5.5, AppColors.accent),
    ];

    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: AnimatedBuilder(
          animation: _orbitCtrl,
          builder: (context, _) {
            final t = _orbitCtrl.value * 2 * math.pi;
            return Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size.square(size),
                  painter: _OrbitRingsPainter(progress: _orbitCtrl.value),
                ),
                // Center core sphere
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGradients.brand,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.55),
                        blurRadius: 34,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'CORE',
                    style: AppTheme.mono(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                ...nodes.map((node) {
                  final radius = size * node.$2;
                  final dir = node.$2 > 0.35 ? -1.0 : 1.0;
                  final angle = node.$3 + t * dir;
                  final dx = math.cos(angle) * radius;
                  final dy = math.sin(angle) * radius;
                  return Transform.translate(
                    offset: Offset(dx, dy),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: node.$4.withValues(alpha: 0.65),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: node.$4.withValues(alpha: 0.28),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Text(
                        node.$1,
                        style: AppTheme.mono(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }

  Color _colorFor(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('security')) return AppColors.success;
    if (lower.contains('framework') || lower.contains('cloud')) {
      return AppColors.accent;
    }
    if (lower.contains('ai')) return AppColors.secondary;
    return AppColors.primary;
  }
}

class _OrbitRingsPainter extends CustomPainter {
  final double progress;

  const _OrbitRingsPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    ringPaint.color = AppColors.accent.withValues(alpha: 0.24);
    canvas.drawCircle(center, size.width * 0.30, ringPaint);

    ringPaint.color = AppColors.secondary.withValues(alpha: 0.22);
    canvas.drawCircle(center, size.width * 0.45, ringPaint);

    // Subtle pulsing aura
    canvas.drawCircle(
      center,
      size.width * 0.24,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.26),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.24)),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitRingsPainter old) =>
      old.progress != progress;
}

class _SkillSphereCard extends StatelessWidget {
  final SkillItem skill;
  final Color color;

  const _SkillSphereCard({required this.skill, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      child: GlassSurface(
        enableTilt: true,
        glowColor: color,
        fillOpacity: 0.40,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: skill.proficiency / 100),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, val, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 68,
                height: 68,
                child: CustomPaint(
                  painter: _RadialSkillPainter(value: val, color: color),
                  child: Center(
                    child: Text(
                      '${(val * 100).round()}%',
                      style: AppTheme.mono(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                skill.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                skill.category,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.mono(fontSize: 10, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadialSkillPainter extends CustomPainter {
  final double value;
  final Color color;

  const _RadialSkillPainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.cardBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RadialSkillPainter old) =>
      old.value != value || old.color != color;
}
