import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';
import 'brand_icons.dart';

class ProjectsSection extends StatefulWidget {
  final List<ProjectItem> projects;
  final GlobalKey flagshipKey;
  final GlobalKey projectsKey;

  const ProjectsSection({
    super.key,
    required this.projects,
    required this.flagshipKey,
    required this.projectsKey,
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
    final isWide = width >= 920;
    final gridCols = width >= 1060 ? 3 : (width >= 680 ? 2 : 1);

    return Column(
      children: [
        if (flagship.isNotEmpty)
          RevealSection(
            delayMs: 100,
            child: Container(
              key: widget.flagshipKey,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1360),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        tag: 'FLAGSHIP SPOTLIGHT',
                        title: 'WeedGuard AI & Hydro IQ',
                        subtitle:
                            'Production-grade AI and real-time Supabase systems engineered for precision agriculture and smart water intelligence.',
                      ),
                      const SizedBox(height: 32),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isWide ? 2 : 1,
                          crossAxisSpacing: 24,
                          mainAxisSpacing: 24,
                          mainAxisExtent: isWide ? 450 : 465,
                        ),
                        itemCount: flagship.length,
                        itemBuilder: (context, index) => _ProjectCard(
                          project: flagship[index],
                          isFlagship: true,
                          onTap: () => _showCaseStudyDialog(flagship[index]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        RevealSection(
          delayMs: 140,
          child: Container(
            key: widget.projectsKey,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1360),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      tag: 'ENGINEERING PORTFOLIO',
                      title: 'Featured GitHub Builds',
                      subtitle:
                          'Click any project to inspect its case study, architecture highlights, and source repository.',
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: categories.map((cat) {
                        final selected = cat == _selectedCategory;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: selected,
                          selectedColor:
                              AppColors.primary.withValues(alpha: 0.26),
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
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      child: GridView.builder(
                        key: ValueKey(_selectedCategory),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gridCols,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                          mainAxisExtent: 360,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => _ProjectCard(
                          project: filtered[index],
                          isFlagship: false,
                          onTap: () => _showCaseStudyDialog(filtered[index]),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showCaseStudyDialog(ProjectItem p) {
    final caseStudy = _caseStudyMeta(p);
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Project Case Study',
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, _, __) => Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660, maxHeight: 720),
            child: GlassHoverCard(
              glowColor: AppColors.accent,
              padding: const EdgeInsets.all(28),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        TechBadge(
                          label: p.isFlagship
                              ? 'FLAGSHIP • ${p.category}'
                              : p.category,
                          color: AppColors.accent,
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(p.title, style: Theme.of(ctx).textTheme.headlineMedium),
                    if (p.tagline.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        p.tagline,
                        style: AppTheme.mono(
                          fontSize: 13,
                          color: AppColors.sky,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _MetaPill('Role', caseStudy.role),
                        _MetaPill('Duration', caseStudy.duration),
                        _MetaPill('Category', p.category),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(p.description, style: Theme.of(ctx).textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    _CaseBlock('Challenge', caseStudy.challenge, AppColors.warmHighlight),
                    const SizedBox(height: 12),
                    _CaseBlock('Impact', caseStudy.impact, AppColors.success),
                    if (p.highlights.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      ...p.highlights.map(
                        (h) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                size: 17,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 8),
                              Expanded(child: Text(h)),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                          p.techStack.map((t) => TechBadge(label: t)).toList(),
                    ),
                    const SizedBox(height: 24),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        if (p.githubUrl.isNotEmpty)
                          GradientButton(
                            label: 'View on GitHub',
                            icon: Icons.code_rounded,
                            onPressed: () => launchExternalUrl(p.githubUrl),
                          ),
                        if (p.liveUrl.isNotEmpty)
                          GradientButton(
                            label: 'Live Demo',
                            icon: Icons.open_in_new_rounded,
                            outlined: true,
                            onPressed: () => launchExternalUrl(p.liveUrl),
                          ),
                      ],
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

  _CaseStudyMeta _caseStudyMeta(ProjectItem p) {
    if (p.slug.contains('weed')) {
      return const _CaseStudyMeta(
        role: 'Lead Mobile & AI Engineer',
        duration: '2025 – Present',
        challenge:
            'Accurate real-time crop vs. weed distinction across variable field lighting on mobile devices.',
        impact:
            'Enables targeted spot-treatment recommendations, reducing unnecessary herbicide usage.',
      );
    }
    if (p.slug.contains('hydro')) {
      return const _CaseStudyMeta(
        role: 'Full-Stack & Telemetry Architect',
        duration: '2025 – Present',
        challenge:
            'Detecting subtle water-usage anomalies and presenting actionable conservation telemetry in real time.',
        impact:
            'Centralizes usage analytics and automated leak alerts in a responsive Flutter + Supabase dashboard.',
      );
    }
    if (p.slug.contains('phish')) {
      return const _CaseStudyMeta(
        role: 'Security Engineer',
        duration: '2025',
        challenge:
            'Evaluating deceptive URLs and obfuscated redirects quickly on mobile.',
        impact:
            'Surfaces phishing risk indicators before users open malicious links.',
      );
    }
    return _CaseStudyMeta(
      role: 'Creator & Full-Stack Engineer',
      duration: '2025 – 2026',
      challenge:
          'Designing a fast, maintainable architecture with clean UX across devices.',
      impact:
          'Shipped as open-source on GitHub with modular ${p.category} components.',
    );
  }
}

class _CaseStudyMeta {
  final String role;
  final String duration;
  final String challenge;
  final String impact;

  const _CaseStudyMeta({
    required this.role,
    required this.duration,
    required this.challenge,
    required this.impact,
  });
}

class _MetaPill extends StatelessWidget {
  final String label;
  final String value;

  const _MetaPill(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTheme.mono(fontSize: 10.5, color: AppColors.textMuted)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        ],
      ),
    );
  }
}

class _CaseBlock extends StatelessWidget {
  final String title;
  final String body;
  final Color color;

  const _CaseBlock(this.title, this.body, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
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

class _ProjectCard extends StatelessWidget {
  final ProjectItem project;
  final bool isFlagship;
  final VoidCallback onTap;

  const _ProjectCard({
    required this.project,
    required this.isFlagship,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = _accentForCategory(project.category, project.slug);
    return GlassHoverCard(
      enableTilt: true,
      glowColor: accent,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Animated mockup header
          Container(
            height: isFlagship ? 162 : 118,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.34),
                  AppColors.secondary.withValues(alpha: 0.24),
                  AppColors.surface,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: project.imageUrl.isNotEmpty
                      ? Image.network(
                          project.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.asset(
                            'assets/images/projects/${project.slug}.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const SizedBox.shrink(),
                          ),
                        )
                      : Image.asset(
                          'assets/images/projects/${project.slug}.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.15),
                          AppColors.card.withValues(alpha: 0.55),
                        ],
                      ),
                    ),
                  ),
                ),
                // Subtle UI mockup lines
                Positioned(
                  right: 18,
                  bottom: 14,
                  child: Opacity(
                    opacity: 0.25,
                    child: Container(
                      width: isFlagship ? 140 : 100,
                      height: isFlagship ? 64 : 46,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(height: 6, width: 48, color: Colors.white),
                          const SizedBox(height: 6),
                          Container(height: 4, width: 76, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(
                          _iconForProject(project.slug, project.category),
                          color: accent,
                          size: 20,
                        ),
                      ),
                      const Spacer(),
                      TechBadge(
                        label: isFlagship ? 'FLAGSHIP' : project.category,
                        color: accent,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.title,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isFlagship && project.tagline.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      project.tagline,
                      style: AppTheme.mono(fontSize: 11.5, color: accent),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    project.description,
                    maxLines: isFlagship ? 3 : 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: project.techStack
                        .take(isFlagship ? 4 : 3)
                        .map((t) => TechBadge(label: t))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (project.githubUrl.isNotEmpty)
                        _CardActionLink(
                          iconWidget: GitHubIcon(
                            size: 14,
                            color: AppColors.sky,
                          ),
                          label: 'GitHub',
                          onTap: () => launchExternalUrl(project.githubUrl),
                        ),
                      if (project.liveUrl.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        _CardActionLink(
                          icon: Icons.open_in_new_rounded,
                          label: 'Live Preview',
                          onTap: () => launchExternalUrl(project.liveUrl),
                        ),
                      ],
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
    );
  }

  Color _accentForCategory(String category, String slug) {
    if (slug.contains('hydro')) return AppColors.sky;
    if (slug.contains('weed')) return AppColors.success;
    switch (category.toLowerCase()) {
      case 'cybersecurity':
        return AppColors.success;
      case 'ai':
        return AppColors.secondary;
      case 'python':
        return AppColors.accent;
      default:
        return AppColors.primary;
    }
  }

  IconData _iconForProject(String slug, String category) {
    if (slug.contains('hydro')) return Icons.water_drop_outlined;
    if (slug.contains('weed')) return Icons.eco_outlined;
    if (category.toLowerCase() == 'cybersecurity') return Icons.security_rounded;
    if (category.toLowerCase() == 'python') return Icons.terminal_rounded;
    return Icons.layers_outlined;
  }
}

class _CardActionLink extends StatelessWidget {
  final IconData? icon;
  final Widget? iconWidget;
  final String label;
  final VoidCallback onTap;

  const _CardActionLink({
    this.icon,
    this.iconWidget,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            iconWidget ?? Icon(icon, size: 14, color: AppColors.sky),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.sky,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
