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
        _showSnack(
          'Could not load portfolio data: ${_friendlyError(e)}',
          isError: true,
        );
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

  Future<void> _handleSignOut() async {
    try {
      await _service.signOut();
      if (mounted) {
        setState(() {
          _data = null;
          _messages = [];
          _messagesNotice = null;
        });
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Sign out failed: ${_friendlyError(e)}', isError: true);
      }
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            color: Color(0xFFFFFFFF),
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: const Color(0xFFFFFFFF).withValues(alpha: 0.16),
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete({
    required String title,
    required String message,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceOf(ctx),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.borderOf(ctx)),
        ),
        title: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: AppTheme.heading(
                  fontSize: 19,
                  color: AppColors.textPrimaryOf(ctx),
                  letterSpacing: -0.4,
                ),
              ),
            ),
          ],
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            message,
            style: TextStyle(
              color: AppColors.textSecondaryOf(ctx),
              fontSize: 14,
              height: 1.55,
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        actions: [
          TacticalButton(
            label: 'Cancel',
            secondary: true,
            compact: true,
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          _DangerActionButton(
            label: 'Delete',
            icon: Icons.delete_outline_rounded,
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _deleteProject(ProjectItem project) async {
    final confirmed = await _confirmDelete(
      title: 'Delete Project',
      message:
          'Permanently remove "${project.title}" from the portfolio showcase? This action cannot be undone.',
    );
    if (!confirmed) return;

    try {
      await _service.deleteProject(project.id);
      await _loadAdminData();
      _showSnack('Project deleted');
    } catch (e) {
      _showSnack(
        'Could not delete project: ${_friendlyError(e)}',
        isError: true,
      );
    }
  }

  Future<void> _deleteEducation(EducationItem edu) async {
    final confirmed = await _confirmDelete(
      title: 'Delete Education Entry',
      message:
          'Permanently remove "${edu.institution}" (${edu.startYear} - ${edu.endYear})? This action cannot be undone.',
    );
    if (!confirmed) return;

    try {
      await _service.deleteEducation(edu.id);
      await _loadAdminData();
      _showSnack('Education removed');
    } catch (e) {
      _showSnack(
        'Could not delete education: ${_friendlyError(e)}',
        isError: true,
      );
    }
  }

  Future<void> _markMessageRead(ContactMessage msg) async {
    try {
      await _service.markMessageRead(msg.id, !msg.isRead);
      await _loadAdminData();
    } catch (e) {
      _showSnack(
        'Could not update message: ${_friendlyError(e)}',
        isError: true,
      );
    }
  }

  Future<void> _deleteMessage(ContactMessage msg) async {
    final confirmed = await _confirmDelete(
      title: 'Delete Message',
      message:
          'Permanently remove the message from "${msg.senderName}"? This action cannot be undone.',
    );
    if (!confirmed) return;

    try {
      await _service.deleteMessage(msg.id);
      await _loadAdminData();
      _showSnack('Message deleted');
    } catch (e) {
      _showSnack(
        'Could not delete message: ${_friendlyError(e)}',
        isError: true,
      );
    }
  }

  String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _messages.where((m) => !m.isRead).length;

    return Scaffold(
      backgroundColor: AppColors.bgOf(context),
      body: DraftingCanvas(
        showGrid: true,
        showDots: true,
        showCrosshairs: true,
        parallaxFactor: 0,
        child: SafeArea(
          child: Column(
            children: [
              _buildHeaderBar(unreadCount),
              Expanded(
                child: !SupabaseConfig.isConfigured
                    ? _buildMissingConfigView()
                    : !_service.isAuthenticated
                        ? _buildLoginView()
                        : _loading && _data == null
                            ? const Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                  strokeWidth: 2,
                                ),
                              )
                            : TabBarView(
                                controller: _tabController,
                                children: [
                                  _buildProjectsTab(),
                                  _buildEducationTab(),
                                  _buildMessagesTab(unreadCount),
                                  _ProfileEditorTab(
                                    profile: _data?.profile ??
                                        ProfileSettings.fallback(),
                                    onSave: (updated) async {
                                      try {
                                        await _service.updateProfile(updated);
                                        await _loadAdminData();
                                        _showSnack('Profile updated');
                                      } catch (e) {
                                        _showSnack(
                                          'Could not update profile: ${_friendlyError(e)}',
                                          isError: true,
                                        );
                                        rethrow;
                                      }
                                    },
                                  ),
                                ],
                              ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBar(int unreadCount) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 720;
    final isCompactMobile = width < 520;
    final borderColor = AppColors.borderOf(context);
    final surfaceColor = AppColors.surfaceOf(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(
          bottom: BorderSide(color: borderColor, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 32 : 16,
              vertical: 12,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 28,
                      height: 28,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'nithrium • Admin Portal',
                    style: AppTheme.heading(
                      fontSize: isWide ? 18 : 15.5,
                      color: AppColors.textPrimaryOf(context),
                      letterSpacing: -0.4,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                TacticalButton(
                  label: isCompactMobile ? 'Site' : 'View Site',
                  icon: Icons.public_rounded,
                  secondary: true,
                  compact: true,
                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed('/'),
                ),
                if (_service.isAuthenticated) ...[
                  const SizedBox(width: 8),
                  _HeaderIconButton(
                    tooltip: 'Refresh Data',
                    icon: Icons.refresh_rounded,
                    color: AppColors.textPrimaryOf(context),
                    onPressed: _loading ? null : _loadAdminData,
                  ),
                  const SizedBox(width: 6),
                  _HeaderIconButton(
                    tooltip: 'Sign Out',
                    icon: Icons.logout_rounded,
                    color: AppColors.danger,
                    onPressed: _handleSignOut,
                  ),
                ],
              ],
            ),
          ),
          if (_service.isAuthenticated)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: borderColor.withValues(alpha: 0.7),
                    width: 1,
                  ),
                ),
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: !isWide,
                tabAlignment: isWide ? TabAlignment.fill : TabAlignment.start,
                indicatorColor: AppColors.primary,
                indicatorWeight: 2,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                labelColor: AppColors.textPrimaryOf(context),
                unselectedLabelColor: AppColors.textMutedOf(context),
                labelStyle: AppTheme.mono(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                ),
                unselectedLabelStyle: AppTheme.mono(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.4,
                ),
                tabs: [
                  const Tab(
                    icon: Icon(Icons.layers_outlined, size: 17),
                    iconMargin: EdgeInsets.only(bottom: 4),
                    text: 'Projects',
                  ),
                  const Tab(
                    icon: Icon(Icons.school_outlined, size: 17),
                    iconMargin: EdgeInsets.only(bottom: 4),
                    text: 'Education',
                  ),
                  Tab(
                    icon: Icon(
                      unreadCount > 0
                          ? Icons.mark_email_unread_outlined
                          : Icons.mail_outline_rounded,
                      size: 17,
                      color: unreadCount > 0 ? AppColors.primary : null,
                    ),
                    iconMargin: const EdgeInsets.only(bottom: 4),
                    text: 'Inbox ($unreadCount)',
                  ),
                  const Tab(
                    icon: Icon(Icons.person_outline_rounded, size: 17),
                    iconMargin: EdgeInsets.only(bottom: 4),
                    text: 'Profile',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMissingConfigView() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SheetCard(
            accentColor: AppColors.warning,
            showTopAccentBar: true,
            elevated: true,
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SpecTag(
                  label: 'ENVIRONMENT NOTICE',
                  color: AppColors.warning,
                  showDot: true,
                  uppercase: true,
                ),
                const SizedBox(height: 18),
                Text(
                  'Backend Service Unavailable',
                  style: AppTheme.heading(
                    fontSize: 24,
                    color: AppColors.textPrimaryOf(context),
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Admin authentication and live content management are not configured for this build.',
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
                TacticalButton(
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
          constraints: const BoxConstraints(maxWidth: 440),
          child: SheetCard(
            accentColor: AppColors.primary,
            showTopAccentBar: true,
            elevated: true,
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderOf(context)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Admin Sign In',
                            style: AppTheme.heading(
                              fontSize: 23,
                              color: AppColors.textPrimaryOf(context),
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'nithrium studio console',
                            style: AppTheme.mono(
                              fontSize: 11.5,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Divider(color: AppColors.borderOf(context)),
                const SizedBox(height: 16),
                Text(
                  'Authenticate with your administrator credentials to manage projects, education, profile, and inbox messages.',
                  style: TextStyle(
                    color: AppColors.textSecondaryOf(context),
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: _emailCtrl,
                  style: TextStyle(color: AppColors.textPrimaryOf(context)),
                  decoration: InputDecoration(
                    labelText: 'Admin Email',
                    prefixIcon: Icon(
                      Icons.mail_outline_rounded,
                      color: AppColors.textMutedOf(context),
                      size: 18,
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordCtrl,
                  style: TextStyle(color: AppColors.textPrimaryOf(context)),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.textMutedOf(context),
                      size: 18,
                    ),
                  ),
                  obscureText: true,
                  onSubmitted: (_) {
                    if (!_loading) _handleLogin();
                  },
                ),
                if (_authError != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.38),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.danger,
                          size: 17,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _authError!,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 12.5,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                TacticalButton(
                  label: _loading ? 'Signing In...' : 'Sign In',
                  icon: _loading ? null : Icons.login_rounded,
                  iconWidget: _loading
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFFFFFFF),
                          ),
                        )
                      : null,
                  fullWidth: true,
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
    final isWide = MediaQuery.of(context).size.width >= 720;

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 28,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlueprintHeader(
                  indexLabel: '01',
                  eyebrow: 'Repository Index',
                  title: 'Manage Projects',
                  subtitle:
                      '${projects.length} entries synced with portfolio showcase',
                  trailing: TacticalButton(
                    label: 'Add Project',
                    icon: Icons.add_rounded,
                    compact: true,
                    onPressed: () => _openProjectDialog(),
                  ),
                ),
                const SizedBox(height: 24),
                const SectionRule(showEdgeTicks: false),
                const SizedBox(height: 24),
                if (projects.isEmpty)
                  SheetCard(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.layers_outlined,
                          color: AppColors.textMutedOf(context),
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No projects yet',
                          style: AppTheme.heading(
                            fontSize: 18,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Use "Add Project" to create your first portfolio entry.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ...projects.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SheetCard(
                      accentColor:
                          p.isFlagship ? AppColors.primary : AppColors.secondary,
                      showTopAccentBar: p.isFlagship,
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 22 : 16,
                        vertical: 18,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                      style: AppTheme.heading(
                                        fontSize: 17,
                                        color: AppColors.textPrimaryOf(context),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SpecTag(
                                      label: p.category,
                                      color: AppColors.secondary,
                                    ),
                                    if (p.isFlagship)
                                      const SpecTag(
                                        label: 'FLAGSHIP',
                                        color: AppColors.primary,
                                        showDot: true,
                                        uppercase: true,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  p.tagline,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '/${p.slug}',
                                      style: AppTheme.mono(
                                        fontSize: 11,
                                        color: AppColors.textMutedOf(context),
                                      ),
                                    ),
                                    ...p.techStack.take(4).map(
                                          (tech) => SpecTag(label: tech),
                                        ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _RowIconButton(
                                tooltip: 'Edit Project',
                                icon: Icons.edit_outlined,
                                color: AppColors.textPrimaryOf(context),
                                onPressed: () =>
                                    _openProjectDialog(existing: p),
                              ),
                              const SizedBox(width: 6),
                              _RowIconButton(
                                tooltip: 'Delete Project',
                                icon: Icons.delete_outline_rounded,
                                color: AppColors.danger,
                                onPressed: () => _deleteProject(p),
                              ),
                            ],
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
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _ProjectEditorDialog(
        existing: existing,
        onSave: (item) => _service.upsertProject(
          item,
          isNew: existing == null,
        ),
        formatError: _friendlyError,
      ),
    );
    if (saved == true) {
      await _loadAdminData();
      _showSnack('Project saved');
    }
  }

  Widget _buildEducationTab() {
    final items = _data?.education ?? [];
    final isWide = MediaQuery.of(context).size.width >= 720;

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 28,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlueprintHeader(
                  indexLabel: '02',
                  eyebrow: 'Academic Timeline',
                  title: 'Manage Education',
                  subtitle: '${items.length} academic milestones',
                  trailing: TacticalButton(
                    label: 'Add Education',
                    icon: Icons.add_rounded,
                    compact: true,
                    onPressed: () => _openEducationDialog(),
                  ),
                ),
                const SizedBox(height: 24),
                const SectionRule(showEdgeTicks: false),
                const SizedBox(height: 24),
                if (items.isEmpty)
                  SheetCard(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.school_outlined,
                          color: AppColors.textMutedOf(context),
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No education entries yet',
                          style: AppTheme.heading(
                            fontSize: 18,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Use "Add Education" to log your academic background.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ...items.map(
                  (edu) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SheetCard(
                      accentColor: AppColors.secondary,
                      padding: EdgeInsets.symmetric(
                        horizontal: isWide ? 22 : 16,
                        vertical: 18,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                      edu.institution,
                                      style: AppTheme.heading(
                                        fontSize: 17,
                                        color: AppColors.textPrimaryOf(context),
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    SpecTag(
                                      label:
                                          '${edu.startYear} — ${edu.endYear}',
                                      color: AppColors.secondary,
                                    ),
                                    if (edu.grade.trim().isNotEmpty)
                                      SpecTag(
                                        label: edu.grade,
                                        color: AppColors.success,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  '${edu.degree} • ${edu.fieldOfStudy}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                if (edu.location.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    edu.location,
                                    style: AppTheme.mono(
                                      fontSize: 11,
                                      color: AppColors.textMutedOf(context),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _RowIconButton(
                                tooltip: 'Edit Education',
                                icon: Icons.edit_outlined,
                                color: AppColors.textPrimaryOf(context),
                                onPressed: () =>
                                    _openEducationDialog(existing: edu),
                              ),
                              const SizedBox(width: 6),
                              _RowIconButton(
                                tooltip: 'Delete Education',
                                icon: Icons.delete_outline_rounded,
                                color: AppColors.danger,
                                onPressed: () => _deleteEducation(edu),
                              ),
                            ],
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
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _EducationEditorDialog(
        existing: existing,
        onSave: (item) => _service.upsertEducation(
          item,
          isNew: existing == null,
        ),
        formatError: _friendlyError,
      ),
    );
    if (saved == true) {
      await _loadAdminData();
      _showSnack('Education saved');
    }
  }

  Widget _buildMessagesTab(int unreadCount) {
    final isWide = MediaQuery.of(context).size.width >= 720;

    if (_messagesNotice != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SheetCard(
              accentColor: AppColors.warning,
              showTopAccentBar: true,
              elevated: true,
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SpecTag(
                    label: 'PERMISSION NOTICE',
                    color: AppColors.warning,
                    showDot: true,
                    uppercase: true,
                  ),
                  const SizedBox(height: 16),
                  const Icon(
                    Icons.lock_clock_outlined,
                    color: AppColors.warning,
                    size: 36,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Inbox Unavailable',
                    style: AppTheme.heading(
                      fontSize: 22,
                      color: AppColors.textPrimaryOf(context),
                    ),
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

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 28,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlueprintHeader(
                  indexLabel: '03',
                  eyebrow: 'Contact Inbox',
                  title: 'Messages',
                  subtitle:
                      '${_messages.length} total inquiries • $unreadCount unread',
                  trailing: unreadCount > 0
                      ? SpecTag(
                          label: '$unreadCount UNREAD',
                          color: AppColors.primary,
                          showDot: true,
                          uppercase: true,
                        )
                      : const SpecTag(
                          label: 'ALL READ',
                          color: AppColors.success,
                          showDot: true,
                          uppercase: true,
                        ),
                ),
                const SizedBox(height: 24),
                const SectionRule(showEdgeTicks: false),
                const SizedBox(height: 24),
                if (_messages.isEmpty)
                  SheetCard(
                    padding: const EdgeInsets.all(36),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.mark_email_read_outlined,
                          color: AppColors.success,
                          size: 34,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Inbox is clear',
                          style: AppTheme.heading(
                            fontSize: 20,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'New portfolio inquiries will appear here.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ..._messages.map(
                  (msg) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SheetCard(
                      accentColor:
                          msg.isRead ? AppColors.secondary : AppColors.primary,
                      showTopAccentBar: !msg.isRead,
                      padding: EdgeInsets.all(isWide ? 22 : 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    msg.isRead
                                        ? Icons.mark_email_read_outlined
                                        : Icons.mark_email_unread_rounded,
                                    color: msg.isRead
                                        ? AppColors.textMutedOf(context)
                                        : AppColors.primary,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Flexible(
                                    child: Text(
                                      '${msg.senderName} • ${msg.senderEmail}',
                                      style: TextStyle(
                                        color: AppColors.textPrimaryOf(context),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  if (!msg.isRead)
                                    const SpecTag(
                                      label: 'UNREAD',
                                      color: AppColors.primary,
                                      showDot: true,
                                      uppercase: true,
                                    ),
                                  TacticalButton(
                                    label: msg.isRead
                                        ? 'Mark Unread'
                                        : 'Mark Read',
                                    secondary: true,
                                    compact: true,
                                    onPressed: () => _markMessageRead(msg),
                                  ),
                                  _RowIconButton(
                                    tooltip: 'Delete Message',
                                    icon: Icons.delete_outline_rounded,
                                    color: AppColors.danger,
                                    onPressed: () => _deleteMessage(msg),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SpecTag(
                                label: msg.subject.trim().isEmpty
                                    ? 'Portfolio Inquiry'
                                    : msg.subject,
                                color: AppColors.secondary,
                              ),
                              Text(
                                _formatTimestamp(msg.createdAt),
                                style: AppTheme.mono(
                                  fontSize: 11,
                                  color: AppColors.textMutedOf(context),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Divider(color: AppColors.borderOf(context)),
                          const SizedBox(height: 12),
                          Text(
                            msg.message,
                            style: TextStyle(
                              color: AppColors.textSecondaryOf(context),
                              height: 1.6,
                            ),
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
}

class _HeaderIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _HeaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.surfaceOf(context),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled ? color : color.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

class _RowIconButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _RowIconButton({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.recessedOf(context),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: AppColors.borderOf(context)),
          ),
          child: Icon(icon, size: 17, color: color),
        ),
      ),
    );
  }
}

class _DangerActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _DangerActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.danger,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(7),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: const Color(0xFFFFFFFF)),
              const SizedBox(width: 7),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectEditorDialog extends StatefulWidget {
  final ProjectItem? existing;
  final Future<void> Function(ProjectItem item) onSave;
  final String Function(Object error) formatError;

  const _ProjectEditorDialog({
    required this.existing,
    required this.onSave,
    required this.formatError,
  });

  @override
  State<_ProjectEditorDialog> createState() => _ProjectEditorDialogState();
}

class _ProjectEditorDialogState extends State<_ProjectEditorDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _slugCtrl;
  late final TextEditingController _taglineCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _catCtrl;
  late final TextEditingController _techCtrl;
  late final TextEditingController _gitCtrl;
  late final TextEditingController _liveCtrl;
  late final TextEditingController _imgCtrl;
  late bool _isFlagship;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _slugCtrl = TextEditingController(text: e?.slug ?? '');
    _taglineCtrl = TextEditingController(text: e?.tagline ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _catCtrl = TextEditingController(text: e?.category ?? 'AI');
    _techCtrl = TextEditingController(text: e?.techStack.join(', ') ?? '');
    _gitCtrl = TextEditingController(text: e?.githubUrl ?? '');
    _liveCtrl = TextEditingController(text: e?.liveUrl ?? '');
    _imgCtrl = TextEditingController(text: e?.imageUrl ?? '');
    _isFlagship = e?.isFlagship ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _slugCtrl.dispose();
    _taglineCtrl.dispose();
    _descCtrl.dispose();
    _catCtrl.dispose();
    _techCtrl.dispose();
    _gitCtrl.dispose();
    _liveCtrl.dispose();
    _imgCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Please enter a project title.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final existing = widget.existing;
    final item = ProjectItem(
      id: existing?.id ?? '',
      title: title,
      slug: _slugCtrl.text.trim().isEmpty
          ? title.toLowerCase().replaceAll(' ', '-')
          : _slugCtrl.text.trim(),
      tagline: _taglineCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _catCtrl.text.trim(),
      techStack: _techCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      githubUrl: _gitCtrl.text.trim(),
      liveUrl: _liveCtrl.text.trim(),
      imageUrl: _imgCtrl.text.trim(),
      highlights: existing?.highlights ?? const [],
      isFlagship: _isFlagship,
      isFeatured: existing?.isFeatured ?? true,
      displayOrder: existing?.displayOrder ?? 10,
    );

    try {
      await widget.onSave(item);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = widget.formatError(e);
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.68;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderOf(context)),
      ),
      title: Row(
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
            widget.existing == null ? 'Add Project' : 'Edit Project',
            style: AppTheme.heading(
              fontSize: 21,
              color: AppColors.textPrimaryOf(context),
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 520, maxHeight: maxHeight),
        child: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _slugCtrl,
                  decoration: const InputDecoration(labelText: 'Slug (unique)'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _taglineCtrl,
                  decoration: const InputDecoration(labelText: 'Tagline'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _catCtrl,
                  decoration: const InputDecoration(
                    labelText:
                        'Category (AI, Flutter, Cybersecurity, Python, Web)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _techCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tech Stack (comma separated)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _gitCtrl,
                  decoration: const InputDecoration(labelText: 'GitHub URL'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _liveCtrl,
                  decoration: const InputDecoration(labelText: 'Live URL'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _imgCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Screenshot Image URL',
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.recessedOf(context),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: SwitchListTile(
                    value: _isFlagship,
                    activeThumbColor: AppColors.primary,
                    onChanged:
                        _saving ? null : (v) => setState(() => _isFlagship = v),
                    title: Text(
                      'Flagship Project',
                      style: TextStyle(
                        color: AppColors.textPrimaryOf(context),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
      actions: [
        TacticalButton(
          label: 'Cancel',
          secondary: true,
          compact: true,
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
        ),
        TacticalButton(
          label: _saving ? 'Saving...' : 'Save',
          icon: _saving ? null : Icons.check_rounded,
          iconWidget: _saving
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFFFFFFF),
                  ),
                )
              : null,
          compact: true,
          onPressed: _saving ? null : _submit,
        ),
      ],
    );
  }
}

class _EducationEditorDialog extends StatefulWidget {
  final EducationItem? existing;
  final Future<void> Function(EducationItem item) onSave;
  final String Function(Object error) formatError;

  const _EducationEditorDialog({
    required this.existing,
    required this.onSave,
    required this.formatError,
  });

  @override
  State<_EducationEditorDialog> createState() => _EducationEditorDialogState();
}

class _EducationEditorDialogState extends State<_EducationEditorDialog> {
  late final TextEditingController _instCtrl;
  late final TextEditingController _degCtrl;
  late final TextEditingController _fieldCtrl;
  late final TextEditingController _locCtrl;
  late final TextEditingController _startCtrl;
  late final TextEditingController _endCtrl;
  late final TextEditingController _gradeCtrl;
  late final TextEditingController _descCtrl;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _instCtrl = TextEditingController(text: e?.institution ?? '');
    _degCtrl = TextEditingController(text: e?.degree ?? '');
    _fieldCtrl = TextEditingController(text: e?.fieldOfStudy ?? '');
    _locCtrl = TextEditingController(text: e?.location ?? '');
    _startCtrl = TextEditingController(text: e?.startYear ?? '');
    _endCtrl = TextEditingController(text: e?.endYear ?? '');
    _gradeCtrl = TextEditingController(text: e?.grade ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
  }

  @override
  void dispose() {
    _instCtrl.dispose();
    _degCtrl.dispose();
    _fieldCtrl.dispose();
    _locCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    _gradeCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final institution = _instCtrl.text.trim();
    if (institution.isEmpty) {
      setState(() => _error = 'Please enter an institution name.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final existing = widget.existing;
    final item = EducationItem(
      id: existing?.id ?? '',
      institution: institution,
      degree: _degCtrl.text.trim(),
      fieldOfStudy: _fieldCtrl.text.trim(),
      location: _locCtrl.text.trim(),
      startYear: _startCtrl.text.trim(),
      endYear: _endCtrl.text.trim(),
      grade: _gradeCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      highlights: existing?.highlights ?? const [],
      displayOrder: existing?.displayOrder ?? 1,
    );

    try {
      await widget.onSave(item);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = widget.formatError(e);
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.68;
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: AppColors.surfaceOf(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.borderOf(context)),
      ),
      title: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            widget.existing == null ? 'Add Education' : 'Edit Education',
            style: AppTheme.heading(
              fontSize: 21,
              color: AppColors.textPrimaryOf(context),
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 500, maxHeight: maxHeight),
        child: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _instCtrl,
                  decoration: const InputDecoration(labelText: 'Institution'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _degCtrl,
                  decoration: const InputDecoration(labelText: 'Degree'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _fieldCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Field of Study'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _locCtrl,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _startCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Start Year'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _endCtrl,
                        decoration:
                            const InputDecoration(labelText: 'End Year'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _gradeCtrl,
                  decoration: const InputDecoration(labelText: 'Grade / CGPA'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
              ],
            ),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
      actions: [
        TacticalButton(
          label: 'Cancel',
          secondary: true,
          compact: true,
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
        ),
        TacticalButton(
          label: _saving ? 'Saving...' : 'Save',
          icon: _saving ? null : Icons.check_rounded,
          iconWidget: _saving
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFFFFFFFF),
                  ),
                )
              : null,
          compact: true,
          onPressed: _saving ? null : _submit,
        ),
      ],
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
  void didUpdateWidget(covariant _ProfileEditorTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldP = oldWidget.profile;
    final newP = widget.profile;
    if (oldP.fullName != newP.fullName) _nameCtrl.text = newP.fullName;
    if (oldP.headline != newP.headline) _headlineCtrl.text = newP.headline;
    if (oldP.subheadline != newP.subheadline) _subCtrl.text = newP.subheadline;
    if (oldP.aboutText != newP.aboutText) _aboutCtrl.text = newP.aboutText;
    if (oldP.email != newP.email) _emailCtrl.text = newP.email;
    if (oldP.websiteUrl != newP.websiteUrl) _webCtrl.text = newP.websiteUrl;
    if (oldP.linkedinUrl != newP.linkedinUrl) {
      _linkedCtrl.text = newP.linkedinUrl;
    }
    if (oldP.resumeUrl != newP.resumeUrl) _resumeCtrl.text = newP.resumeUrl;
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

  Future<void> _save() async {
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
          availableForWork: widget.profile.availableForWork,
        ),
      );
    } catch (_) {
      // Error surfaced via snackbar in parent AdminPage.
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 720;

    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 28,
      ),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const BlueprintHeader(
                  indexLabel: '04',
                  eyebrow: 'Identity Spec',
                  title: 'Profile Settings',
                  subtitle:
                      'Update identity, contact channels, and public profile copy.',
                ),
                const SizedBox(height: 24),
                const SectionRule(showEdgeTicks: false),
                const SizedBox(height: 24),
                SheetCard(
                  accentColor: AppColors.primary,
                  showTopAccentBar: true,
                  padding: EdgeInsets.all(isWide ? 32 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Full Name'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _headlineCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Headline'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _subCtrl,
                        maxLines: 2,
                        decoration:
                            const InputDecoration(labelText: 'Subheadline'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _aboutCtrl,
                        maxLines: 4,
                        decoration:
                            const InputDecoration(labelText: 'About Text'),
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
                      TacticalButton(
                        label: _saving ? 'Saving...' : 'Save Profile',
                        icon: _saving ? null : Icons.save_outlined,
                        iconWidget: _saving
                            ? const SizedBox(
                                width: 15,
                                height: 15,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFFFFFFF),
                                ),
                              )
                            : null,
                        onPressed: _saving ? null : _save,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
