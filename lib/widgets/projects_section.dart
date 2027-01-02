import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'brand_icons.dart';
import 'portfolio_widgets.dart';

/// Architectural Engineering Lab Projects Showcase:
/// - Flagship technical monograph rows alternating left/right on wide screens.
/// - Hairline-bordered filterable Project Archive with natural row heights
///   (no fixed `mainAxisExtent` clipping).
/// - Viewport-safe Case Study dossier modal with pinned header and footer.
class ProjectsSection extends StatefulWidget {
  final List<ProjectItem> projects;
  final GlobalKey flagshipKey;
  final GlobalKey projectsKey;
  final double scrollOffset;

  const ProjectsSection({
    super.key,
    required this.projects,
    required this.flagshipKey,
    required this.projectsKey,
    this.scrollOffset = 0,
  });

  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  String _selectedCategory = 'All';

  List<String> _buildCategories() {
    const base = ['All', 'AI', 'Cybersecurity', 'Flutter', 'Python', 'Web'];
    final seen = base.map((c) => c.toLowerCase()).toSet();
    final result = List<String>.from(base);
    for (final p in widget.projects) {
      final cat = p.category.trim();
      if (cat.isNotEmpty && seen.add(cat.toLowerCase())) {
        result.add(cat);
      }
    }
    return result;
  }

