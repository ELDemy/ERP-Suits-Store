import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  const AppConfig({
    required this.brandName,
    required this.logoAsset,
    this.compactLogoAsset,
    required this.showDemo,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
  });

  factory AppConfig.fromEnvironment({required bool isRelease}) {
    final env = dotenv.isInitialized ? dotenv.env : const <String, String>{};
    final demoFromEnv = env['FIVE_STAR_DEMO']?.trim().toLowerCase();
    final showDemoFlag = const bool.hasEnvironment('FIVE_STAR_DEMO')
        ? const bool.fromEnvironment('FIVE_STAR_DEMO', defaultValue: true)
        : demoFromEnv != 'false';
    const urlDefine = String.fromEnvironment('SUPABASE_URL');
    const keyDefine = String.fromEnvironment('SUPABASE_ANON_KEY');
    return AppConfig(
      brandName: 'Five Star',
      logoAsset: 'assets/branding/five_star.jpg',
      compactLogoAsset: 'assets/branding/five_star_logo.jpg',
      showDemo: showDemoFlag && !isRelease,
      supabaseUrl: urlDefine.isNotEmpty
          ? urlDefine
          : (env['SUPABASE_URL'] ?? '').trim(),
      supabaseAnonKey: keyDefine.isNotEmpty
          ? keyDefine
          : (env['SUPABASE_ANON_KEY'] ?? '').trim(),
    );
  }

  final String brandName;
  final String logoAsset;
  final String? compactLogoAsset;
  final bool showDemo;

  /// Public Supabase project URL (loaded from `.env` or `--dart-define=SUPABASE_URL=...`).
  final String supabaseUrl;

  /// Public Supabase anon/publishable key (never put `service_role` or B2 keys here).
  final String supabaseAnonKey;

  bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
