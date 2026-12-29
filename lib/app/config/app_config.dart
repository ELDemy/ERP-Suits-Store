class AppConfig {
  const AppConfig({
    required this.brandName,
    required this.logoAsset,
    this.compactLogoAsset,
    required this.showDemo,
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
  });

  factory AppConfig.fromEnvironment({required bool isRelease}) => AppConfig(
    brandName: 'Five Star',
    logoAsset: 'assets/branding/five_star.jpg',
    compactLogoAsset: 'assets/branding/five_star_logo.jpg',
    showDemo:
        const bool.fromEnvironment('FIVE_STAR_DEMO', defaultValue: true) &&
        !isRelease,
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  final String brandName;
  final String logoAsset;
  final String? compactLogoAsset;
  final bool showDemo;

  /// Public Supabase project URL (supplied via `--dart-define=SUPABASE_URL=...`).
  final String supabaseUrl;

  /// Public Supabase anon/publishable key (never put `service_role` or B2 keys here).
  final String supabaseAnonKey;

  bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
