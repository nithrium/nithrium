import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../services/portfolio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/portfolio_widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = PortfolioService();
  final _scrollCtrl = ScrollController();

  final _flagshipKey = GlobalKey();
  final _projectsKey = GlobalKey();
  final _educationKey = GlobalKey();
  final _skillsKey = GlobalKey();
  final _contactKey = GlobalKey();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  late Future<PortfolioData> _futureData;
  String _selectedCategory = 'All';
  bool _sendingMessage = false;

  @override
  void initState() {
    super.initState();
    _futureData = _service.loadPortfolio();
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> _submitContactForm() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _messageCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in your name, email, and message.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _sendingMessage = true);
    try {
      await _service.submitMessage(
        name: _nameCtrl.text,
        email: _emailCtrl.text,
        subject: _subjectCtrl.text,
        message: _messageCtrl.text,
      );
      _nameCtrl.clear();
      _emailCtrl.clear();
      _subjectCtrl.clear();
      _messageCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Message sent! Thanks for reaching out.'),
            backgroundColor: AppColors.primaryDim,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not send message: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sendingMessage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<PortfolioData>(
        future: _futureData,
        builder: (context, snapshot) {
          final data = snapshot.data ??
              PortfolioData(
                profile: ProfileSettings.fallback(),
                projects: ProjectItem.fallbackList(),
                education: EducationItem.fallbackList(),
                skills: SkillItem.fallbackList(),
              );

          return Column(
            children: [
              _buildNavbar(context, data.profile),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollCtrl,
                  child: Column(
                    children: [
                      _buildHeroSection(context, data),
                      _buildFlagshipSection(context, data.projects),
                      _buildProjectsSection(context, data.projects),
                      _buildEducationSection(context, data.education),
                      _buildSkillsSection(context, data.skills),
                      _buildContactSection(context, data.profile),
                      _buildFooter(context, data.profile),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNavbar(BuildContext context, ProfileSettings profile) {
    final isWide = MediaQuery.of(context).size.width >= 860;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.92),
        border: const Border(
          bottom: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Row(
            children: [
              Text(
                '<${profile.handle}/>',
                style: AppTheme.mono(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),
              if (isWide) ...[
                _navItem('Flagship', () => _scrollTo(_flagshipKey)),
                _navItem('Projects', () => _scrollTo(_projectsKey)),
                _navItem('Education', () => _scrollTo(_educationKey)),
                _navItem('Skills', () => _scrollTo(_skillsKey)),
                _navItem('Contact', () => _scrollTo(_contactKey)),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pushNamed('/admin'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.cardBorder),
                    foregroundColor: AppColors.textPrimary,
                  ),
                  icon: const Icon(Icons.admin_panel_settings_outlined, size: 16),
                  label: const Text('Admin'),
                ),
              ] else
                PopupMenuButton<String>(
                  icon: const Icon(Icons.menu, color: AppColors.textPrimary),
                  color: AppColors.card,
                  onSelected: (val) {
                    switch (val) {
                      case 'flagship':
                        _scrollTo(_flagshipKey);
                      case 'projects':
                        _scrollTo(_projectsKey);
                      case 'education':
                        _scrollTo(_educationKey);
                      case 'skills':
                        _scrollTo(_skillsKey);
                      case 'contact':
                        _scrollTo(_contactKey);
                      case 'admin':
                        Navigator.of(context).pushNamed('/admin');
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'flagship', child: Text('Flagship')),
                    PopupMenuItem(value: 'projects', child: Text('Projects')),
                    PopupMenuItem(value: 'education', child: Text('Education')),
                    PopupMenuItem(value: 'skills', child: Text('Skills')),
                    PopupMenuItem(value: 'contact', child: Text('Contact')),
                    PopupMenuItem(value: 'admin', child: Text('Admin Portal')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(String label, VoidCallback onTap) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  Widget _buildHeroSection(BuildContext context, PortfolioData data) {
    final profile = data.profile;
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: isWide ? 72 : 44,
      ),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.6, -0.4),
          radius: 1.2,
          colors: [
            Color(0x1800FF88),
            AppColors.background,
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Flex(
            direction: isWide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: isWide ? 7 : 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (profile.availableForWork)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'AVAILABLE FOR COLLABORATION & INTERNSHIPS',
                              style: AppTheme.mono(
                                fontSize: 11,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 22),
                    TerminalTypingText(
                      lines: [
                        'Hi There!',
                        "I'm ${profile.fullName},",
                        profile.headline,
                      ],
                      style: AppTheme.mono(
                        fontSize: isWide ? 24 : 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      profile.fullName,
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            fontSize: isWide ? 54 : 38,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile.subheadline,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 18,
                            color: AppColors.textPrimary.withValues(alpha: 0.88),
                          ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      profile.aboutText,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed: () => _scrollTo(_flagshipKey),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 16,
                            ),
                          ),
                          icon: const Icon(Icons.rocket_launch_outlined),
                          label: const Text(
                            'Explore Flagship Work',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _scrollTo(_contactKey),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(color: AppColors.cardBorder),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 16,
                            ),
                          ),
                          icon: const Icon(Icons.mail_outline),
                          label: const Text('Contact Me'),
                        ),
                        if (profile.resumeUrl.isNotEmpty)
                          OutlinedButton.icon(
                            onPressed: () => launchExternalUrl(profile.resumeUrl),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.secondary,
                              side: BorderSide(
                                color: AppColors.secondary.withValues(alpha: 0.45),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 16,
                              ),
                            ),
                            icon: const Icon(Icons.download_outlined),
                            label: const Text('Resume'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isWide) const SizedBox(width: 40) else const SizedBox(height: 32),
              Expanded(
                flex: isWide ? 4 : 0,
                child: HoverCard(
                  borderColor: AppColors.secondary,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.terminal, color: AppColors.primary, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'system_profile.json',
                            style: AppTheme.mono(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const Divider(color: AppColors.cardBorder, height: 24),
                      _statRow('Role', profile.headline),
                      _statRow('Location', profile.location),
                      _statRow('Flagship', 'WeedGuard AI & Hydro IQ'),
                      _statRow('Public Repos', '${data.projects.length}+ Featured'),
                      _statRow('Domain', 'nithrium.publicvm.com'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          ActionChip(
                            avatar: const Icon(Icons.code, size: 16),
                            label: const Text('GitHub'),
                            onPressed: () => launchExternalUrl(profile.githubUrl),
                          ),
                          ActionChip(
                            avatar: const Icon(Icons.work_outline, size: 16),
                            label: const Text('LinkedIn'),
                            onPressed: () => launchExternalUrl(profile.linkedinUrl),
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
      ),
    );
  }

  Widget _statRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              key,
              style: AppTheme.mono(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlagshipSection(BuildContext context, List<ProjectItem> all) {
    final flagship = all.where((p) => p.isFlagship).toList();
    if (flagship.isEmpty) return const SizedBox.shrink();
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Container(
      key: _flagshipKey,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '01 // FLAGSHIP SYSTEMS',
                title: 'WeedGuard AI & Hydro IQ',
                subtitle:
                    'Core flagship projects combining Flutter, AI/Computer Vision, and real-time Supabase intelligence.',
              ),
              const SizedBox(height: 32),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 2 : 1,
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 24,
                  mainAxisExtent: isWide ? 360 : 390,
                ),
                itemCount: flagship.length,
                itemBuilder: (context, index) {
                  final p = flagship[index];
                  return HoverCard(
                    onTap: () => _showProjectDialog(p),
                    borderColor: AppColors.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                p.slug.contains('hydro')
                                    ? Icons.water_drop_outlined
                                    : Icons.eco_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.title,
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                  Text(
                                    p.tagline,
                                    style: AppTheme.mono(
                                      fontSize: 12,
                                      color: AppColors.secondary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const TechBadge(
                              label: 'FLAGSHIP',
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          p.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        ...p.highlights.take(3).map(
                              (h) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline,
                                      size: 15,
                                      color: AppColors.primary,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        h,
                                        style: const TextStyle(fontSize: 13),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        const Spacer(),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: p.techStack
                              .take(4)
                              .map((t) => TechBadge(label: t))
                              .toList(),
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
    );
  }

  Widget _buildProjectsSection(BuildContext context, List<ProjectItem> all) {
    final categories = ['All', 'AI', 'Cybersecurity', 'Flutter', 'Python', 'Web'];
    final filtered = _selectedCategory == 'All'
        ? all
        : all
            .where(
              (p) => p.category.toLowerCase() == _selectedCategory.toLowerCase(),
            )
            .toList();

    final width = MediaQuery.of(context).size.width;
    final cols = width >= 1050 ? 3 : (width >= 680 ? 2 : 1);

    return Container(
      key: _projectsKey,
      width: double.infinity,
      color: AppColors.surface.withValues(alpha: 0.45),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '02 // GITHUB & ENGINEERING',
                title: 'Projects Portfolio',
                subtitle:
                    'Selected mobile, AI, cybersecurity, and full-stack builds from GitHub.',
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
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  mainAxisExtent: 270,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final p = filtered[index];
                  return HoverCard(
                    onTap: () => _showProjectDialog(p),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TechBadge(
                              label: p.category,
                              color: AppColors.primary,
                            ),
                            if (p.githubUrl.isNotEmpty)
                              IconButton(
                                tooltip: 'Open GitHub',
                                icon: const Icon(
                                  Icons.open_in_new,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                                onPressed: () => launchExternalUrl(p.githubUrl),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          p.title,
                          style: Theme.of(context).textTheme.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const Spacer(),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: p.techStack
                              .take(3)
                              .map((t) => TechBadge(label: t))
                              .toList(),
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
    );
  }

  Widget _buildEducationSection(
    BuildContext context,
    List<EducationItem> education,
  ) {
    return Container(
      key: _educationKey,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '03 // ACADEMIC BACKGROUND',
                title: 'Education',
                subtitle:
                    'Formal computer science foundation paired with hands-on security and AI engineering.',
              ),
              const SizedBox(height: 28),
              ...education.map(
                (edu) => Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: HoverCard(
                    borderColor: AppColors.secondary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.secondary.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.school_outlined,
                                color: AppColors.secondary,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    edu.institution,
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${edu.degree} — ${edu.fieldOfStudy}',
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${edu.startYear} – ${edu.endYear} • ${edu.location} • ${edu.grade}',
                                    style: AppTheme.mono(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (edu.description.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Text(
                            edu.description,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                        if (edu.highlights.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          ...edu.highlights.map(
                            (h) => Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.arrow_right,
                                    color: AppColors.secondary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      h,
                                      style: const TextStyle(fontSize: 13.5),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkillsSection(BuildContext context, List<SkillItem> skills) {
    final grouped = <String, List<SkillItem>>{};
    for (final s in skills) {
      grouped.putIfAbsent(s.category, () => []).add(s);
    }
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Container(
      key: _skillsKey,
      width: double.infinity,
      color: AppColors.surface.withValues(alpha: 0.45),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '04 // TECHNICAL ARSENAL',
                title: 'Skills & Stack',
              ),
              const SizedBox(height: 28),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isWide ? 3 : 1,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  mainAxisExtent: 290,
                ),
                itemCount: grouped.length,
                itemBuilder: (context, index) {
                  final entry = grouped.entries.elementAt(index);
                  return HoverCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.key,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const Divider(color: AppColors.cardBorder, height: 22),
                        ...entry.value.take(5).map(
                              (skill) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          skill.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          '${skill.proficiency}%',
                                          style: AppTheme.mono(
                                            fontSize: 11,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    LinearProgressIndicator(
                                      value: skill.proficiency / 100,
                                      backgroundColor: AppColors.surface,
                                      color: AppColors.primary,
                                      minHeight: 6,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ],
                                ),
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
    );
  }

  Widget _buildContactSection(
    BuildContext context,
    ProfileSettings profile,
  ) {
    final isWide = MediaQuery.of(context).size.width >= 880;
    return Container(
      key: _contactKey,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeader(
                tag: '05 // GET IN TOUCH',
                title: 'Contact & Inquiries',
                subtitle:
                    'Have a project, security audit, or collaboration in mind? Send a message directly.',
              ),
              const SizedBox(height: 28),
              Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: isWide ? 4 : 0,
                    child: HoverCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Direct Channels',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          _contactLink(
                            Icons.mail_outline,
                            profile.email,
                            'https://mail.google.com/mail/?view=cm&to=${profile.email}',
                          ),
                          _contactLink(
                            Icons.public,
                            profile.websiteUrl,
                            profile.websiteUrl,
                          ),
                          _contactLink(
                            Icons.code,
                            'github.com/${profile.handle}',
                            profile.githubUrl,
                          ),
                          _contactLink(
                            Icons.work_outline,
                            'LinkedIn Profile',
                            profile.linkedinUrl,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (isWide)
                    const SizedBox(width: 24)
                  else
                    const SizedBox(height: 24),
                  Expanded(
                    flex: isWide ? 6 : 0,
                    child: HoverCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _nameCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Your Name'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _emailCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Your Email'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _subjectCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Subject'),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _messageCtrl,
                            maxLines: 4,
                            decoration:
                                const InputDecoration(labelText: 'Message'),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed:
                                _sendingMessage ? null : _submitContactForm,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            icon: const Icon(Icons.send_outlined),
                            label: Text(
                              _sendingMessage ? 'Sending...' : 'Send Message',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contactLink(IconData icon, String label, String url) {
    return InkWell(
      onTap: () => launchExternalUrl(url),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: AppColors.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context, ProfileSettings profile) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 10,
            children: [
              Text(
                '© ${DateTime.now().year} ${profile.fullName} (${profile.handle}) • Built with Flutter + Supabase',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              TextButton.icon(
                onPressed: () => Navigator.of(context).pushNamed('/admin'),
                icon: const Icon(Icons.lock_outline, size: 15),
                label: const Text('Admin Portal'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProjectDialog(ProjectItem p) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(p.title),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (p.tagline.isNotEmpty) ...[
                  Text(
                    p.tagline,
                    style: AppTheme.mono(
                      fontSize: 13,
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(p.description),
                if (p.highlights.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ...p.highlights.map(
                    (h) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(h)),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: p.techStack.map((t) => TechBadge(label: t)).toList(),
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (p.githubUrl.isNotEmpty)
            TextButton.icon(
              onPressed: () => launchExternalUrl(p.githubUrl),
              icon: const Icon(Icons.code),
              label: const Text('GitHub'),
            ),
          if (p.liveUrl.isNotEmpty)
            TextButton.icon(
              onPressed: () => launchExternalUrl(p.liveUrl),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Live Demo'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
