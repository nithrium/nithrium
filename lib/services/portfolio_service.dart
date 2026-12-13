import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/portfolio_models.dart';

class PortfolioData {
  final ProfileSettings profile;
  final List<ProjectItem> projects;
  final List<EducationItem> education;
  final List<SkillItem> skills;

  const PortfolioData({
    required this.profile,
    required this.projects,
    required this.education,
    required this.skills,
  });
}

class PortfolioService {
  SupabaseClient? get _client =>
      SupabaseConfig.isConfigured ? Supabase.instance.client : null;

  bool get isAuthenticated => _client?.auth.currentUser != null;
  User? get currentUser => _client?.auth.currentUser;

  Future<PortfolioData> loadPortfolio() async {
    final client = _client;
    if (client == null) {
      return PortfolioData(
        profile: ProfileSettings.fallback(),
        projects: ProjectItem.fallbackList(),
        education: EducationItem.fallbackList(),
        skills: SkillItem.fallbackList(),
      );
    }

    try {
      final results = await Future.wait([
        client.from('profile_settings').select().limit(1),
        client
            .from('projects')
            .select()
            .order('is_flagship', ascending: false)
            .order('display_order', ascending: true),
        client
            .from('education')
            .select()
            .order('display_order', ascending: true),
        client
            .from('skills')
            .select()
            .order('display_order', ascending: true),
      ]);

      final profileRows = results[0] as List<dynamic>;
      final projectRows = results[1] as List<dynamic>;
      final eduRows = results[2] as List<dynamic>;
      final skillRows = results[3] as List<dynamic>;

      return PortfolioData(
        profile: profileRows.isNotEmpty
            ? ProfileSettings.fromJson(
                Map<String, dynamic>.from(profileRows.first as Map),
              )
            : ProfileSettings.fallback(),
        projects: projectRows.isNotEmpty
            ? projectRows
                .map((e) => ProjectItem.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList()
            : ProjectItem.fallbackList(),
        education: eduRows.isNotEmpty
            ? eduRows
                .map((e) =>
                    EducationItem.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList()
            : EducationItem.fallbackList(),
        skills: skillRows.isNotEmpty
            ? skillRows
                .map((e) => SkillItem.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList()
            : SkillItem.fallbackList(),
      );
    } catch (_) {
      return PortfolioData(
        profile: ProfileSettings.fallback(),
        projects: ProjectItem.fallbackList(),
        education: EducationItem.fallbackList(),
        skills: SkillItem.fallbackList(),
      );
    }
  }

  Future<void> submitMessage({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    final client = _client;
    if (client == null) {
      throw Exception(
        'Supabase is not configured yet. Add SUPABASE_URL and SUPABASE_ANON_KEY.',
      );
    }

    await client.from('contact_messages').insert({
      'sender_name': name.trim(),
      'sender_email': email.trim(),
      'subject': subject.trim().isEmpty ? 'Portfolio Inquiry' : subject.trim(),
      'message': message.trim(),
    });
  }

  Future<void> signIn(String email, String password) async {
    final client = _client;
    if (client == null) {
      throw Exception('Supabase is not configured yet.');
    }
    await client.auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> signOut() async {
    await _client?.auth.signOut();
  }

  Future<void> updateProfile(ProfileSettings profile) async {
    final client = _client;
    if (client == null) return;
    if (profile.id == 'default') {
      await client.from('profile_settings').insert(profile.toJson());
    } else {
      await client
          .from('profile_settings')
          .update(profile.toJson())
          .eq('id', profile.id);
    }
  }

  Future<void> upsertProject(ProjectItem project, {bool isNew = false}) async {
    final client = _client;
    if (client == null) return;
    if (isNew || project.id.isEmpty) {
      await client.from('projects').insert(project.toJson());
    } else {
      await client
          .from('projects')
          .update(project.toJson())
          .eq('id', project.id);
    }
  }

  Future<void> deleteProject(String id) async {
    final client = _client;
    if (client == null) return;
    await client.from('projects').delete().eq('id', id);
  }

  Future<void> upsertEducation(EducationItem item, {bool isNew = false}) async {
    final client = _client;
    if (client == null) return;
    if (isNew || item.id.isEmpty) {
      await client.from('education').insert(item.toJson());
    } else {
      await client.from('education').update(item.toJson()).eq('id', item.id);
    }
  }

  Future<void> deleteEducation(String id) async {
    final client = _client;
    if (client == null) return;
    await client.from('education').delete().eq('id', id);
  }

  Future<List<ContactMessage>> fetchMessages() async {
    final client = _client;
    if (client == null) return [];
    final rows = await client
        .from('contact_messages')
        .select()
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((e) => ContactMessage.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> markMessageRead(String id, bool isRead) async {
    final client = _client;
    if (client == null) return;
    await client
        .from('contact_messages')
        .update({'is_read': isRead})
        .eq('id', id);
  }

  Future<void> deleteMessage(String id) async {
    final client = _client;
    if (client == null) return;
    await client.from('contact_messages').delete().eq('id', id);
  }
}
