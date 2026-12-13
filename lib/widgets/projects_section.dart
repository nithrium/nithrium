import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../theme/app_theme.dart';
import 'portfolio_widgets.dart';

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
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        tag: '03 // FLAGSHIP SPOTLIGHT',
                        title: 'WeedGuard AI & Hydro IQ',
                        subtitle:
                            'High-impact AI and real-time Supabase systems built for precision agriculture and smart water intelligence.',
                      ),
                      const SizedBox(height: 32),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isWide ? 2 : 1,
                          crossAxisSpacing: 24,
                          mainAxisSpacing: 24,
                          mainAxisExtent: isWide ? 430 : 450,
                        ),
                        itemCount: flagship.length,
                        itemBuilder: (context, index) => _ProjectCard(
                          project: flagship[index],
                          isFlagship: true,
                          onTap: () => _showProjectDialog(flagship[index]),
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(
                      tag: '04 // ENGINEERING PORTFOLIO',
                      title: 'Featured GitHub Builds',
                      subtitle:
                          'Filterable showcase across AI, Cybersecurity, Flutter, Python, and Full-Stack Web.',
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
                              AppColors.primary.withValues(alpha: 0.28),
                          backgroundColor:
                              AppColors.card.withValues(alpha: 0.8),
                          side: BorderSide(
                            color: selected
                                ? AppColors.accent
                                : AppColors.glassBorder,
                          ),
                          labelStyle: TextStyle(
                            color: selected
                                ? AppColors.textPrimary
                                : AppColors.textMuted,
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
                          mainAxisExtent: 350,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => _ProjectCard(
                          project: filtered[index],
                          isFlagship: false,
                          onTap: () => _showProjectDialog(filtered[index]),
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

  void _showProjectDialog(ProjectItem p) {
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Project Details',
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, _, __) => Center(
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580, maxHeight: 680),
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
                          label: p.isFlagship ? 'FLAGSHIP // ${p.category}' : p.category,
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
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(p.description, style: Theme.of(ctx).textTheme.bodyLarge),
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
          // Visual header / project preview banner
          Container(
            height: isFlagship ? 148 : 112,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  accent.withValues(alpha: 0.34),
                  AppColors.secondary.withValues(alpha: 0.22),
                  AppColors.surface,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                if (project.imageUrl.isNotEmpty)
                  Positioned.fill(
                    child: Image.network(
                      project.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.card.withValues(alpha: 0.85),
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
                          color: AppColors.background.withValues(alpha: 0.72),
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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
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
                          icon: Icons.code_rounded,
                          label: 'GitHub',
                          onTap: () => launchExternalUrl(project.githubUrl),
                        ),
                      if (project.liveUrl.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        _CardActionLink(
                          icon: Icons.open_in_new_rounded,
                          label: 'Live Demo',
                          onTap: () => launchExternalUrl(project.liveUrl),
                        ),
                      ],
                      const Spacer(),
                      Text(
                        'Details →',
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
    if (slug.contains('hydro')) return AppColors.accent;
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
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CardActionLink({
    required this.icon,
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
            Icon(icon, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 5),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
