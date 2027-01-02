import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

/// Architectural Engineering Lab — About, Dossier Pillars & Academic Timeline.
/// Light-mode drafting sheet with matte obsidian dark-mode parity.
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
    final safeProjectCount = projectCount < 0 ? 0 : projectCount;

    return DraftingCanvas(
      scrollOffset: scrollOffset,
      showGrid: false,
      showDots: true,
      showCrosshairs: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isWide = width >= 960;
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
                    const SectionRule(label: 'ABOUT & EDUCATION'),
                    SizedBox(height: isWide ? 48 : 34),
                    const BlueprintHeader(
                      eyebrow: 'About & Journey',
                      indexLabel: '01',
                      title: 'Engineering with curiosity, rigor, and restraint.',
                      subtitle:
                          'Applied AI, ethical hacking intuition, and full-stack architecture — built cleanly from first principles.',
                    ),
                    SizedBox(height: isWide ? 48 : 34),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: _buildBioAndLedger(
                              context,
                              safeProjectCount: safeProjectCount,
                              isWide: true,
                            ),
                          ),
                          const SizedBox(width: 40),
                          Expanded(
                            flex: 5,
                            child: _buildDossierPillars(context),
                          ),
                        ],
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildBioAndLedger(
                            context,
                            safeProjectCount: safeProjectCount,
                            isWide: false,
                          ),
                          const SizedBox(height: 32),
                          _buildDossierPillars(context),
                        ],
                      ),
                    SizedBox(height: isWide ? 76 : 52),
                    const SectionRule(label: 'ACADEMIC & ENGINEERING TIMELINE'),
                    SizedBox(height: isWide ? 36 : 26),
                    _buildTimelineHeader(context, safeProjectCount),
                    const SizedBox(height: 24),
                    ..._buildTimelineEntries(
                      context,
                      isWide: isWide,
                      safeProjectCount: safeProjectCount,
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

  Widget _buildBioAndLedger(
    BuildContext context, {
    required int safeProjectCount,
    required bool isWide,
  }) {
    final textPrimary = AppColors.textPrimaryOf(context);
    final textSecondary = AppColors.textSecondaryOf(context);
    final primaryEdu = education.isNotEmpty ? education.first : null;

    final locationValue = profile.location.trim().isNotEmpty
        ? profile.location.trim()
        : 'Mysuru, India';
    final institutionValue =
        primaryEdu != null && primaryEdu.institution.trim().isNotEmpty
            ? primaryEdu.institution.trim()
            : 'VVCE, Mysuru';
    final degreeValue = primaryEdu != null
        ? [
            primaryEdu.degree.trim(),
            if (primaryEdu.fieldOfStudy.trim().isNotEmpty)
              primaryEdu.fieldOfStudy.trim(),
          ].where((s) => s.isNotEmpty).join(' — ')
        : 'B.E. Computer Science & Engineering';

    return StaggerReveal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(left: 20, top: 4, bottom: 4),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: AppColors.primary, width: 2.5),
              ),
            ),
            child: Text(
              '“I build software that protects users, solves real-world bottlenecks, and feels effortless at every frame.”',
              style: AppTheme.heading(
                fontSize: isWide ? 30 : 22,
                fontWeight: FontWeight.w600,
                color: textPrimary,
                letterSpacing: isWide ? -0.9 : -0.5,
                height: 1.24,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            profile.aboutText.trim().isNotEmpty
                ? profile.aboutText.trim()
                : 'Computer Science & Engineering student at Vidyavardhaka College of Engineering (VVCE), Mysuru, building cross-platform apps, applied AI systems, and security tooling.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: textSecondary,
                  height: 1.68,
                ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const SpecTag(
                label: '3rd Sem B.E. CSE',
                color: AppColors.primary,
                showDot: true,
              ),
              const SpecTag(
                label: 'VVCE, Mysuru',
                color: AppColors.secondary,
              ),
              const SpecTag(
                label: 'Security-First',
                color: AppColors.success,
              ),
              SpecTag(
                label: '$safeProjectCount+ Shipped Builds',
              ),
            ],
          ),
          const SizedBox(height: 28),
          _SpecificationLedger(
            availableForWork: profile.availableForWork,
            entries: [
              _LedgerEntry(label: 'Location', value: locationValue),
              _LedgerEntry(label: 'Institution', value: institutionValue),
              _LedgerEntry(label: 'Degree', value: degreeValue),
              const _LedgerEntry(
                label: 'Focus Areas',
                value: 'AI Systems · Security · Full-Stack',
              ),
              _LedgerEntry(
                label: 'Active Builds',
                value: '$safeProjectCount+',
                accentValue: true,
              ),
              _LedgerEntry(
                label: 'Cohort',
                value: primaryEdu != null &&
                        primaryEdu.startYear.trim().isNotEmpty &&
                        primaryEdu.endYear.trim().isNotEmpty
                    ? '3rd Sem CSE · ${primaryEdu.startYear}–${primaryEdu.endYear}'
                    : '3rd Sem CSE',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDossierPillars(BuildContext context) {
    const pillars = [
      _DossierPillarData(
        index: '01 / MISSION',
        title: 'Trustworthy Engineering',
        body:
            'Pair ethical hacking intuition with production full-stack architecture to ship resilient, user-protecting software.',
        icon: Icons.radar_rounded,
        color: AppColors.primary,
      ),
      _DossierPillarData(
        index: '02 / FOCUS',
        title: 'Applied AI & Telemetry',
        body:
            'End-to-end builds across WeedGuard AI, Hydro IQ, Nexus Graph traversal engines, and real-time IoT monitoring.',
        icon: Icons.memory_rounded,
        color: AppColors.secondary,
      ),
      _DossierPillarData(
        index: '03 / CAREER GOAL',
        title: 'High-Impact Systems',
        body:
            'Contribute to engineering teams building scalable AI products, cloud infrastructure, and security-critical platforms.',
        icon: Icons.flag_outlined,
        color: AppColors.success,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < pillars.length; i++) ...[
          StaggerReveal(
            delayMs: 80 * (i + 1),
            child: _DossierPillarCard(data: pillars[i]),
          ),
          if (i < pillars.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildTimelineHeader(BuildContext context, int safeProjectCount) {
    final totalEntries = education.length + 2;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Education & Milestones',
              style: AppTheme.heading(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimaryOf(context),
                letterSpacing: -0.6,
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SpecTag(
              label: '${totalEntries.toString().padLeft(2, '0')} ENTRIES',
              uppercase: true,
            ),
            SpecTag(
              label: '$safeProjectCount+ PROJECTS',
              color: AppColors.primary,
              uppercase: true,
            ),
          ],
        ),
      ],
      ),
    );
  }

  List<Widget> _buildTimelineEntries(
    BuildContext context, {
    required bool isWide,
    required int safeProjectCount,
  }) {
    final entries = <_TimelineEntry>[
      ...education.map(
        (e) => _TimelineEntry(
          kind: 'EDUCATION',
          period: [e.startYear.trim(), e.endYear.trim()]
              .where((y) => y.isNotEmpty)
              .join(' – '),
          title: e.institution,
          subtitle: [e.degree.trim(), e.fieldOfStudy.trim()]
              .where((s) => s.isNotEmpty)
              .join(' · '),
          location: e.location.trim(),
          grade: e.grade.trim(),
          body: e.description.trim(),
          tags: e.highlights
              .map((h) => h.trim())
              .where((h) => h.isNotEmpty)
              .toList(),
          icon: Icons.school_outlined,
          accentColor: AppColors.primary,
          isEducation: true,
        ),
      ),
      _TimelineEntry(
        kind: 'BUILDING',
        period: '2025 – Present',
        title: 'Flagship AI & Cloud Products',
        subtitle: 'WeedGuard AI · Hydro IQ · Smart Grain IoT',
        location: 'Mysuru, India',
        grade: '$safeProjectCount+ Builds',
        body:
            'End-to-end architecture across Flutter, TypeScript, computer vision pipelines, and real-time telemetry dashboards.',
        tags: const [
          'Flutter & Dart',
          'Computer Vision',
          'IoT Telemetry',
          'PostgreSQL & Cloud DB',
        ],
        icon: Icons.layers_outlined,
        accentColor: AppColors.secondary,
      ),
      const _TimelineEntry(
        kind: 'MILESTONE',
        period: '2025 – 2026',
        title: 'OpenEnv Hackathon & Security Tooling',
        subtitle: 'Snake OpenEnv · PhishEye · Nexus Graph',
        location: 'Remote & VVCE',
        grade: 'Active',
        body:
            'Delivered reinforcement-learning benchmark environments, URL phishing heuristics, and interactive BFS/DFS graph traversal engines.',
        tags: [
          'Reinforcement Learning',
          'Phishing Detection',
          'BFS / DFS Graphs',
        ],
        icon: Icons.verified_outlined,
        accentColor: AppColors.success,
      ),
    ];

    final isDark = AppColors.isDark(context);
    final border = AppColors.borderOf(context);
    final muted = AppColors.textMutedOf(context);
    final primaryText = AppColors.textPrimaryOf(context);
    final secondaryText = AppColors.textSecondaryOf(context);

    return List.generate(entries.length, (i) {
      final entry = entries[i];
      final isLast = i == entries.length - 1;
      final readableAccent = isDark && entry.accentColor == AppColors.secondary
          ? Color.lerp(entry.accentColor, const Color(0xFFFFFFFF), 0.28)!
          : entry.accentColor;

      final periodBlock = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SpecTag(
            label: entry.kind,
            color: entry.accentColor,
            showDot: entry.isEducation,
            uppercase: true,
          ),
          if (entry.period.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entry.period,
              style: AppTheme.mono(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: primaryText,
              ),
            ),
          ],
          if (entry.location.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.location_on_outlined, size: 13, color: muted),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    entry.location,
                    style: AppTheme.mono(
                      fontSize: 11,
                      color: muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (entry.grade.isNotEmpty) ...[
            const SizedBox(height: 10),
            SpecTag(
              label: entry.isEducation ? 'GRADE: ${entry.grade}' : entry.grade,
              color: entry.isEducation ? AppColors.success : null,
            ),
          ],
        ],
      );

      final detailBlock = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  entry.title,
                  style: AppTheme.heading(
                    fontSize: isWide ? 21 : 18.5,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                    letterSpacing: -0.45,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                (i + 1).toString().padLeft(2, '0'),
                style: AppTheme.mono(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
              ),
            ],
          ),
          if (entry.subtitle.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              entry.subtitle,
              style: AppTheme.mono(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: readableAccent,
                letterSpacing: 0.2,
              ),
            ),
          ],
          if (entry.body.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              entry.body,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: secondaryText,
                    height: 1.6,
                  ),
            ),
          ],
          if (entry.tags.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: entry.tags
                  .map((tag) => SpecTag(label: tag))
                  .toList(),
            ),
          ],
        ],
      );

      return StaggerReveal(
        delayMs: 70 * (i + 1),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Crisp 1px vertical drafting spine with sharp icon node
              SizedBox(
                width: isWide ? 40 : 30,
                child: Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    if (!isLast)
                      Positioned(
                        top: (isWide ? 34.0 : 28.0) + 4.0,
                        bottom: 4.0,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: 1,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  entry.accentColor.withValues(alpha: 0.8),
                                  border,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    Container(
                      width: isWide ? 34 : 28,
                      height: isWide ? 34 : 28,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceOf(context),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: entry.accentColor,
                          width: 1.2,
                        ),
                      ),
                      child: Icon(
                        entry.icon,
                        size: isWide ? 16 : 14,
                        color: readableAccent,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: isWide ? 20 : 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 18),
                  child: SheetCard(
                    accentColor: entry.accentColor,
                    showCornerTicks: true,
                    padding: EdgeInsets.all(isWide ? 24 : 18),
                    child: isWide
                        ? IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                SizedBox(width: 210, child: periodBlock),
                                Container(
                                  width: 1,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                  color: border,
                                ),
                                Expanded(child: detailBlock),
                              ],
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              periodBlock,
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                child: Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: border,
                                ),
                              ),
                              detailBlock,
                            ],
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _SpecificationLedger extends StatelessWidget {
  final bool availableForWork;
  final List<_LedgerEntry> entries;

  const _SpecificationLedger({
    required this.availableForWork,
    required this.entries,
  });

  @override
  Widget build(BuildContext context) {
    final border = AppColors.borderOf(context);
    final recessed = AppColors.recessedOf(context);
    final muted = AppColors.textMutedOf(context);

    return SheetCard(
      padding: EdgeInsets.zero,
      showCornerTicks: true,
      borderRadius: 10,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final twoCol = constraints.maxWidth >= 420;
          final rows = <Widget>[];

          // Ledger header bar
          rows.add(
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
                      'SPECIFICATION LEDGER',
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.mono(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: muted,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: availableForWork
                              ? AppColors.success
                              : AppColors.textMutedOf(context),
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        availableForWork ? 'OPEN' : 'ACTIVE',
                        style: AppTheme.mono(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: availableForWork
                              ? AppColors.success
                              : muted,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );

          if (twoCol) {
            for (int i = 0; i < entries.length; i += 2) {
              final left = entries[i];
              final right = i + 1 < entries.length ? entries[i + 1] : null;
              final isLastRow = i + 2 >= entries.length;

              rows.add(
                Container(
                  decoration: BoxDecoration(
                    border: isLastRow
                        ? null
                        : Border(bottom: BorderSide(color: border, width: 1)),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _LedgerCell(entry: left),
                        ),
                        Container(width: 1, color: border),
                        Expanded(
                          child: right != null
                              ? _LedgerCell(entry: right)
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
          } else {
            for (int i = 0; i < entries.length; i++) {
              final isLast = i == entries.length - 1;
              rows.add(
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : Border(bottom: BorderSide(color: border, width: 1)),
                  ),
                  child: _LedgerCell(entry: entries[i]),
                ),
              );
            }
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: rows,
          );
        },
      ),
    );
  }
}

class _LedgerCell extends StatelessWidget {
  final _LedgerEntry entry;

  const _LedgerCell({required this.entry});

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.textMutedOf(context);
    final primaryText = AppColors.textPrimaryOf(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            entry.label.toUpperCase(),
            style: AppTheme.mono(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: muted,
              letterSpacing: 0.9,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            entry.value,
            style: entry.accentValue
                ? AppTheme.mono(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: 0.2,
                  )
                : TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: primaryText,
                    height: 1.35,
                  ),
          ),
        ],
      ),
    );
  }
}

