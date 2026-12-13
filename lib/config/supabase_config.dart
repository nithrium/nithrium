class SupabaseConfig {
  /// Pass these at build/run time via --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
  /// or replace the default strings below before deploying.
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
}
