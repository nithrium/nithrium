import 'dart:ui';
import 'package:flutter/material.dart';
import '../config/supabase_config.dart';
import '../models/portfolio_models.dart';
import '../services/portfolio_service.dart';
import '../theme/app_theme.dart';
import '../widgets/portfolio_widgets.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> with TickerProviderStateMixin {
  final _service = PortfolioService();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loading = false;
  String? _authError;
  String? _messagesNotice;
  PortfolioData? _data;
  List<ContactMessage> _messages = [];
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    if (_service.isAuthenticated) {
      _loadAdminData();
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _tabController.dispose();
    super.dispose();
  }

  String _friendlyError(Object error) {
    final raw = error.toString();
    return raw
        .replaceAll(RegExp(r'Supabase', caseSensitive: false), 'Cloud Auth')
        .replaceAll('Exception: ', '');
  }

  Future<void> _loadAdminData() async {
    setState(() {
      _loading = true;
      _messagesNotice = null;
    });

    try {
      final data = await _service.loadPortfolio();
      if (mounted) {
        setState(() => _data = data);
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Could not load portfolio data: ${_friendlyError(e)}',
            isError: true);
      }
    }

    try {
      final msgs = await _service.fetchMessages();
      if (mounted) {
        setState(() {
          _messages = msgs;
          _messagesNotice = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _messagesNotice =
              'Inbox access is restricted by current database role permissions. Content editing remains available.';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleLogin() async {
    setState(() {
      _loading = true;
      _authError = null;
    });
    try {
      await _service.signIn(_emailCtrl.text, _passwordCtrl.text);
      await _loadAdminData();
    } catch (e) {
      if (mounted) {
        setState(() => _authError = _friendlyError(e));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(color: AppColors.textPrimary)),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _messages.where((m) => !m.isRead).length;

    return Theme(
      data: AppTheme.darkTheme,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // Subtle luxury midnight studio background
            Positioned.fill(
              child: Opacity(
                opacity: 0.24,
                child: Image.asset(
                  'assets/images/hero_bg.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.background.withValues(alpha: 0.80),
                      AppColors.background.withValues(alpha: 0.90),
                      AppColors.background.withValues(alpha: 0.96),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: -120,
              right: -80,
              child: IgnorePointer(
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.16),
                        AppColors.primary.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _buildGlassAppBar(unreadCount),
                  Expanded(
                    child: !SupabaseConfig.isConfigured
                        ? _buildMissingConfigView()
                        : !_service.isAuthenticated
                            ? _buildLoginView()
                            : _loading && _data == null
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.accent,
                                    ),
                                  )
                                : TabBarView(
                                    controller: _tabController,
                                    children: [
                                      _buildProjectsTab(),
                                      _buildEducationTab(),
                                      _buildMessagesTab(),
                                      _ProfileEditorTab(
                                        profile: _data?.profile ??
                                            ProfileSettings.fallback(),
                                        onSave: (updated) async {
                                          await _service.updateProfile(updated);
                                          await _loadAdminData();
                                          _showSnack('Profile updated');
                                        },
                                      ),
                                    ],
                                  ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassAppBar(int unreadCount) {
    final isWide = MediaQuery.of(context).size.width >= 720;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.62),
            border: const Border(
              bottom: BorderSide(color: AppColors.glassBorder),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 32 : 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 34,
                        height: 34,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'nithrium • Admin Portal',
                        style: AppTheme.display(
                          fontSize: isWide ? 19 : 16,
                          letterSpacing: -0.4,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    MagneticButton(
                      label: 'View Site',
                      icon: Icons.public_rounded,
                      secondary: true,
                      compact: true,
                      onPressed: () =>
                          Navigator.of(context).pushReplacementNamed('/'),
                    ),
                    if (_service.isAuthenticated) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Refresh Data',
                        onPressed: _loading ? null : _loadAdminData,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.accent,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sign Out',
                        onPressed: () async {
                          await _service.signOut();
                          if (mounted) {
                            setState(() {
                              _data = null;
                              _messages = [];
                              _messagesNotice = null;
                            });
                          }
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.danger,
                          size: 20,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (_service.isAuthenticated)
                TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.accent,
                  indicatorWeight: 2.5,
                  dividerColor: Colors.transparent,
                  labelColor: AppColors.textPrimary,
                  unselectedLabelColor: AppColors.textMuted,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                  tabs: [
                    const Tab(
                      icon: Icon(Icons.layers_outlined, size: 18),
                      text: 'Projects',
                    ),
                    const Tab(
                      icon: Icon(Icons.school_outlined, size: 18),
                      text: 'Education',
                    ),
                    Tab(
                      icon: const Icon(Icons.mail_outline_rounded, size: 18),
                      text: 'Inbox ($unreadCount)',
                    ),
                    const Tab(
                      icon: Icon(Icons.person_outline_rounded, size: 18),
                      text: 'Profile',
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMissingConfigView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: GlassSurface(
            glowColor: AppColors.warning,
            fillOpacity: 0.62,
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FrostedPill(
                  label: 'ENVIRONMENT NOTICE',
                  color: AppColors.warning,
                ),
                const SizedBox(height: 16),
                Text(
                  'Backend Service Unavailable',
                  style: AppTheme.display(fontSize: 24, letterSpacing: -0.5),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Admin authentication and live content management are not configured for this build.',
                  style: TextStyle(color: AppColors.textSecondary, height: 1.6),
                ),
                const SizedBox(height: 24),
                MagneticButton(
                  label: 'Back to Portfolio',
                  icon: Icons.arrow_back_rounded,
                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed('/'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: GlassSurface(
            glowColor: AppColors.primary,
            fillOpacity: 0.60,
            borderRadius: 28,
            padding: const EdgeInsets.all(34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/images/logo.png',
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Admin Sign In',
                          style: AppTheme.display(
                            fontSize: 24,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'nithrium studio console',
                          style: AppTheme.mono(
                            fontSize: 11.5,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Authenticate with your administrator credentials to manage projects, education, profile, and inbox messages.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _emailCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Admin Email',
                    prefixIcon: Icon(
                      Icons.mail_outline_rounded,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordCtrl,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.textMuted,
                      size: 18,
                    ),
                  ),
                  obscureText: true,
                  onSubmitted: (_) => _handleLogin(),
                ),
                if (_authError != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      _authError!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _GradientActionButton(
                  label: _loading ? 'Signing In...' : 'Sign In',
                  icon: Icons.login_rounded,
                  loading: _loading,
                  onPressed: _loading ? null : _handleLogin,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProjectsTab() {
    final projects = _data?.projects ?? [];
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 12,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manage Projects',
                          style: AppTheme.display(
                            fontSize: 26,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          '${projects.length} entries synced with portfolio showcase',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    MagneticButton(
                      label: 'Add Project',
                      icon: Icons.add_rounded,
                      compact: true,
                      onPressed: () => _openProjectDialog(),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                ...projects.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GlassSurface(
                      fillOpacity: 0.50,
                      borderRadius: 20,
                      glowColor: p.isFlagship
                          ? AppColors.accent
                          : AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      p.title,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    FrostedPill(
                                      label: p.category,
                                      color: AppColors.primary,
                                    ),
                                    if (p.isFlagship)
                                      const FrostedPill(
                                        label: 'FLAGSHIP',
                                        color: AppColors.success,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  p.tagline,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          IconButton(
                            tooltip: 'Edit Project',
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppColors.accent,
                              size: 20,
                            ),
                            onPressed: () => _openProjectDialog(existing: p),
                          ),
                          IconButton(
                            tooltip: 'Delete Project',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.danger,
                              size: 20,
                            ),
                            onPressed: () async {
                              await _service.deleteProject(p.id);
                              await _loadAdminData();
                              _showSnack('Project deleted');
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openProjectDialog({ProjectItem? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final slugCtrl = TextEditingController(text: existing?.slug ?? '');
    final taglineCtrl = TextEditingController(text: existing?.tagline ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'AI');
    final techCtrl = TextEditingController(
      text: existing?.techStack.join(', ') ?? '',
    );
    final gitCtrl = TextEditingController(text: existing?.githubUrl ?? '');
    final liveCtrl = TextEditingController(text: existing?.liveUrl ?? '');
    final imgCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    bool isFlagship = existing?.isFlagship ?? false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: AppColors.glassBorder),
          ),
          title: Text(
            existing == null ? 'Add Project' : 'Edit Project',
            style: AppTheme.display(fontSize: 22, letterSpacing: -0.4),
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: slugCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Slug (unique)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: taglineCtrl,
                    decoration: const InputDecoration(labelText: 'Tagline'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: catCtrl,
                    decoration: const InputDecoration(
                      labelText:
                          'Category (AI, Flutter, Cybersecurity, Python, Web)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: techCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tech Stack (comma separated)',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: gitCtrl,
                    decoration: const InputDecoration(labelText: 'GitHub URL'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: liveCtrl,
                    decoration: const InputDecoration(labelText: 'Live URL'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: imgCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Screenshot Image URL',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: isFlagship,
                    activeThumbColor: AppColors.accent,
                    onChanged: (v) => setDialogState(() => isFlagship = v),
                    title: const Text('Flagship Project'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textSecondary)),
            ),
            _GradientActionButton(
              label: 'Save',
              compact: true,
              onPressed: () async {
                final item = ProjectItem(
                  id: existing?.id ?? '',
                  title: titleCtrl.text.trim(),
                  slug: slugCtrl.text.trim().isEmpty
                      ? titleCtrl.text.trim().toLowerCase().replaceAll(' ', '-')
                      : slugCtrl.text.trim(),
                  tagline: taglineCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  category: catCtrl.text.trim(),
                  techStack: techCtrl.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList(),
                  githubUrl: gitCtrl.text.trim(),
                  liveUrl: liveCtrl.text.trim(),
                  imageUrl: imgCtrl.text.trim(),
                  highlights: existing?.highlights ?? const [],
                  isFlagship: isFlagship,
                  isFeatured: true,
                  displayOrder: existing?.displayOrder ?? 10,
                );
                await _service.upsertProject(item, isNew: existing == null);
                if (ctx.mounted) Navigator.pop(ctx);
                await _loadAdminData();
                _showSnack('Project saved');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationTab() {
    final items = _data?.education ?? [];
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 12,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Manage Education',
                          style: AppTheme.display(
                            fontSize: 26,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          '${items.length} academic milestones',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    MagneticButton(
                      label: 'Add Education',
                      icon: Icons.add_rounded,
                      compact: true,
                      onPressed: () => _openEducationDialog(),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                ...items.map(
                  (edu) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GlassSurface(
                      fillOpacity: 0.50,
                      borderRadius: 20,
                      glowColor: AppColors.secondary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  edu.institution,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${edu.degree} • ${edu.fieldOfStudy} (${edu.startYear} - ${edu.endYear})',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit Education',
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppColors.accent,
                              size: 20,
                            ),
                            onPressed: () => _openEducationDialog(existing: edu),
                          ),
                          IconButton(
                            tooltip: 'Delete Education',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.danger,
                              size: 20,
                            ),
                            onPressed: () async {
                              await _service.deleteEducation(edu.id);
                              await _loadAdminData();
                              _showSnack('Education removed');
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openEducationDialog({EducationItem? existing}) async {
    final instCtrl = TextEditingController(text: existing?.institution ?? '');
    final degCtrl = TextEditingController(text: existing?.degree ?? '');
    final fieldCtrl = TextEditingController(text: existing?.fieldOfStudy ?? '');
    final locCtrl = TextEditingController(text: existing?.location ?? '');
    final startCtrl = TextEditingController(text: existing?.startYear ?? '');
    final endCtrl = TextEditingController(text: existing?.endYear ?? '');
    final gradeCtrl = TextEditingController(text: existing?.grade ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
        title: Text(
          existing == null ? 'Add Education' : 'Edit Education',
          style: AppTheme.display(fontSize: 22, letterSpacing: -0.4),
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: instCtrl,
                  decoration: const InputDecoration(labelText: 'Institution'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: degCtrl,
                  decoration: const InputDecoration(labelText: 'Degree'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: fieldCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Field of Study'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locCtrl,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: startCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Start Year'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: endCtrl,
                        decoration:
                            const InputDecoration(labelText: 'End Year'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: gradeCtrl,
                  decoration: const InputDecoration(labelText: 'Grade / CGPA'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          _GradientActionButton(
            label: 'Save',
            compact: true,
            onPressed: () async {
              final item = EducationItem(
                id: existing?.id ?? '',
                institution: instCtrl.text.trim(),
                degree: degCtrl.text.trim(),
                fieldOfStudy: fieldCtrl.text.trim(),
                location: locCtrl.text.trim(),
                startYear: startCtrl.text.trim(),
                endYear: endCtrl.text.trim(),
                grade: gradeCtrl.text.trim(),
                description: descCtrl.text.trim(),
                highlights: existing?.highlights ?? const [],
                displayOrder: existing?.displayOrder ?? 1,
              );
              await _service.upsertEducation(item, isNew: existing == null);
              if (ctx.mounted) Navigator.pop(ctx);
              await _loadAdminData();
              _showSnack('Education saved');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesTab() {
    if (_messagesNotice != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: GlassSurface(
              glowColor: AppColors.warning,
              fillOpacity: 0.56,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_clock_outlined,
                    color: AppColors.warning,
                    size: 40,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Inbox Unavailable',
                    style: AppTheme.display(fontSize: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _messagesNotice!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_messages.isEmpty) {
      return Center(
        child: GlassSurface(
          fillOpacity: 0.48,
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.mark_email_read_outlined,
                color: AppColors.accent,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                'Inbox is clear',
                style: AppTheme.display(fontSize: 20),
              ),
              const SizedBox(height: 4),
              Text(
                'New portfolio inquiries will appear here.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final msg = _messages[index];
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: GlassSurface(
                fillOpacity: 0.50,
                borderRadius: 20,
                glowColor: msg.isRead ? AppColors.primary : AppColors.accent,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          msg.isRead
                              ? Icons.mark_email_read_outlined
                              : Icons.mark_email_unread_rounded,
                          color: msg.isRead
                              ? AppColors.textMuted
                              : AppColors.accent,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${msg.senderName} • ${msg.senderEmail}',
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            await _service.markMessageRead(msg.id, !msg.isRead);
                            await _loadAdminData();
                          },
                          child: Text(
                            msg.isRead ? 'Mark Unread' : 'Mark Read',
                            style: const TextStyle(color: AppColors.accent),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.danger,
                            size: 20,
                          ),
                          onPressed: () async {
                            await _service.deleteMessage(msg.id);
                            await _loadAdminData();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      msg.subject,
                      style: AppTheme.mono(
                        fontSize: 12.5,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      msg.message,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileEditorTab extends StatefulWidget {
  final ProfileSettings profile;
  final Future<void> Function(ProfileSettings updated) onSave;

  const _ProfileEditorTab({
    required this.profile,
    required this.onSave,
  });

  @override
  State<_ProfileEditorTab> createState() => _ProfileEditorTabState();
}

class _ProfileEditorTabState extends State<_ProfileEditorTab> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _headlineCtrl;
  late final TextEditingController _subCtrl;
  late final TextEditingController _aboutCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _webCtrl;
  late final TextEditingController _linkedCtrl;
  late final TextEditingController _resumeCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.fullName);
    _headlineCtrl = TextEditingController(text: widget.profile.headline);
    _subCtrl = TextEditingController(text: widget.profile.subheadline);
    _aboutCtrl = TextEditingController(text: widget.profile.aboutText);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _webCtrl = TextEditingController(text: widget.profile.websiteUrl);
    _linkedCtrl = TextEditingController(text: widget.profile.linkedinUrl);
    _resumeCtrl = TextEditingController(text: widget.profile.resumeUrl);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _headlineCtrl.dispose();
    _subCtrl.dispose();
    _aboutCtrl.dispose();
    _emailCtrl.dispose();
    _webCtrl.dispose();
    _linkedCtrl.dispose();
    _resumeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: GlassSurface(
              fillOpacity: 0.54,
              borderRadius: 26,
              glowColor: AppColors.primary,
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile Settings',
                    style: AppTheme.display(fontSize: 26, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Update identity, contact channels, and public profile copy.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _headlineCtrl,
                    decoration: const InputDecoration(labelText: 'Headline'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _subCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Subheadline'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _aboutCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'About Text'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailCtrl,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _webCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Website URL'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _linkedCtrl,
                    decoration:
                        const InputDecoration(labelText: 'LinkedIn URL'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _resumeCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Resume PDF URL'),
                  ),
                  const SizedBox(height: 24),
                  _GradientActionButton(
                    label: _saving ? 'Saving...' : 'Save Profile',
                    icon: Icons.save_outlined,
                    loading: _saving,
                    onPressed: _saving
                        ? null
                        : () async {
                            setState(() => _saving = true);
                            try {
                              await widget.onSave(
                                ProfileSettings(
                                  id: widget.profile.id,
                                  fullName: _nameCtrl.text.trim(),
                                  handle: widget.profile.handle,
                                  headline: _headlineCtrl.text.trim(),
                                  subheadline: _subCtrl.text.trim(),
                                  aboutText: _aboutCtrl.text.trim(),
                                  location: widget.profile.location,
                                  email: _emailCtrl.text.trim(),
                                  websiteUrl: _webCtrl.text.trim(),
                                  githubUrl: widget.profile.githubUrl,
                                  linkedinUrl: _linkedCtrl.text.trim(),
                                  resumeUrl: _resumeCtrl.text.trim(),
                                  avatarUrl: widget.profile.avatarUrl,
                                  availableForWork:
                                      widget.profile.availableForWork,
                                ),
                              );
                            } finally {
                              if (mounted) setState(() => _saving = false);
                            }
                          },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GradientActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool loading;
  final bool compact;
  final VoidCallback? onPressed;

  const _GradientActionButton({
    required this.label,
    this.icon,
    this.loading = false,
    this.compact = false,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppGradients.button,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.34),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 20 : 26,
              vertical: compact ? 11 : 15,
            ),
            child: Row(
              mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading) ...[
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 9),
                ] else if (icon != null) ...[
                  Icon(icon, size: 17, color: AppColors.textPrimary),
                  const SizedBox(width: 8),
                ],
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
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
