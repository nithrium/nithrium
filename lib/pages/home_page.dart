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
import '../widgets/projects_section.dart';
import '../widgets/skills_section.dart';

class HomePage extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomePage({
    super.key,
    this.isDarkMode = false,
    this.onToggleTheme = _noop,
  });

  static void _noop() {}

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = PortfolioService();
  final _scrollCtrl = ScrollController();
  final ValueNotifier<Offset> _pointerNotifier = ValueNotifier(Offset.zero);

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
  double _lastScrollOffset = 0;
  double _scrollProgress = 0;
  bool _navbarVisible = true;
  String _activeSection = 'hero';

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
    final pixels = pos.pixels;
    final max = pos.maxScrollExtent <= 0 ? 1.0 : pos.maxScrollExtent;
    final nextProgress = (pixels / max).clamp(0.0, 1.0);
    final nextActive = _detectActiveSection();

    // Hide navbar while scrolling down past 120px; reveal when scrolling up or near top.
    final delta = pixels - _lastScrollOffset;
    bool nextVisible = _navbarVisible;
    if (pixels <= 80) {
      nextVisible = true;
    } else if (delta > 6 && pixels > 120) {
      nextVisible = false;
    } else if (delta < -6) {
      nextVisible = true;
    }
    _lastScrollOffset = pixels;

    if ((pixels - _scrollOffset).abs() > 2 ||
        nextActive != _activeSection ||
        nextVisible != _navbarVisible) {
      setState(() {
        _scrollOffset = pixels;
        _scrollProgress = nextProgress;
        _activeSection = nextActive;
        _navbarVisible = nextVisible;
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
      if (dy <= 260) return entry.key;
    }
    return 'hero';
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    _pointerNotifier.dispose();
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
      if (!_navbarVisible) {
        setState(() => _navbarVisible = true);
      }
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 680),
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
          content: Text(
            'Please fill in your name, email, and message.',
            style: TextStyle(color: Color(0xFFFFFFFF)),
          ),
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
            content: Text(
              'Message sent! Thanks for reaching out.',
              style: TextStyle(color: Color(0xFFFFFFFF)),
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not send message right now. Please try email directly.',
              style: TextStyle(color: Color(0xFFFFFFFF)),
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sendingMessage = false);
    }
  }

  String _cleanText(String value) =>
      value.replaceAll(RegExp(r'Supabase', caseSensitive: false), 'Cloud DB');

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
      headline: _cleanText(p.headline),
      subheadline: _cleanText(p.subheadline),
      aboutText: _cleanText(p.aboutText),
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
        tagline: _cleanText(proj.tagline),
        description: _cleanText(proj.description),
        category: proj.category,
        techStack: proj.techStack
            .map((t) => t.toLowerCase() == 'supabase' ? 'Cloud DB' : t)
            .toList(),
        githubUrl: proj.githubUrl,
        liveUrl: proj.liveUrl,
        imageUrl: proj.imageUrl,
        highlights: proj.highlights.map(_cleanText).toList(),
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
            .replaceAll(
              RegExp(r'Supabase\s*&\s*PostgreSQL', caseSensitive: false),
              'PostgreSQL & Cloud DB',
            )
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
      backgroundColor: AppColors.bgOf(context),
      body: MouseRegion(
        onExit: (_) {
          if (_pointerNotifier.value != Offset.zero) {
            _pointerNotifier.value = Offset.zero;
          }
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerHover: (event) {
            if ((event.localPosition - _pointerNotifier.value).distance > 4) {
              _pointerNotifier.value = event.localPosition;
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
                    child: SingleChildScrollView(
                      controller: _scrollCtrl,
                      child: Column(
                        children: [
                          Container(
                            key: _heroKey,
                            child: HeroSection(
                              profile: data.profile,
                              projectCount: data.projects.length,
                              scrollOffset: _scrollOffset,
                              onExploreTap: () => _scrollToSection('flagship'),
                              onContactTap: () => _scrollToSection('contact'),
                            ),
                          ),
                          Container(
                            key: _aboutKey,
                            child: AboutTimelineSection(
                              profile: data.profile,
                              education: data.education,
                              projectCount: data.projects.length,
                              scrollOffset: _scrollOffset,
                            ),
                          ),
                          Container(
                            key: _skillsKey,
                            child: SkillsSection(
                              skills: data.skills,
                              scrollOffset: _scrollOffset,
                            ),
                          ),
                          ProjectsSection(
                            projects: data.projects,
                            flagshipKey: _flagshipKey,
                            projectsKey: _projectsKey,
                            scrollOffset: _scrollOffset,
                          ),
                          Container(
                            key: _certsKey,
                            child: CertificatesSection(
                              scrollOffset: _scrollOffset,
                            ),
                          ),
                          Container(
                            key: _contactKey,
                            child: ContactSection(
                              profile: data.profile,
                              nameCtrl: _nameCtrl,
                              emailCtrl: _emailCtrl,
                              subjectCtrl: _subjectCtrl,
                              messageCtrl: _messageCtrl,
                              sending: _sendingMessage,
                              scrollOffset: _scrollOffset,
                              onSubmit: _submitContactForm,
                            ),
                          ),
                          PortfolioFooter(
                            profile: data.profile,
                            scrollOffset: _scrollOffset,
                            onBackToTop: () => _scrollToSection('hero'),
                            onAdminTap: () =>
                                Navigator.of(context).pushNamed('/admin'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Isolated CAD crosshair & localized dot illumination layer
                  // (only this layer rebuilds on pointer hover).
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ValueListenableBuilder<Offset>(
                        valueListenable: _pointerNotifier,
                        builder: (context, pointer, _) {
                          return DraftingAtmosphereLayer(
                            pointerPosition: pointer,
                            scrollOffset: _scrollOffset,
                          );
                        },
                      ),
                    ),
                  ),
                  // Architectural floating navbar (auto-hides on scroll down, reveals on scroll up)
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
                      isVisible: _navbarVisible,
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
      ),
    );
  }
}