class _DossierPillarCard extends StatelessWidget {
  final _DossierPillarData data;

  const _DossierPillarCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final readableAccent = isDark && data.color == AppColors.secondary
        ? Color.lerp(data.color, const Color(0xFFFFFFFF), 0.28)!
        : data.color;

    return SheetCard(
      accentColor: data.color,
      showTopAccentBar: true,
      showCornerTicks: true,
      borderRadius: 10,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: data.color.withValues(alpha: isDark ? 0.14 : 0.08),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: data.color.withValues(alpha: isDark ? 0.42 : 0.30),
                    width: 1,
                  ),
                ),
                child: Icon(data.icon, size: 15.5, color: readableAccent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  data.index,
                  style: AppTheme.mono(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: readableAccent,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: data.color,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            data.title,
            style: AppTheme.heading(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimaryOf(context),
              letterSpacing: -0.35,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondaryOf(context),
                  height: 1.58,
                ),
          ),
        ],
      ),
    );
  }
}

class _LedgerEntry {
  final String label;
  final String value;
  final bool accentValue;

  const _LedgerEntry({
    required this.label,
    required this.value,
    this.accentValue = false,
  });
}

class _DossierPillarData {
  final String index;
  final String title;
  final String body;
  final IconData icon;
  final Color color;

  const _DossierPillarData({
    required this.index,
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });
}

class _TimelineEntry {
  final String kind;
  final String period;
  final String title;
  final String subtitle;
  final String location;
  final String grade;
  final String body;
  final List<String> tags;
  final IconData icon;
  final Color accentColor;
  final bool isEducation;

  const _TimelineEntry({
    required this.kind,
    required this.period,
    required this.title,
    required this.subtitle,
    required this.location,
    required this.grade,
    required this.body,
    required this.tags,
    required this.icon,
    required this.accentColor,
    this.isEducation = false,
  });
}
