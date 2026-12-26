import 'package:flutter/material.dart';
import '../models/portfolio_models.dart';
import '../services/portfolio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/about_timeline_section.dart';
import '../widgets/animated_background.dart';
import '../widgets/certificates_section.dart';
import '../widgets/contact_footer_section.dart';
import '../widgets/floating_navbar.dart';
import '../widgets/hero_section.dart';
import '../widgets/portfolio_widgets.dart';
import '../widgets/projects_section.dart';
import '../widgets/skills_section.dart';

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomePage({
    super.key,
    this.isDarkMode = true,
    this.onToggleTheme = _noop,
  });

  static void _noop() {}

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = PortfolioService();
  final _scrollCtrl = ScrollController();

  final _heroKey = GlobalKey();
  final _aboutKey = GlobalKey();
  final _skillsKey = GlobalKey();
  final _flagshipKey = GlobalKey();
  final _projectsKey = GlobalKey();
  final _certsKey = GlobalKey();
  final _contactKey = GlobalKey();

  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  late Future<PortfolioData> _futureData;
  bool _sendingMessage = false;
  double _scrollOffset = 0;
  double _scrollProgress = 0;
  String _activeSection = 'hero';
  Offset _pointerPosition = Offset.zero;

  static const _navItems = [
    NavSectionItem(id: 'about', label: 'About'),
    NavSectionItem(id: 'skills', label: 'Skills'),
    NavSectionItem(id: 'flagship', label: 'Flagship'),
    NavSectionItem(id: 'projects', label: 'Projects'),
    NavSectionItem(id: 'certs', label: 'Certificates'),
    NavSectionItem(id: 'contact', label: 'Contact'),
  ];

  @override
  void initState() {
    super.initState();
    _futureData = _service.loadPortfolio();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollCtrl.hasClients) return;
    final pos = _scrollCtrl.position;
    final max = pos.maxScrollExtent <= 0 ? 1.0 : pos.maxScrollExtent;
    final nextProgress = (pos.pixels / max).clamp(0.0, 1.0);
    final nextActive = _detectActiveSection();

    if ((pos.pixels - _scrollOffset).abs() > 2 ||
        nextActive != _activeSection) {
      setState(() {
        _scrollOffset = pos.pixels;
        _scrollProgress = nextProgress;
        _activeSection = nextActive;
      });
    }
  }

  String _detectActiveSection() {
    final sections = <String, GlobalKey>{
      'contact': _contactKey,
      'certs': _certsKey,
      'projects': _projectsKey,
      'flagship': _flagshipKey,
      'skills': _skillsKey,
      'about': _aboutKey,
      'hero': _heroKey,
    };

    for (final entry in sections.entries) {
      final ctx = entry.value.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null) continue;
      final dy = box.localToGlobal(Offset.zero).dy;
      if (dy <= 240) return entry.key;
    }
    return 'hero';
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  void _scrollToSection(String id) {
    final map = <String, GlobalKey>{
      'hero': _heroKey,
      'about': _aboutKey,
      'skills': _skillsKey,
      'flagship': _flagshipKey,
      'projects': _projectsKey,
      'certs': _certsKey,
      'contact': _contactKey,
    };
    final ctx = map[id]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 650),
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
            backgroundColor: AppColors.success,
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

  PortfolioData _sanitizeForDisplay(PortfolioData raw) {
    final p = raw.profile;
    final cleanWeb = p.websiteUrl.contains('publicvm.com') ||
            p.websiteUrl.trim().isEmpty
        ? 'https://nithrium.duckdns.org'
        : p.websiteUrl;
    final cleanProfile = ProfileSettings(
      id: p.id,
      fullName: p.fullName,
      handle: p.handle,
      headline: p.headline,
      subheadline: p.subheadline,
      aboutText: p.aboutText.replaceAll(RegExp(r'Supabase', caseSensitive: false), 'Cloud DB'),
      location: p.location,
      email: p.email,
      websiteUrl: cleanWeb,
      githubUrl: p.githubUrl,
      linkedinUrl: p.linkedinUrl,
      resumeUrl: p.resumeUrl,
      avatarUrl: p.avatarUrl,
      availableForWork: p.availableForWork,
    );

    final cleanProjects = raw.projects.map((proj) {
      return ProjectItem(
        id: proj.id,
        title: proj.title == 'PhisEye' ? 'PhishEye' : proj.title,
        slug: proj.slug,
        tagline: proj.tagline,
        description: proj.description
            .replaceAll(RegExp(r'Supabase', caseSensitive: false), 'Cloud DB'),
        category: proj.category,
        techStack: proj.techStack
            .map((t) =>
                t.toLowerCase() == 'supabase' ? 'Cloud DB' : t)
            .toList(),
        githubUrl: proj.githubUrl,
        liveUrl: proj.liveUrl,
        imageUrl: proj.imageUrl,
        highlights: proj.highlights,
        isFlagship: proj.isFlagship,
        isFeatured: proj.isFeatured,
        displayOrder: proj.displayOrder,
      );
    }).toList();

    final existingSlugs = cleanProjects.map((e) => e.slug.toLowerCase()).toSet();
    for (final extra in ProjectItem.fallbackList()) {
      if (!existingSlugs.contains(extra.slug.toLowerCase())) {
        cleanProjects.add(extra);
      }
    }

    final cleanSkills = raw.skills.map((s) {
      return SkillItem(
        id: s.id,
        name: s.name
            .replaceAll(RegExp(r'Supabase\s*&\s*PostgreSQL', caseSensitive: false),
                'PostgreSQL & Cloud DB')
            .replaceAll(RegExp(r'Supabase', caseSensitive: false), 'Cloud DB'),
        category: s.category,
        proficiency: s.proficiency,
        displayOrder: s.displayOrder,
      );
    }).toList();

    return PortfolioData(
      profile: cleanProfile,
      projects: cleanProjects,
      education: raw.education,
      skills: cleanSkills,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MouseRegion(
        onHover: (event) {
          if ((event.position - _pointerPosition).distance > 12) {
            setState(() => _pointerPosition = event.position);
          }
        },
        child: FutureBuilder<PortfolioData>(
          future: _futureData,
          builder: (context, snapshot) {
            final data = _sanitizeForDisplay(
              snapshot.data ??
                  PortfolioData(
                    profile: ProfileSettings.fallback(),
                    projects: ProjectItem.fallbackList(),
                    education: EducationItem.fallbackList(),
                    skills: SkillItem.fallbackList(),
                  ),
            );

            return Stack(
              children: [
                Positioned.fill(
                  child: AnimatedPortfolioBackground(
                    scrollOffset: _scrollOffset,
                    pointerPosition: _pointerPosition,
                  ),
                ),
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _scrollCtrl,
                    child: Column(
                      children: [
                        Container(
                          key: _heroKey,
                          child: HeroSection(
                            profile: data.profile,
                            projectCount: data.projects.length,
                            onExploreTap: () => _scrollToSection('flagship'),
                            onContactTap: () => _scrollToSection('contact'),
                          ),
                        ),
                        Container(
                          key: _aboutKey,
                          child: SectionScenery(
                            assetPath: 'assets/images/horizon_backdrop.jpg',
                            opacity: 0.58,
                            child: AboutTimelineSection(
                              profile: data.profile,
                              education: data.education,
                              projectCount: data.projects.length,
                            ),
                          ),
                        ),
                        Container(
                          key: _skillsKey,
                          child: SectionScenery(
                            assetPath: 'assets/images/nebula_backdrop.jpg',
                            opacity: 0.62,
                            child: SkillsSection(skills: data.skills),
                          ),
                        ),
                        SectionScenery(
                          assetPath: 'assets/images/aurora_backdrop.png',
                          opacity: 0.56,
                          child: ProjectsSection(
                            projects: data.projects,
                            flagshipKey: _flagshipKey,
                            projectsKey: _projectsKey,
                          ),
                        ),
                        Container(
                          key: _certsKey,
                          child: const SectionScenery(
                            assetPath: 'assets/images/nebula_backdrop.jpg',
                            opacity: 0.58,
                            child: CertificatesSection(),
                          ),
                        ),
                        Container(
                          key: _contactKey,
                          child: SectionScenery(
                            assetPath: 'assets/images/horizon_backdrop.jpg',
                            opacity: 0.62,
                            child: ContactSection(
                              profile: data.profile,
                              nameCtrl: _nameCtrl,
                              emailCtrl: _emailCtrl,
                              subjectCtrl: _subjectCtrl,
                              messageCtrl: _messageCtrl,
                              sending: _sendingMessage,
                              onSubmit: _submitContactForm,
                            ),
                          ),
                        ),
                        PortfolioFooter(
                          profile: data.profile,
                          onBackToTop: () => _scrollToSection('hero'),
                          onAdminTap: () =>
                              Navigator.of(context).pushNamed('/admin'),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: FloatingNavbar(
                    handle: data.profile.handle,
                    items: _navItems,
                    activeSection: _activeSection,
                    scrollProgress: _scrollProgress,
                    isScrolled: _scrollOffset > 28,
                    isDarkMode: widget.isDarkMode,
                    onToggleTheme: widget.onToggleTheme,
                    onSelectSection: _scrollToSection,
                    onAdminTap: () =>
                        Navigator.of(context).pushNamed('/admin'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
