class AppConfig {
  const AppConfig({
    required this.brandName,
    required this.logoAsset,
    required this.showDemo,
  });

  factory AppConfig.fromEnvironment({required bool isRelease}) => AppConfig(
    brandName: 'Five Star',
    logoAsset: 'assets/branding/five_star.jpg',
    showDemo:
        const bool.fromEnvironment('FIVE_STAR_DEMO', defaultValue: true) &&
        !isRelease,
  );

  final String brandName;
  final String logoAsset;
  final bool showDemo;
}