  int _categoryCount(String cat) {
    if (cat == 'All') return widget.projects.length;
    final lower = cat.toLowerCase();
    return widget.projects
        .where((p) => p.category.trim().toLowerCase() == lower)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final flagship = widget.projects.where((p) => p.isFlagship).toList();
    final categories = _buildCategories();
    final activeCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : 'All';
    final filtered = activeCategory == 'All'
        ? widget.projects
        : widget.projects
            .where(
              (p) =>
                  p.category.trim().toLowerCase() ==
                  activeCategory.toLowerCase(),
            )
            .toList();

    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 960;
    final hPad = isWide ? 48.0 : 20.0;

    return DraftingCanvas(
      scrollOffset: widget.scrollOffset,
      showGrid: true,
      showDots: true,
      showCrosshairs: true,
      gridSpacing: 48,
      parallaxFactor: 0.04,
      child: Column(
        children: [
          SectionRule(
            label: 'Flagship Systems',
            maxWidth: 1360,
            padding: EdgeInsets.symmetric(horizontal: hPad),
          ),
          // Always attach flagshipKey so navbar scroll targets never break.
          if (flagship.isEmpty)
            SizedBox.shrink(key: widget.flagshipKey)
          else
            Container(
              key: widget.flagshipKey,
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                hPad,
                isWide ? 84 : 56,
                hPad,
                isWide ? 56 : 40,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1360),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BlueprintHeader(
                        eyebrow: 'Flagship Systems',
                        indexLabel: '03',
                        title: 'Engineered like real products.',
                        subtitle:
                            'Two flagship systems uniting mobile engineering, computer vision, and real-time cloud telemetry.',
                        trailing: SpecTag(
                          label:
                              '${flagship.length.toString().padLeft(2, '0')} ${flagship.length == 1 ? 'FLAGSHIP' : 'FLAGSHIPS'}',
                          color: AppColors.primary,
                          showDot: true,
                          uppercase: true,
                        ),
                      ),
                      SizedBox(height: isWide ? 52 : 36),
                      for (int idx = 0; idx < flagship.length; idx++)
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: idx < flagship.length - 1
                                ? (isWide ? 52 : 32)
                                : 0,
                          ),
                          child: StaggerReveal(
                            delayMs: idx * 90,
                            child: _FlagshipMonographRow(
                              project: flagship[idx],
                              indexNumber: idx + 1,
                              reverse: idx.isOdd,
                              isWide: isWide,
                              onCaseStudy: () => _showCaseStudyDialog(
                                flagship[idx],
                                idx + 1,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          SectionRule(
            label: 'Project Archive',
            maxWidth: 1360,
            padding: EdgeInsets.symmetric(horizontal: hPad),
          ),
          Container(
            key: widget.projectsKey,
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              hPad,
              isWide ? 84 : 56,
              hPad,
              isWide ? 104 : 68,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BlueprintHeader(
                      eyebrow: 'Project Archive',
                      indexLabel: '04',
                      title: 'Every shipped repository.',
                      subtitle:
                          'Filter by discipline or select any dossier for its challenge, architecture, and impact.',
                      trailing: SpecTag(
                        label:
                            '${filtered.length.toString().padLeft(2, '0')} / ${widget.projects.length.toString().padLeft(2, '0')} SHOWN',
                        uppercase: true,
                      ),
                    ),
                    const SizedBox(height: 28),
                    _buildFilterBar(context, categories, activeCategory),
                    const SizedBox(height: 28),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: filtered.isEmpty
                          ? _buildEmptyState(context, activeCategory)
                          : _buildResponsiveGallery(context, filtered),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(
    BuildContext context,
    List<String> categories,
    String activeCategory,
  ) {
    final border = AppColors.borderOf(context);
    final surface = AppColors.surfaceOf(context);
    final recessed = AppColors.recessedOf(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: recessed.withValues(alpha: AppColors.isDark(context) ? 0.55 : 0.7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: 1),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: categories.map((cat) {
          final selected = cat == activeCategory;
          final count = _categoryCount(cat).toString().padLeft(2, '0');
          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => setState(() => _selectedCategory = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : surface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: selected ? const Color(0xFFC93D10) : border,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      cat,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                        color: selected
                            ? const Color(0xFFFFFFFF)
                            : AppColors.textPrimaryOf(context),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      count,
                      style: AppTheme.mono(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? const Color(0xFFFFFFFF).withValues(alpha: 0.85)
                            : AppColors.textMutedOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, String activeCategory) {
    return SheetCard(
      key: ValueKey('empty-$activeCategory'),
      elevated: false,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SpecTag(
            label: '00 MATCHES',
            color: AppColors.warning,
            uppercase: true,
          ),
          const SizedBox(height: 12),
          Text(
            'No repositories under "$activeCategory".',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Switch back to the full index to inspect every shipped build.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          TacticalButton(
            label: 'Show All Projects',
            compact: true,
            secondary: true,
            onPressed: () => setState(() => _selectedCategory = 'All'),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveGallery(
    BuildContext context,
    List<ProjectItem> filtered,
  ) {
    return LayoutBuilder(
      key: ValueKey('grid-$_selectedCategory-${filtered.length}'),
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final cols = maxW >= 1040 ? 3 : (maxW >= 650 ? 2 : 1);
        const gap = 20.0;

        if (cols == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < filtered.length; i++)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: i < filtered.length - 1 ? gap : 0,
                  ),
                  child: _GalleryProjectCard(
                    project: filtered[i],
                    indexNumber: widget.projects.indexOf(filtered[i]) + 1,
                    stretchHeight: false,
                    onTap: () => _showCaseStudyDialog(
                      filtered[i],
                      widget.projects.indexOf(filtered[i]) + 1,
                    ),
                  ),
                ),
            ],
          );
        }

        final rows = <Widget>[];
        for (int i = 0; i < filtered.length; i += cols) {
          final isLastRow = i + cols >= filtered.length;
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: isLastRow ? 0 : gap),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int c = 0; c < cols; c++) ...[
                      if (c > 0) const SizedBox(width: gap),
                      if (i + c < filtered.length)
                        Expanded(
                          child: _GalleryProjectCard(
                            project: filtered[i + c],
                            indexNumber:
                                widget.projects.indexOf(filtered[i + c]) + 1,
                            stretchHeight: true,
                            onTap: () => _showCaseStudyDialog(
                              filtered[i + c],
                              widget.projects.indexOf(filtered[i + c]) + 1,
                            ),
                          ),
                        )
                      else
                        const Expanded(child: SizedBox.shrink()),
                    ],
                  ],
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }

  void _showCaseStudyDialog(ProjectItem p, int indexNumber) {
    final meta = _caseStudyMeta(p);
    final accent = _projectAccent(p.category, p.slug);
    final idxLabel = indexNumber.toString().padLeft(2, '0');

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Project Case Study',
      barrierColor: Colors.black.withValues(
        alpha: AppColors.isDark(context) ? 0.74 : 0.45,
      ),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, _, _) {
        final screenHeight = MediaQuery.of(ctx).size.height;
        final isCompactModal = MediaQuery.of(ctx).size.width < 560;
        final surface = AppColors.surfaceOf(ctx);
        final recessed = AppColors.recessedOf(ctx);
        final border = AppColors.borderOf(ctx);
        final strongBorder = AppColors.strongBorderOf(ctx);
        final accentInk = _accentInkOf(ctx, accent);

        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Material(
                color: Colors.transparent,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 740,
                    maxHeight: screenHeight * 0.88,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: strongBorder, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: AppColors.isDark(ctx) ? 0.55 : 0.16,
                          ),
                          blurRadius: 32,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Pinned header bar
                          Container(
                            padding: EdgeInsets.fromLTRB(
                              isCompactModal ? 18 : 24,
                              14,
                              14,
                              14,
                            ),
                            decoration: BoxDecoration(
                              color: surface,
                              border: Border(
                                bottom: BorderSide(color: border, width: 1),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 6,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            'DOSSIER // $idxLabel',
                                            style: AppTheme.mono(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textMutedOf(ctx),
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                          SpecTag(
                                            label: p.isFlagship
                                                ? 'FLAGSHIP • ${p.category}'
                                                : p.category,
                                            color: accent,
                                            showDot: p.isFlagship,
                                            uppercase: true,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        p.title,
                                        style: AppTheme.heading(
                                          fontSize: isCompactModal ? 20 : 24,
                                          color: AppColors.textPrimaryOf(ctx),
                                          letterSpacing: -0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    tooltip: 'Close case study',
                                    style: IconButton.styleFrom(
                                      backgroundColor: recessed,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(
                                          color: border,
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                    onPressed: () => Navigator.pop(ctx),
                                    icon: Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: AppColors.textPrimaryOf(ctx),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Scrollable body
                          Expanded(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.all(isCompactModal ? 18 : 24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      border:
                                          Border.all(color: border, width: 1),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(9),
                                      child: AspectRatio(
                                        aspectRatio: 16 / 10,
                                        child: _projectImage(ctx, p),
                                      ),
                                    ),
                                  ),
                                  if (p.tagline.isNotEmpty) ...[
                                    const SizedBox(height: 18),
                                    Text(
                                      p.tagline,
                                      style: AppTheme.mono(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: accentInk,
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 18),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      _MetaBlock('ROLE', meta.role),
                                      _MetaBlock('DURATION', meta.duration),
                                      _MetaBlock('DOMAIN', p.category),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'OVERVIEW',
                                    style: AppTheme.mono(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMutedOf(ctx),
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    p.description,
                                    style: Theme.of(ctx)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                          color: AppColors.textSecondaryOf(ctx),
                                        ),
                                  ),
                                  const SizedBox(height: 20),
                                  _InsightPanel(
                                    label: 'CHALLENGE',
                                    body: meta.challenge,
                                    color: AppColors.warning,
                                  ),
                                  const SizedBox(height: 12),
                                  _InsightPanel(
                                    label: 'IMPACT',
                                    body: meta.impact,
                                    color: AppColors.success,
                                  ),
                                  if (p.highlights.isNotEmpty) ...[
                                    const SizedBox(height: 20),
                                    Text(
                                      'KEY HIGHLIGHTS',
                                      style: AppTheme.mono(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMutedOf(ctx),
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    ...p.highlights.map(
                                      (h) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 7),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 7,
                                              ),
                                              child: Container(
                                                width: 6,
                                                height: 6,
                                                decoration: BoxDecoration(
                                                  color: accent,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    1.5,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                h,
                                                style: Theme.of(ctx)
                                                    .textTheme
                                                    .bodyMedium
                                                    ?.copyWith(
                                                      color: AppColors
                                                          .textPrimaryOf(ctx),
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (p.techStack.isNotEmpty) ...[
                                    const SizedBox(height: 20),
                                    Text(
                                      'TECH STACK',
                                      style: AppTheme.mono(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMutedOf(ctx),
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: p.techStack
                                          .map(
                                            (t) => SpecTag(
                                              label: t,
                                              color: accent,
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          // Pinned bottom action bar
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isCompactModal ? 18 : 24,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: recessed,
                              border: Border(
                                top: BorderSide(color: border, width: 1),
                              ),
                            ),
                            child: Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    if (p.githubUrl.isNotEmpty)
                                      TacticalButton(
                                        label: 'GitHub',
                                        compact: true,
                                        iconWidget: const GitHubIcon(
                                          size: 14.5,
                                          color: Color(0xFFFFFFFF),
                                        ),
                                        trailingArrow: true,
                                        onPressed: () =>
                                            launchExternalUrl(p.githubUrl),
                                      ),
                                    if (p.liveUrl.isNotEmpty)
                                      TacticalButton(
                                        label: 'Live Demo',
                                        icon: Icons.open_in_new_rounded,
                                        secondary: true,
                                        compact: true,
                                        onPressed: () =>
                                            launchExternalUrl(p.liveUrl),
                                      ),
                                  ],
                                ),
                                TacticalButton(
                                  label: 'Close',
                                  secondary: true,
                                  compact: true,
                                  onPressed: () => Navigator.pop(ctx),
                                ),
                              ],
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
        );
      },
      transitionBuilder: (ctx, anim, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      ),
    );
  }

  _CaseMeta _caseStudyMeta(ProjectItem p) {
    if (p.slug.contains('weed')) {
      return const _CaseMeta(
        role: 'Lead Mobile & AI Engineer',
        duration: '2025 – Present',
        challenge:
            'Distinguishing crops from weeds accurately under varied outdoor field lighting on mobile hardware.',
        impact:
            'Delivers instant spot-treatment insights that minimize unnecessary herbicide application.',
      );
    }
    if (p.slug.contains('hydro')) {
      return const _CaseMeta(
        role: 'Full-Stack & Telemetry Architect',
        duration: '2025 – Present',
        challenge:
            'Surfacing real-time consumption anomalies and leak alerts cleanly across mobile and web.',
        impact:
            'Centralizes IoT telemetry and conservation intelligence in one unified cloud dashboard.',
      );
    }
    return _CaseMeta(
      role: 'Creator & Software Engineer',
      duration: '2025 – 2026',
      challenge:
          'Delivering clean, maintainable architecture with snappy UX across devices.',
      impact:
          'Published openly on GitHub with modular ${p.category} engineering patterns.',
    );
  }
}

Color _projectAccent(String category, String slug) {
  if (slug.contains('hydro')) return AppColors.secondary;
  if (slug.contains('weed')) return AppColors.success;
  switch (category.toLowerCase()) {
    case 'cybersecurity':
      return AppColors.success;
    case 'ai':
      return AppColors.primary;
    case 'python':
      return AppColors.sky;
    case 'web':
      return AppColors.warning;
    default:
      return AppColors.secondary;
  }
}

Color _accentInkOf(BuildContext context, Color accent) {
  return AppColors.isDark(context)
      ? Color.lerp(accent, const Color(0xFFFFFFFF), 0.22)!
      : Color.lerp(accent, AppColors.lightTextPrimary, 0.14)!;
}

/// Single deduplicated image widget shared across flagship monographs,
/// archive gallery cards, and the case study dossier modal.
Widget _projectImage(BuildContext context, ProjectItem p) {
  final fallbackPlaceholder = ColoredBox(
    color: AppColors.recessedOf(context),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.layers_outlined,
            size: 28,
            color: AppColors.textMutedOf(context),
          ),
          const SizedBox(height: 6),
          Text(
            p.slug.toUpperCase(),
            style: AppTheme.mono(
              fontSize: 10.5,
              color: AppColors.textMutedOf(context),
            ),
          ),
        ],
      ),
    ),
  );

  final localAsset = Image.asset(
    'assets/images/projects/${p.slug}.jpg',
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => fallbackPlaceholder,
  );

  if (p.imageUrl.trim().isNotEmpty) {
    return Image.network(
      p.imageUrl.trim(),
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => localAsset,
    );
  }
  return localAsset;
}

class _FlagshipMonographRow extends StatefulWidget {
  final ProjectItem project;
  final int indexNumber;
  final bool reverse;
  final bool isWide;
  final VoidCallback onCaseStudy;

  const _FlagshipMonographRow({
    required this.project,
    required this.indexNumber,
    required this.reverse,
    required this.isWide,
    required this.onCaseStudy,
  });

  @override
  State<_FlagshipMonographRow> createState() => _FlagshipMonographRowState();
}

class _FlagshipMonographRowState extends State<_FlagshipMonographRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final accent = _projectAccent(p.category, p.slug);
    final accentInk = _accentInkOf(context, accent);
    final border = AppColors.borderOf(context);
    final idxLabel = widget.indexNumber.toString().padLeft(2, '0');

    final mediaBlock = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onCaseStudy,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _hovered ? accent : border,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: AppColors.isDark(context)
                      ? (_hovered ? 0.36 : 0.22)
                      : (_hovered ? 0.1 : 0.05),
                ),
                blurRadius: _hovered ? 20 : 10,
                offset: Offset(0, _hovered ? 8 : 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedScale(
                    scale: _hovered ? 1.035 : 1.0,
                    duration: const Duration(milliseconds: 360),
                    curve: Curves.easeOutCubic,
                    child: _projectImage(context, p),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: SpecTag(
                      label: 'FLAGSHIP • ${p.category}',
                      color: accent,
                      solidOverlay: true,
                      showDot: true,
                      uppercase: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    final dossierBlock = SheetCard(
      elevated: true,
      accentColor: accent,
      showTopAccentBar: true,
      showCornerTicks: true,
      padding: EdgeInsets.all(widget.isWide ? 30 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SYSTEM $idxLabel',
                style: AppTheme.mono(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMutedOf(context),
                  letterSpacing: 1.0,
                ),
              ),
              SpecTag(
                label: p.category,
                color: accent,
                uppercase: true,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            p.title,
            style: AppTheme.heading(
              fontSize: widget.isWide ? 34 : 26,
              color: AppColors.textPrimaryOf(context),
              letterSpacing: -1.0,
            ),
          ),
          if (p.tagline.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              p.tagline,
              style: AppTheme.mono(
                fontSize: 12,
                color: accentInk,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            p.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondaryOf(context),
                ),
          ),
          if (p.highlights.isNotEmpty) ...[
            const SizedBox(height: 18),
            Divider(height: 1, color: border),
            const SizedBox(height: 14),
            ...p.highlights.map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        width: 5.5,
                        height: 5.5,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(1.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        h,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimaryOf(context),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (p.techStack.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: p.techStack
                  .map((t) => SpecTag(label: t, color: accent))
                  .toList(),
            ),
          ],
          const SizedBox(height: 22),
          Divider(height: 1, color: border),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              TacticalButton(
                label: 'Case Study',
                trailingArrow: true,
                compact: true,
                onPressed: widget.onCaseStudy,
              ),
              if (p.githubUrl.isNotEmpty)
                TacticalButton(
                  label: 'GitHub',
                  iconWidget: GitHubIcon(
                    size: 14.5,
                    color: AppColors.textPrimaryOf(context),
                  ),
                  secondary: true,
                  compact: true,
                  onPressed: () => launchExternalUrl(p.githubUrl),
                ),
              if (p.liveUrl.isNotEmpty)
                TacticalButton(
                  label: 'Live Demo',
                  icon: Icons.open_in_new_rounded,
                  secondary: true,
                  compact: true,
                  onPressed: () => launchExternalUrl(p.liveUrl),
                ),
            ],
          ),
        ],
      ),
    );

    if (!widget.isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          mediaBlock,
          const SizedBox(height: 16),
          dossierBlock,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: widget.reverse
          ? [
              Expanded(flex: 5, child: dossierBlock),
              const SizedBox(width: 28),
              Expanded(flex: 7, child: mediaBlock),
            ]
          : [
              Expanded(flex: 7, child: mediaBlock),
              const SizedBox(width: 28),
              Expanded(flex: 5, child: dossierBlock),
            ],
    );
  }
}

class _GalleryProjectCard extends StatefulWidget {
  final ProjectItem project;
  final int indexNumber;
  final bool stretchHeight;
  final VoidCallback onTap;

  const _GalleryProjectCard({
    required this.project,
    required this.indexNumber,
    required this.stretchHeight,
    required this.onTap,
  });

  @override
  State<_GalleryProjectCard> createState() => _GalleryProjectCardState();
}

class _GalleryProjectCardState extends State<_GalleryProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final accent = _projectAccent(p.category, p.slug);
    final accentInk = _accentInkOf(context, accent);
    final border = AppColors.borderOf(context);
    final idxLabel = widget.indexNumber.toString().padLeft(2, '0');
    final extraTags = p.techStack.length > 4 ? p.techStack.length - 4 : 0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: SheetCard(
        accentColor: accent,
        showTopAccentBar: false,
        showCornerTicks: true,
        padding: EdgeInsets.zero,
        onTap: widget.onTap,
        child: Column(
          mainAxisSize:
              widget.stretchHeight ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedScale(
                        scale: _hovered ? 1.045 : 1.0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        child: _projectImage(context, p),
                      ),
                      Positioned(
                        top: 10,
                        left: 10,
                        child: SpecTag(
                          label: p.category,
                          color: accent,
                          solidOverlay: true,
                          showDot: p.isFlagship,
                          uppercase: true,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: border),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'ARC // $idxLabel',
                            style: AppTheme.mono(
                              fontSize: 10.5,
                              color: AppColors.textMutedOf(context),
                              letterSpacing: 0.7,
                            ),
                          ),
                          if (p.isFlagship)
                            Text(
                              'FLAGSHIP',
                              style: AppTheme.mono(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: accentInk,
                                letterSpacing: 0.8,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.textPrimaryOf(context),
                              fontSize: 19,
                              letterSpacing: -0.4,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        p.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondaryOf(context),
                              fontSize: 13.5,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (p.techStack.isNotEmpty) ...[
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        ...p.techStack
                            .take(4)
                            .map((t) => SpecTag(label: t)),
                        if (extraTags > 0) SpecTag(label: '+$extraTags'),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],
                  Divider(height: 1, color: border),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (p.githubUrl.isNotEmpty)
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => launchExternalUrl(p.githubUrl),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 3,
                              horizontal: 2,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GitHubIcon(
                                  size: 14,
                                  color: AppColors.textPrimaryOf(context),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'GitHub',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Case Study',
                            style: AppTheme.mono(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: _hovered
                                  ? accentInk
                                  : AppColors.textPrimaryOf(context),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: _hovered
                                ? accentInk
                                : AppColors.textMutedOf(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CaseMeta {
  final String role;
  final String duration;
  final String challenge;
  final String impact;

  const _CaseMeta({
    required this.role,
    required this.duration,
    required this.challenge,
    required this.impact,
  });
}

class _MetaBlock extends StatelessWidget {
  final String label;
  final String value;

  const _MetaBlock(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.recessedOf(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderOf(context), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTheme.mono(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textMutedOf(context),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightPanel extends StatelessWidget {
  final String label;
  final String body;
  final Color color;

  const _InsightPanel({
    required this.label,
    required this.body,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final labelColor = _accentInkOf(context, color);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.09 : 0.055),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.36 : 0.28),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTheme.mono(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textPrimaryOf(context),
                ),
          ),
        ],
      ),
    );
  }
}
