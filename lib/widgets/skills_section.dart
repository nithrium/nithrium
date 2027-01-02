import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

/// Architectural Engineering Lab — Technical Capability Radar,
/// Hairline Category Switcher & Precision Dial Specification Matrix.
/// Zero linear progress bars, zero overlapping orbit pills.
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

class _SkillsSectionState extends State<SkillsSection> {
  String _selectedCategory = 'All';
  int? _activeAxisIndex;

  List<String> _buildCategories() {
    final seen = <String>{};
    final result = <String>['All'];
    for (final skill in widget.skills) {
      final cat = skill.category.trim();
      if (cat.isNotEmpty && seen.add(cat)) {
        result.add(cat);
      }
    }
    return result;
  }

  List<_RadarAxis> _buildRadarAxes() {
    final defs = <({
      String label,
      List<String> tokens,
      int fallback,
      Color color,
    })>[
      (
        label: 'Flutter',
        tokens: const ['flutter', 'dart'],
        fallback: 90,
        color: AppColors.primary,
      ),
      (
        label: 'AI / ML',
        tokens: const ['ai', 'vision', 'ml', 'agent', 'learning'],
        fallback: 82,
        color: AppColors.warning,
      ),
      (
        label: 'Security',
        tokens: const ['security', 'hack', 'malware', 'phish', 'threat'],
        fallback: 82,
        color: AppColors.success,
      ),
      (
        label: 'Python',
        tokens: const ['python'],
        fallback: 86,
        color: AppColors.primary,
      ),
      (
        label: 'Web',
        tokens: const [
          'javascript',
          'typescript',
          'node',
          'ejs',
          'web',
          'postgres',
          'sql',
          'cloud',
          'git',
        ],
        fallback: 84,
        color: AppColors.secondary,
      ),
      (
        label: 'Systems',
        tokens: const ['linux', 'asm', 'assembly', 'c++', 'systems'],
        fallback: 80,
        color: AppColors.success,
      ),
    ];

    return defs.map((def) {
      final matches = widget.skills.where((skill) {
        final nameLower = skill.name.trim().toLowerCase();
        if (def.label == 'Systems' && nameLower == 'c') return true;
        return def.tokens.any((tok) => nameLower.contains(tok));
      }).toList();

      final filteredMatches = _selectedCategory == 'All'
          ? matches
          : matches
              .where((s) => s.category.trim() == _selectedCategory)
              .toList();

      final score = matches.isEmpty
          ? def.fallback.toDouble()
          : (matches
                      .map((s) => s.proficiency.clamp(0, 100))
                      .reduce((a, b) => a + b) /
                  matches.length)
              .roundToDouble();

      return _RadarAxis(
        label: def.label,
        score: score.clamp(0, 100),
        color: def.color,
        skills: matches,
        highlighted:
            _selectedCategory == 'All' || filteredMatches.isNotEmpty,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _buildCategories();
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = 'All';
    }

    final filtered = _selectedCategory == 'All'
        ? widget.skills
        : widget.skills
            .where((s) => s.category.trim() == _selectedCategory)
            .toList();

    final axes = _buildRadarAxes();
    final avgProficiency = widget.skills.isEmpty
        ? 0
        : (widget.skills
                    .map((s) => s.proficiency.clamp(0, 100))
                    .reduce((a, b) => a + b) /
                widget.skills.length)
            .round();

    return DraftingCanvas(
      scrollOffset: widget.scrollOffset,
      showGrid: true,
      showDots: false,
      showCrosshairs: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isWide = width >= 1020;
          final isCompact = width < 520;
          final horizontalPad = isWide
              ? 48.0
              : isCompact
                  ? 18.0
                  : 28.0;

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPad,
              vertical: isWide ? 104 : 68,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionRule(label: 'TECHNICAL MATRIX'),
                    SizedBox(height: isWide ? 48 : 34),
                    BlueprintHeader(
                      eyebrow: 'Technical Matrix',
                      indexLabel: '02',
                      title: 'Engineered capability matrix.',
                      subtitle:
                          'Core languages, cross-platform frameworks, databases, and security disciplines — indexed by verified domain proficiency.',
                      trailing: _MatrixSummaryBadge(
                        skillCount: widget.skills.length,
                        domainCount: math.max(0, categories.length - 1),
                        avgProficiency: avgProficiency,
                      ),
                    ),
                    SizedBox(height: isWide ? 40 : 28),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: _CapabilityRadarPanel(
                              axes: axes,
                              activeAxisIndex: _activeAxisIndex,
                              selectedCategory: _selectedCategory,
                              onAxisSelected: (idx) {
                                setState(() {
                                  _activeAxisIndex =
                                      _activeAxisIndex == idx ? null : idx;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 28),
                          Expanded(
                            flex: 7,
                            child: _buildFilterAndGrid(
                              context,
                              categories: categories,
                              filtered: filtered,
                            ),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 500),
                              child: _CapabilityRadarPanel(
                                axes: axes,
                                activeAxisIndex: _activeAxisIndex,
                                selectedCategory: _selectedCategory,
                                onAxisSelected: (idx) {
                                  setState(() {
                                    _activeAxisIndex =
                                        _activeAxisIndex == idx ? null : idx;
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          _buildFilterAndGrid(
                            context,
                            categories: categories,
                            filtered: filtered,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterAndGrid(
    BuildContext context, {
    required List<String> categories,
    required List<SkillItem> filtered,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((cat) {
            final count = cat == 'All'
                ? widget.skills.length
                : widget.skills.where((s) => s.category.trim() == cat).length;
            return _CategoryFilterTab(
              label: cat,
              count: count,
              selected: cat == _selectedCategory,
              onTap: () => setState(() {
                _selectedCategory = cat;
                _activeAxisIndex = null;
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        if (filtered.isEmpty)
          SheetCard(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Text(
                'NO SKILLS INDEXED IN THIS CATEGORY',
                style: AppTheme.mono(
                  fontSize: 11.5,
                  color: AppColors.textMutedOf(context),
                  letterSpacing: 1.0,
                ),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final maxW = constraints.maxWidth;
              final spacing = maxW < 420 ? 10.0 : 14.0;
              final cols = maxW >= 620
                  ? 3
                  : maxW >= 340
                      ? 2
                      : 1;
              final cardWidth = (maxW - spacing * (cols - 1)) / cols;

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: Wrap(
                  key: ValueKey(_selectedCategory),
                  spacing: spacing,
                  runSpacing: spacing,
                  children: List.generate(filtered.length, (i) {
                    final skill = filtered[i];
                    return SizedBox(
                      width: cardWidth,
                      child: _SkillDialCard(
                        skill: skill,
                        index: i + 1,
                        cardWidth: cardWidth,
                        color: _colorFor(skill.category),
                      ),
                    );
                  }),
                ),
              );
            },
          ),
      ],
    );
  }

  Color _colorFor(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('security') || lower.contains('system')) {
      return AppColors.success;
    }
    if (lower.contains('framework') ||
        lower.contains('cloud') ||
        lower.contains('web')) {
      return AppColors.secondary;
    }
    if (lower.contains('ai') || lower.contains('ml')) {
      return AppColors.warning;
    }
    return AppColors.primary;
  }
}

class _MatrixSummaryBadge extends StatelessWidget {
  final int skillCount;
  final int domainCount;
  final int avgProficiency;

  const _MatrixSummaryBadge({
    required this.skillCount,
    required this.domainCount,
    required this.avgProficiency,
  });

  @override
  Widget build(BuildContext context) {
    final border = AppColors.borderOf(context);
    final surface = AppColors.surfaceOf(context);

    Widget metric(String label, String value, {Color? valueColor}) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: AppTheme.mono(
                fontSize: 9.5,
                color: AppColors.textMutedOf(context),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: AppTheme.mono(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: valueColor ?? AppColors.textPrimaryOf(context),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: 1),
      ),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            metric('MODULES', skillCount.toString().padLeft(2, '0')),
            Container(width: 1, color: border),
            metric('DOMAINS', domainCount.toString().padLeft(2, '0')),
            Container(width: 1, color: border),
            metric(
              'MEAN',
              '$avgProficiency%',
              valueColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilterTab extends StatefulWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryFilterTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  State<_CategoryFilterTab> createState() => _CategoryFilterTabState();
}

class _CategoryFilterTabState extends State<_CategoryFilterTab> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final selectedBg = AppColors.textPrimaryOf(context);
    final selectedFg = AppColors.bgOf(context);

    final bg = widget.selected
        ? selectedBg
        : _hovered
            ? AppColors.recessedOf(context)
            : AppColors.surfaceOf(context);
    final fg = widget.selected
        ? selectedFg
        : AppColors.textSecondaryOf(context);
    final border = widget.selected
        ? selectedBg
        : _hovered
            ? AppColors.strongBorderOf(context)
            : AppColors.borderOf(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(6),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: border, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.selected) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                  const SizedBox(width: 7),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  widget.count.toString().padLeft(2, '0'),
                  style: AppTheme.mono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: widget.selected
                        ? selectedFg.withValues(alpha: 0.72)
                        : AppColors.textMutedOf(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CapabilityRadarPanel extends StatelessWidget {
  final List<_RadarAxis> axes;
  final int? activeAxisIndex;
  final String selectedCategory;
  final ValueChanged<int> onAxisSelected;

  const _CapabilityRadarPanel({
    required this.axes,
    required this.activeAxisIndex,
    required this.selectedCategory,
    required this.onAxisSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final border = AppColors.borderOf(context);
    final recessed = AppColors.recessedOf(context);
    final muted = AppColors.textMutedOf(context);
    final primaryText = AppColors.textPrimaryOf(context);

    final activeAxis =
        activeAxisIndex != null && activeAxisIndex! < axes.length
            ? axes[activeAxisIndex!]
            : null;
    final avgScore = axes.isEmpty
        ? 0
        : (axes.map((a) => a.score).reduce((a, b) => a + b) / axes.length)
            .round();
    final peakAxis = axes.isEmpty
        ? null
        : axes.reduce((a, b) => a.score >= b.score ? a : b);

    return SheetCard(
      padding: EdgeInsets.zero,
      showCornerTicks: true,
      showTopAccentBar: true,
      accentColor: AppColors.primary,
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top schematic header strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: recessed,
              border: Border(bottom: BorderSide(color: border, width: 1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'CAPABILITY RADAR // 6-AXIS',
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.mono(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: muted,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SpecTag(
                  label: selectedCategory == 'All'
                      ? 'ALL AXES'
                      : _shortCategoryLabel(selectedCategory),
                  color: selectedCategory == 'All' ? null : AppColors.primary,
                  uppercase: true,
                ),
              ],
            ),
          ),
          // Concentric capability radar diagram (responsive, zero overlap)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final availW = constraints.maxWidth;
                final canvasW = availW.clamp(220.0, 440.0);
                final canvasH = (canvasW * 0.80).clamp(210.0, 344.0);

                return Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 780),
                    curve: Curves.easeOutCubic,
                    builder: (context, animValue, _) {
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) {
                          final geom = _RadarGeometry.compute(
                            Size(canvasW, canvasH),
                            axes.length,
                          );
                          final hit = geom.hitTestAxis(
                            details.localPosition,
                            axes,
                          );
                          if (hit != null) {
                            onAxisSelected(hit);
                          }
                        },
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: SizedBox(
                            width: canvasW,
                            height: canvasH,
                            child: CustomPaint(
                              painter: _CapabilityRadarPainter(
                                axes: axes,
                                progress: animValue,
                                activeAxisIndex: activeAxisIndex,
                                isDark: isDark,
                                borderColor: border,
                                textColor: primaryText,
                                mutedColor: muted,
                                surfaceColor: AppColors.surfaceOf(context),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          // Interactive axis selector pills
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: List.generate(axes.length, (i) {
                final axis = axes[i];
                final isSelected = activeAxisIndex == i;
                return InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: () => onAxisSelected(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                              .withValues(alpha: isDark ? 0.2 : 0.1)
                          : AppColors.bgOf(context),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : axis.highlighted
                                ? border
                                : border.withValues(alpha: 0.45),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      '${axis.label.toUpperCase()} ${axis.score.round()}',
                      style: AppTheme.mono(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? AppColors.primary
                            : axis.highlighted
                                ? primaryText
                                : muted,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          // Footer readout bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: recessed,
              border: Border(top: BorderSide(color: border, width: 1)),
            ),
            child: activeAxis != null
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'AXIS // ${activeAxis.label.toUpperCase()}',
                              style: AppTheme.mono(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              activeAxis.skills.isEmpty
                                  ? 'Core engineering capability'
                                  : activeAxis.skills
                                      .map((s) => s.name)
                                      .join(' · '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${activeAxis.score.round()}%',
                        style: AppTheme.mono(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _RadarStat(
                          label: 'COMPOSITE',
                          value: '$avgScore%',
                        ),
                      ),
                      Container(width: 1, height: 28, color: border),
                      Expanded(
                        child: _RadarStat(
                          label: 'PEAK AXIS',
                          value: peakAxis != null
                              ? '${peakAxis.label.toUpperCase()} · ${peakAxis.score.round()}%'
                              : '—',
                          accent: true,
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _RadarStat extends StatelessWidget {
  final String label;
  final String value;
  final bool accent;

  const _RadarStat({
    required this.label,
    required this.value,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTheme.mono(
              fontSize: 9.5,
              color: AppColors.textMutedOf(context),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.mono(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color:
                  accent ? AppColors.primary : AppColors.textPrimaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarGeometry {
  final Offset center;
  final double radius;
  final int axisCount;

  const _RadarGeometry({
    required this.center,
    required this.radius,
    required this.axisCount,
  });

  factory _RadarGeometry.compute(Size size, int axisCount) {
    // Reserve generous horizontal margin for vertex labels on narrow screens.
    final horizontalReserve = size.width < 290 ? 64.0 : 76.0;
    final verticalReserve = size.height < 250 ? 44.0 : 50.0;
    final maxRFromW = (size.width / 2) - horizontalReserve;
    final maxRFromH = (size.height / 2) - verticalReserve;
    final radius = math.max(44.0, math.min(maxRFromW, maxRFromH));
    return _RadarGeometry(
      center: Offset(size.width / 2, size.height / 2),
      radius: radius,
      axisCount: axisCount,
    );
  }

  double angleFor(int i) => -math.pi / 2 + (2 * math.pi * i / axisCount);

  Offset pointAt(int i, double ratio) {
    final a = angleFor(i);
    return Offset(
      center.dx + math.cos(a) * radius * ratio,
      center.dy + math.sin(a) * radius * ratio,
    );
  }

  int? hitTestAxis(Offset pos, List<_RadarAxis> axes) {
    int? bestIdx;
    double bestDist = 42.0;
    for (int i = 0; i < axes.length; i++) {
      final vertex = pointAt(i, axes[i].score / 100.0);
      final labelAnchor = pointAt(i, 1.24);
      final dVertex = (pos - vertex).distance;
      final dLabel = (pos - labelAnchor).distance;
      final d = math.min(dVertex, dLabel);
      if (d < bestDist) {
        bestDist = d;
        bestIdx = i;
      }
    }
    return bestIdx;
  }
}

class _CapabilityRadarPainter extends CustomPainter {
  final List<_RadarAxis> axes;
  final double progress;
  final int? activeAxisIndex;
  final bool isDark;
  final Color borderColor;
  final Color textColor;
  final Color mutedColor;
  final Color surfaceColor;

  const _CapabilityRadarPainter({
    required this.axes,
    required this.progress,
    required this.activeAxisIndex,
    required this.isDark,
    required this.borderColor,
    required this.textColor,
    required this.mutedColor,
    required this.surfaceColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (axes.isEmpty) return;
    final geom = _RadarGeometry.compute(size, axes.length);
    final gridPaint = Paint()
      ..color = borderColor.withValues(alpha: isDark ? 0.85 : 0.95)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 1. Concentric hexagonal rings + outer subtle circular calibration ring
    const rings = [0.25, 0.50, 0.75, 1.0];
    for (final level in rings) {
      final path = Path();
      for (int i = 0; i < axes.length; i++) {
        final pt = geom.pointAt(i, level);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        gridPaint
          ..color = level == 1.0
              ? borderColor
              : borderColor.withValues(alpha: isDark ? 0.55 : 0.65),
      );
    }

    // Subtle outer precision circle around the radar polygon
    canvas.drawCircle(
      geom.center,
      geom.radius * 1.06,
      Paint()
        ..color = borderColor.withValues(alpha: isDark ? 0.35 : 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // 2. Radial axis spokes + tiny tick notches
    for (int i = 0; i < axes.length; i++) {
      final end = geom.pointAt(i, 1.06);
      final isActive = activeAxisIndex == i;
      canvas.drawLine(
        geom.center,
        end,
        Paint()
          ..color = isActive
              ? AppColors.primary.withValues(alpha: 0.75)
              : borderColor.withValues(alpha: axes[i].highlighted ? 0.7 : 0.3)
          ..strokeWidth = isActive ? 1.4 : 0.9,
      );
    }

    // 3. Center calibration cross
    const cross = 4.0;
    final crossPaint = Paint()
      ..color = mutedColor.withValues(alpha: 0.55)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(geom.center.dx - cross, geom.center.dy),
      Offset(geom.center.dx + cross, geom.center.dy),
      crossPaint,
    );
    canvas.drawLine(
      Offset(geom.center.dx, geom.center.dy - cross),
      Offset(geom.center.dx, geom.center.dy + cross),
      crossPaint,
    );

    // 4. Micro scale numbers (50, 75, 100) slightly right of top vertical axis
    final scaleStyle = AppTheme.mono(
      fontSize: 8.5,
      fontWeight: FontWeight.w500,
      color: mutedColor.withValues(alpha: 0.75),
    );
    for (final level in const [0.50, 0.75, 1.0]) {
      final tp = TextPainter(
        text: TextSpan(text: '${(level * 100).round()}', style: scaleStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      final pos = Offset(
        geom.center.dx + 4,
        geom.center.dy - geom.radius * level - tp.height / 2,
      );
      tp.paint(canvas, pos);
    }

    // 5. Data polygon fill & crisp 1.8px stroke
    final dataPath = Path();
    final vertexPoints = <Offset>[];
    for (int i = 0; i < axes.length; i++) {
      final ratio = (axes[i].score / 100.0) * progress;
      final pt = geom.pointAt(i, ratio);
      vertexPoints.add(pt);
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }
    }
    dataPath.close();

    canvas.drawPath(
      dataPath,
      Paint()
        ..color = AppColors.primary.withValues(alpha: isDark ? 0.18 : 0.11)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.miter,
    );

    // 6. Vertex nodes
    for (int i = 0; i < axes.length; i++) {
      final pt = vertexPoints[i];
      final isActive = activeAxisIndex == i;
      final axis = axes[i];
      final r = isActive ? 5.2 : 3.6;

      if (isActive) {
        canvas.drawCircle(
          pt,
          9.5,
          Paint()
            ..color = AppColors.primary.withValues(alpha: 0.18)
            ..style = PaintingStyle.fill,
        );
      }

      canvas.drawCircle(
        pt,
        r,
        Paint()
          ..color = isActive ? AppColors.primary : surfaceColor
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        pt,
        r,
        Paint()
          ..color = isActive || axis.highlighted
              ? AppColors.primary
              : mutedColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? 1.8 : 1.5,
      );
    }

    // 7. Crisp vertex labels strictly clamped inside canvas bounds
    final fontSize = size.width < 290 ? 9.5 : 10.5;
    for (int i = 0; i < axes.length; i++) {
      final axis = axes[i];
      final isActive = activeAxisIndex == i;
      final angle = geom.angleFor(i);
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);

      final labelStyle = AppTheme.mono(
        fontSize: fontSize,
        fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
        color: isActive
            ? AppColors.primary
            : axis.highlighted
                ? textColor
                : mutedColor.withValues(alpha: 0.65),
        letterSpacing: 0.4,
      );

      final labelText = axis.label.toUpperCase();
      final tp = TextPainter(
        text: TextSpan(text: labelText, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final anchorR = geom.radius * 1.15;
      final ax = geom.center.dx + cosA * anchorR;
      final ay = geom.center.dy + sinA * anchorR;

      double dx;
      if (cosA.abs() < 0.25) {
        dx = ax - tp.width / 2;
      } else if (cosA > 0) {
        dx = ax + 3;
      } else {
        dx = ax - tp.width - 3;
      }

      double dy;
      if (sinA < -0.7) {
        dy = ay - tp.height - 2;
      } else if (sinA > 0.7) {
        dy = ay + 2;
      } else {
        dy = ay - tp.height / 2;
      }

      dx = dx.clamp(4.0, math.max(4.0, size.width - tp.width - 4.0));
      dy = dy.clamp(4.0, math.max(4.0, size.height - tp.height - 4.0));

      tp.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _CapabilityRadarPainter old) =>
      old.progress != progress ||
      old.activeAxisIndex != activeAxisIndex ||
      old.isDark != isDark ||
      old.borderColor != borderColor ||
      old.textColor != textColor ||
      old.axes != axes;
}

class _SkillDialCard extends StatelessWidget {
  final SkillItem skill;
  final int index;
  final double cardWidth;
  final Color color;

  const _SkillDialCard({
    required this.skill,
    required this.index,
    required this.cardWidth,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final readableColor = isDark && color == AppColors.secondary
        ? Color.lerp(color, const Color(0xFFFFFFFF), 0.28)!
        : color;
    final targetValue = skill.proficiency.clamp(0, 100) / 100.0;
    final levelLabel = skill.proficiency >= 90
        ? 'CORE'
        : skill.proficiency >= 82
            ? 'PROFICIENT'
            : 'WORKING';
    final isCompactCard = cardWidth < 210;

    return SheetCard(
      accentColor: color,
      borderRadius: 10,
      showCornerTicks: true,
      padding: EdgeInsets.all(isCompactCard ? 14 : 16),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: targetValue),
        duration: const Duration(milliseconds: 850),
        curve: Curves.easeOutCubic,
        builder: (context, val, _) {
          final dial = SizedBox(
            width: isCompactCard ? 62 : 66,
            height: isCompactCard ? 62 : 66,
            child: CustomPaint(
              painter: _PrecisionDialPainter(
                value: val,
                color: readableColor,
                trackColor: AppColors.borderOf(context),
                isDark: isDark,
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    '${(val * 100).round()}%',
                    style: AppTheme.mono(
                      fontSize: isCompactCard ? 11 : 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                ),
              ),
            ),
          );

          final topRow = Row(
            children: [
              Flexible(
                child: SpecTag(
                  label: _shortCategoryLabel(skill.category),
                  color: color,
                  uppercase: true,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                index.toString().padLeft(2, '0'),
                style: AppTheme.mono(
                  fontSize: 10.5,
                  color: AppColors.textMutedOf(context),
                ),
              ),
            ],
          );

          if (isCompactCard) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                topRow,
                const SizedBox(height: 12),
                Center(child: dial),
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    skill.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryOf(context),
                      height: 1.25,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    levelLabel,
                    style: AppTheme.mono(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMutedOf(context),
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              topRow,
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  dial,
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          skill.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimaryOf(context),
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          levelLabel,
                          style: AppTheme.mono(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMutedOf(context),
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Teenage Engineering inspired 10-tick rotary precision dial gauge.
class _PrecisionDialPainter extends CustomPainter {
  final double value;
  final Color color;
  final Color trackColor;
  final bool isDark;

  const _PrecisionDialPainter({
    required this.value,
    required this.color,
    required this.trackColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = math.min(size.width, size.height) / 2 - 2;
    const tickCount = 10;
    const startAngle = math.pi * 0.75; // 135° (bottom-left)
    const sweepAngle = math.pi * 1.5; // 270° clockwise sweep
    final clamped = value.clamp(0.0, 1.0);

    // 1. 10 radial calibration tick marks around perimeter
    for (int i = 0; i < tickCount; i++) {
      final t = i / (tickCount - 1);
      final angle = startAngle + sweepAngle * t;
      final isLit = clamped >= (i + 0.5) / tickCount;
      final tickInner = outerR - 4.5;
      final p1 = Offset(
        center.dx + math.cos(angle) * tickInner,
        center.dy + math.sin(angle) * tickInner,
      );
      final p2 = Offset(
        center.dx + math.cos(angle) * outerR,
        center.dy + math.sin(angle) * outerR,
      );
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = isLit
              ? color
              : trackColor.withValues(alpha: isDark ? 0.85 : 1.0)
          ..strokeWidth = isLit ? 2.0 : 1.2
          ..strokeCap = StrokeCap.square,
      );
    }

    // 2. Inner recessed 270° hairline arc track
    final arcR = outerR - 8.5;
    final arcRect = Rect.fromCircle(center: center, radius: arcR);
    canvas.drawArc(
      arcRect,
      startAngle,
      sweepAngle,
      false,
      Paint()
        ..color = trackColor.withValues(alpha: isDark ? 0.65 : 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.butt,
    );

    // 3. Active precision arc fill
    if (clamped > 0.005) {
      canvas.drawArc(
        arcRect,
        startAngle,
        sweepAngle * clamped,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.butt,
      );
    }

    // 4. Tiny indicator notch dot at exact rotary position
    final notchAngle = startAngle + sweepAngle * clamped;
    final notchPos = Offset(
      center.dx + math.cos(notchAngle) * arcR,
      center.dy + math.sin(notchAngle) * arcR,
    );
    canvas.drawCircle(
      notchPos,
      2.3,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _PrecisionDialPainter old) =>
      old.value != value ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.isDark != isDark;
}

String _shortCategoryLabel(String category) {
  final lower = category.trim().toLowerCase();
  if (lower.contains('framework') || lower.contains('cloud')) {
    return 'CLOUD / FW';
  }
  if (lower.contains('security') || lower.contains('system')) {
    return 'SEC / SYS';
  }
  if (lower.contains('language')) {
    return 'LANG';
  }
  if (lower.length > 12) {
    return category.trim().substring(0, 11).toUpperCase();
  }
  return category.trim().toUpperCase();
}

class _RadarAxis {
  final String label;
  final double score;
  final Color color;
  final List<SkillItem> skills;
  final bool highlighted;

  const _RadarAxis({
    required this.label,
    required this.score,
    required this.color,
    required this.skills,
    required this.highlighted,
  });
}
