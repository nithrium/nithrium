import 'package:flutter/material.dart';
import '../config/supabase_config.dart';
import '../models/portfolio_models.dart';
import '../services/portfolio_service.dart';
import '../theme/app_theme.dart';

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

  Future<void> _loadAdminData() async {
    setState(() => _loading = true);
    try {
      final data = await _service.loadPortfolio();
      if (mounted) {
        setState(() => _data = data);
      }
      final msgs = await _service.fetchMessages();
      if (mounted) {
        setState(() => _messages = msgs);
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Error loading admin data: $e', isError: true);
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
      setState(() => _authError = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.primaryDim,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.darkTheme,
      child: Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            const Icon(Icons.admin_panel_settings, color: AppColors.primary),
            const SizedBox(width: 10),
            Text(
              'nithrium • Admin Portal',
              style: AppTheme.mono(fontSize: 16, color: AppColors.textPrimary),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).pushReplacementNamed('/'),
            icon: const Icon(Icons.public, size: 18),
            label: const Text('View Site'),
          ),
          if (_service.isAuthenticated)
            IconButton(
              tooltip: 'Sign Out',
              onPressed: () async {
                await _service.signOut();
                setState(() => _data = null);
              },
              icon: const Icon(Icons.logout, color: AppColors.danger),
            ),
          const SizedBox(width: 12),
        ],
        bottom: _service.isAuthenticated
            ? TabBar(
                controller: _tabController,
                indicatorColor: AppColors.primary,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textSecondary,
                tabs: [
                  const Tab(icon: Icon(Icons.folder_special), text: 'Projects'),
                  const Tab(icon: Icon(Icons.school), text: 'Education'),
                  Tab(
                    icon: const Icon(Icons.mail),
                    text: 'Messages (${_messages.where((m) => !m.isRead).length})',
                  ),
                  const Tab(icon: Icon(Icons.person), text: 'Profile'),
                ],
              )
            : null,
      ),
      body: !SupabaseConfig.isConfigured
          ? _buildMissingConfigView()
          : !_service.isAuthenticated
              ? _buildLoginView()
              : _loading && _data == null
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildProjectsTab(),
                        _buildEducationTab(),
                        _buildMessagesTab(),
                        _buildProfileTab(),
                      ],
                    ),
      ),
    );
  }

  Widget _buildMissingConfigView() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Supabase Not Connected Yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                const Text(
                  '1. Run website/supabase_schema.sql in your Supabase SQL Editor.\n'
                  '2. Create an Admin user in Supabase Authentication → Users.\n'
                  '3. Build/run with:\n'
                  '   --dart-define=SUPABASE_URL=...\n'
                  '   --dart-define=SUPABASE_ANON_KEY=...',
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed('/'),
                  child: const Text('Back to Portfolio'),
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
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Admin Sign In',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Authenticate with your Supabase Admin account.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'Admin Email'),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordCtrl,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  onSubmitted: (_) => _handleLogin(),
                ),
                if (_authError != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _authError!,
                    style: const TextStyle(color: AppColors.danger, fontSize: 13),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _loading ? null : _handleLogin,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text(
                          'Sign In',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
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
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Manage Projects (${projects.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            FilledButton.icon(
              onPressed: () => _openProjectDialog(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Project'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...projects.map(
          (p) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Row(
                children: [
                  Text(p.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(width: 8),
                  if (p.isFlagship)
                    const Chip(
                      label: Text('FLAGSHIP', style: TextStyle(fontSize: 11)),
                      backgroundColor: Color(0x2200FF88),
                    ),
                ],
              ),
              subtitle: Text('${p.category} • ${p.tagline}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: AppColors.secondary),
                    onPressed: () => _openProjectDialog(existing: p),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: AppColors.danger),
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
          backgroundColor: AppColors.card,
          title: Text(existing == null ? 'Add Project' : 'Edit Project'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
                  const SizedBox(height: 10),
                  TextField(controller: slugCtrl, decoration: const InputDecoration(labelText: 'Slug (unique)')),
                  const SizedBox(height: 10),
                  TextField(controller: taglineCtrl, decoration: const InputDecoration(labelText: 'Tagline')),
                  const SizedBox(height: 10),
                  TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Category (AI, Flutter, Cybersecurity, Python, Web)')),
                  const SizedBox(height: 10),
                  TextField(controller: techCtrl, decoration: const InputDecoration(labelText: 'Tech Stack (comma separated)')),
                  const SizedBox(height: 10),
                  TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
                  const SizedBox(height: 10),
                  TextField(controller: gitCtrl, decoration: const InputDecoration(labelText: 'GitHub URL')),
                  const SizedBox(height: 10),
                  TextField(controller: liveCtrl, decoration: const InputDecoration(labelText: 'Live URL')),
                  const SizedBox(height: 10),
                  TextField(controller: imgCtrl, decoration: const InputDecoration(labelText: 'Screenshot Image URL')),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: isFlagship,
                    onChanged: (v) => setDialogState(() => isFlagship = v),
                    title: const Text('Flagship Project'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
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
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationTab() {
    final items = _data?.education ?? [];
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Manage Education (${items.length})',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            FilledButton.icon(
              onPressed: () => _openEducationDialog(),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.black,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Education'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...items.map(
          (edu) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text(edu.institution, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${edu.degree} • ${edu.fieldOfStudy} (${edu.startYear} - ${edu.endYear})'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: AppColors.secondary),
                    onPressed: () => _openEducationDialog(existing: edu),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: AppColors.danger),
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
        backgroundColor: AppColors.card,
        title: Text(existing == null ? 'Add Education' : 'Edit Education'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: instCtrl, decoration: const InputDecoration(labelText: 'Institution')),
                const SizedBox(height: 10),
                TextField(controller: degCtrl, decoration: const InputDecoration(labelText: 'Degree')),
                const SizedBox(height: 10),
                TextField(controller: fieldCtrl, decoration: const InputDecoration(labelText: 'Field of Study')),
                const SizedBox(height: 10),
                TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Location')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: TextField(controller: startCtrl, decoration: const InputDecoration(labelText: 'Start Year'))),
                    const SizedBox(width: 10),
                    Expanded(child: TextField(controller: endCtrl, decoration: const InputDecoration(labelText: 'End Year'))),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(controller: gradeCtrl, decoration: const InputDecoration(labelText: 'Grade / CGPA')),
                const SizedBox(height: 10),
                TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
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
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesTab() {
    if (_messages.isEmpty) {
      return const Center(child: Text('No contact messages yet.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final msg = _messages[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      msg.isRead ? Icons.mark_email_read : Icons.mark_email_unread,
                      color: msg.isRead ? AppColors.textMuted : AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${msg.senderName} (${msg.senderEmail})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await _service.markMessageRead(msg.id, !msg.isRead);
                        await _loadAdminData();
                      },
                      child: Text(msg.isRead ? 'Mark Unread' : 'Mark Read'),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.danger),
                      onPressed: () async {
                        await _service.deleteMessage(msg.id);
                        await _loadAdminData();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(msg.subject, style: const TextStyle(color: AppColors.secondary)),
                const SizedBox(height: 8),
                Text(msg.message),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileTab() {
    final profile = _data?.profile ?? ProfileSettings.fallback();
    final nameCtrl = TextEditingController(text: profile.fullName);
    final headlineCtrl = TextEditingController(text: profile.headline);
    final subCtrl = TextEditingController(text: profile.subheadline);
    final aboutCtrl = TextEditingController(text: profile.aboutText);
    final emailCtrl = TextEditingController(text: profile.email);
    final webCtrl = TextEditingController(text: profile.websiteUrl);
    final resumeCtrl = TextEditingController(text: profile.resumeUrl);
    final linkedCtrl = TextEditingController(text: profile.linkedinUrl);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile Settings', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
              const SizedBox(height: 12),
              TextField(controller: headlineCtrl, decoration: const InputDecoration(labelText: 'Headline')),
              const SizedBox(height: 12),
              TextField(controller: subCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Subheadline')),
              const SizedBox(height: 12),
              TextField(controller: aboutCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'About Text')),
              const SizedBox(height: 12),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 12),
              TextField(controller: webCtrl, decoration: const InputDecoration(labelText: 'Website URL')),
              const SizedBox(height: 12),
              TextField(controller: linkedCtrl, decoration: const InputDecoration(labelText: 'LinkedIn URL')),
              const SizedBox(height: 12),
              TextField(controller: resumeCtrl, decoration: const InputDecoration(labelText: 'Resume PDF URL')),
              const SizedBox(height: 20),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                onPressed: () async {
                  await _service.updateProfile(
                    ProfileSettings(
                      id: profile.id,
                      fullName: nameCtrl.text.trim(),
                      handle: profile.handle,
                      headline: headlineCtrl.text.trim(),
                      subheadline: subCtrl.text.trim(),
                      aboutText: aboutCtrl.text.trim(),
                      location: profile.location,
                      email: emailCtrl.text.trim(),
                      websiteUrl: webCtrl.text.trim(),
                      githubUrl: profile.githubUrl,
                      linkedinUrl: linkedCtrl.text.trim(),
                      resumeUrl: resumeCtrl.text.trim(),
                      avatarUrl: profile.avatarUrl,
                      availableForWork: profile.availableForWork,
                    ),
                  );
                  await _loadAdminData();
                  _showSnack('Profile updated');
                },
                child: const Text('Save Profile', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
