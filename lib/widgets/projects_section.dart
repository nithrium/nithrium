import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'brand_icons.dart';
import 'portfolio_widgets.dart';

/// Apple product-page inspired Projects Showcase over projects_bg.jpg (rainy modern city):
/// - Flagship products alternate left-right with large cinematic imagery + overlapping glass panel.
/// - Remaining 10 GitHub builds use a filterable gallery with crisp high-contrast dark pill badges.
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

  @override
  Widget build(BuildContext context) {
    final flagship = widget.projects.where((p) => p.isFlagship).toList();
    final categories = ['All', 'AI', 'Cybersecurity', 'Flutter', 'Python', 'Web'];
    final filtered = _selectedCategory == 'All'
        ? widget.projects
        : widget.projects
            .where(
              (p) => p.category.toLowerCase() == _selectedCategory.toLowerCase(),
            )
            .toList();

    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 960;
    final gridCols = width >= 1080 ? 3 : (width >= 680 ? 2 : 1);

    return CinematicBackdrop(
      assetPath: 'assets/images/projects_bg.jpg',
      opacity: 0.72,
      scrollOffset: widget.scrollOffset,
      child: Column(
        children: [
          if (flagship.isNotEmpty)
            Container(
              key: widget.flagshipKey,
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                isWide ? 48 : 22,
                isWide ? 112 : 72,
                isWide ? 48 : 22,
                40,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1360),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const EditorialHeader(
                        eyebrow: 'Flagship Products',
                        title: 'Engineered like real products.',
                        subtitle:
                            'Two flagship systems uniting mobile engineering, computer vision, and real-time cloud telemetry.',
                      ),
                      const SizedBox(height: 56),
                      ...List.generate(
                        flagship.length,
                        (idx) => Padding(
                          padding: const EdgeInsets.only(bottom: 56),
                          child: _AppleFlagshipRow(
                            project: flagship[idx],
                            reverse: idx.isOdd,
                            isWide: isWide,
                            onCaseStudy: () =>
                                _showCaseStudyDialog(flagship[idx]),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Container(
            key: widget.projectsKey,
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              isWide ? 48 : 22,
              44,
              isWide ? 48 : 22,
              isWide ? 112 : 72,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditorialHeader(
                      eyebrow: 'Selected Archive',
                      title: 'Every shipped repository.',
                      subtitle:
                          'Select any build for its full engineering case study, challenge, and impact.',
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
                                  : AppColors.surface.withValues(alpha: 0.6),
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
                    const SizedBox(height: 32),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      child: GridView.builder(
                        key: ValueKey(_selectedCategory),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gridCols,
                          crossAxisSpacing: 22,
                          mainAxisSpacing: 22,
                          mainAxisExtent: 372,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => _GalleryProjectCard(
                          project: filtered[index],
                          onTap: () => _showCaseStudyDialog(filtered[index]),
                        ),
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
  }

  void _showCaseStudyDialog(ProjectItem p) {
    final meta = _caseStudyMeta(p);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Project Case Study',
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, _, __) => Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700, maxHeight: 740),
            child: GlassSurface(
              glowColor: AppColors.accent,
              fillOpacity: 0.88,
              padding: EdgeInsets.zero,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      child: SizedBox(
                        height: 220,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _projectImage(p),
                            Positioned(
                              top: 16,
                              left: 16,
                              child: FrostedPill(
                                label: p.isFlagship
                                    ? 'FLAGSHIP • ${p.category}'
                                    : p.category,
                                color: AppColors.accent,
                                darkOverlay: true,
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: IconButton.filled(
                                style: IconButton.styleFrom(
                                  backgroundColor: AppColors.background
                                      .withValues(alpha: 0.72),
                                ),
                                onPressed: () => Navigator.pop(ctx),
                                icon: const Icon(Icons.close_rounded,
                                    color: AppColors.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.title,
                              style: Theme.of(ctx).textTheme.headlineMedium),
                          if (p.tagline.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              p.tagline,
                              style: AppTheme.mono(
                                fontSize: 13,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _MetaBlock('Role', meta.role),
                              _MetaBlock('Duration', meta.duration),
                              _MetaBlock('Domain', p.category),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(p.description,
                              style: Theme.of(ctx).textTheme.bodyLarge),
                          const SizedBox(height: 16),
                          _InsightPanel(
                            'Challenge',
                            meta.challenge,
                            AppColors.warning,
                          ),
                          const SizedBox(height: 12),
                          _InsightPanel(
                            'Impact',
                            meta.impact,
                            AppColors.success,
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: p.techStack
                                .map((t) => FrostedPill(label: t))
                                .toList(),
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              if (p.githubUrl.isNotEmpty)
                                MagneticButton(
                                  label: 'View on GitHub',
                                  iconWidget: const GitHubIcon(
                                    size: 16,
                                    color: AppColors.textPrimary,
                                  ),
                                  onPressed: () =>
                                      launchExternalUrl(p.githubUrl),
                                ),
                              if (p.liveUrl.isNotEmpty)
                                MagneticButton(
                                  label: 'Live Demo',
                                  icon: Icons.open_in_new_rounded,
                                  secondary: true,
                                  onPressed: () => launchExternalUrl(p.liveUrl),
                                ),
                            ],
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
      transitionBuilder: (ctx, anim, _, child) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      ),
    );
  }

  static Widget _projectImage(ProjectItem p) {
    if (p.imageUrl.isNotEmpty) {
      return Image.network(
        p.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/projects/${p.slug}.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Container(color: AppColors.surface),
        ),
      );
    }
    return Image.asset(
      'assets/images/projects/${p.slug}.jpg',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: AppColors.surface),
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

class _AppleFlagshipRow extends StatefulWidget {
  final ProjectItem project;
  final bool reverse;
  final bool isWide;
  final VoidCallback onCaseStudy;

  const _AppleFlagshipRow({
    required this.project,
    required this.reverse,
    required this.isWide,
    required this.onCaseStudy,
  });

  @override
  State<_AppleFlagshipRow> createState() => _AppleFlagshipRowState();
}

class _AppleFlagshipRowState extends State<_AppleFlagshipRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final accent =
        p.slug.contains('hydro') ? AppColors.accent : AppColors.success;

    final mediaBlock = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onCaseStudy,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: _hovered ? 1.05 : 1.0,
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeOutCubic,
                  child: _ProjectsSectionImageHelper.build(p),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.background.withValues(alpha: 0.45),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 20,
                  left: 20,
                  child: FrostedPill(
                    label: 'FLAGSHIP',
                    color: accent,
                    darkOverlay: true,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final infoBlock = GlassSurface(
      glowColor: accent,
      fillOpacity: 0.56,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            p.title,
            style: AppTheme.heading(
              fontSize: widget.isWide ? 36 : 26,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            p.tagline,
            style: AppTheme.mono(fontSize: 12.5, color: accent),
          ),
          const SizedBox(height: 16),
          Text(
            p.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (p.highlights.isNotEmpty) ...[
            const SizedBox(height: 18),
            ...p.highlights.map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_rounded, size: 17, color: accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        h,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: p.techStack
                .map((t) => FrostedPill(label: t, color: accent))
                .toList(),
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              MagneticButton(
                label: 'Case Study',
                icon: Icons.north_east_rounded,
                compact: true,
                onPressed: widget.onCaseStudy,
              ),
              if (p.githubUrl.isNotEmpty)
                MagneticButton(
                  label: 'GitHub',
                  iconWidget: const GitHubIcon(
                    size: 15,
                    color: AppColors.textPrimary,
                  ),
                  secondary: true,
                  compact: true,
                  onPressed: () => launchExternalUrl(p.githubUrl),
                ),
            ],
          ),
        ],
      ),
    );

    if (!widget.isWide) {
      return Column(
        children: [
          mediaBlock,
          const SizedBox(height: 18),
          infoBlock,
        ],
      );
    }

    return Row(
      children: widget.reverse
          ? [
              Expanded(flex: 5, child: infoBlock),
              const SizedBox(width: 32),
              Expanded(flex: 7, child: mediaBlock),
            ]
          : [
              Expanded(flex: 7, child: mediaBlock),
              const SizedBox(width: 32),
              Expanded(flex: 5, child: infoBlock),
            ],
    );
  }
}

class _GalleryProjectCard extends StatefulWidget {
  final ProjectItem project;
  final VoidCallback onTap;

  const _GalleryProjectCard({required this.project, required this.onTap});

  @override
  State<_GalleryProjectCard> createState() => _GalleryProjectCardState();
}

class _GalleryProjectCardState extends State<_GalleryProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final accent = _accent(p.category, p.slug);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GlassSurface(
        enableTilt: true,
        glowColor: accent,
        fillOpacity: 0.46,
        onTap: widget.onTap,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 146,
              width: double.infinity,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _hovered ? 1.07 : 1.0,
                      duration: const Duration(milliseconds: 360),
                      curve: Curves.easeOutCubic,
                      child: _ProjectsSectionImageHelper.build(p),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.08),
                              AppColors.background.withValues(alpha: 0.48),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 12,
                      right: 12,
                      child: FrostedPill(
                        label: p.category,
                        color: accent,
                        darkOverlay: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.title,
                      style: Theme.of(context).textTheme.titleLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      p.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: p.techStack
                          .take(3)
                          .map((t) => FrostedPill(label: t, color: accent))
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (p.githubUrl.isNotEmpty)
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => launchExternalUrl(p.githubUrl),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GitHubIcon(
                                  size: 14,
                                  color: Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? AppColors.textPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'GitHub',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Spacer(),
                        Text(
                          'Case Study →',
                          style: AppTheme.mono(fontSize: 11.5, color: accent),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _accent(String category, String slug) {
    if (slug.contains('hydro')) return AppColors.accent;
    if (slug.contains('weed')) return AppColors.success;
    switch (category.toLowerCase()) {
      case 'cybersecurity':
        return AppColors.success;
      case 'ai':
        return AppColors.secondary;
      case 'python':
        return AppColors.sky;
      default:
        return AppColors.primary;
    }
  }
}

class _ProjectsSectionImageHelper {
  static Widget build(ProjectItem p) {
    if (p.imageUrl.isNotEmpty) {
      return Image.network(
        p.imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Image.asset(
          'assets/images/projects/${p.slug}.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(color: AppColors.surface),
        ),
      );
    }
    return Image.asset(
      'assets/images/projects/${p.slug}.jpg',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: AppColors.surface),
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
        color: AppColors.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.mono(fontSize: 10.5, color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _InsightPanel extends StatelessWidget {
  final String title;
  final String body;
  final Color color;

  const _InsightPanel(this.title, this.body, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTheme.mono(fontSize: 11.5, color: color)),
          const SizedBox(height: 4),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
