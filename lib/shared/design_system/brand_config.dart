import 'package:material_ui/material_ui.dart';

/// Typed organization branding and palette tokens consumed by [buildAppTheme].
class BrandConfig {
  const BrandConfig({
    required this.brandName,
    required this.logoAsset,
    this.compactLogoAsset,
    required this.ink,
    required this.navigation,
    required this.accent,
    required this.gold,
    required this.canvas,
    required this.surface,
    required this.border,
    required this.controlBorder,
    required this.subdued,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.alertBackground,
    required this.alertText,
  });

  final String brandName;
  final String logoAsset;
  final String? compactLogoAsset;
  final Color ink;
  final Color navigation;
  final Color accent;
  final Color gold;
  final Color canvas;
  final Color surface;
  final Color border;
  final Color controlBorder;
  final Color subdued;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color alertBackground;
  final Color alertText;

  /// Default Five Star brand configuration.
  static const fiveStar = BrandConfig(
    brandName: 'Five Star',
    logoAsset: 'assets/branding/five_star.jpg',
    compactLogoAsset: 'assets/branding/five_star_logo.jpg',
    ink: Color(0xff191919),
    navigation: Color(0xff101010),
    accent: Color(0xffc7a76e),
    gold: Color(0xff80612e),
    canvas: Color(0xfff6f5f2),
    surface: Colors.white,
    border: Color(0xffe5e4df),
    controlBorder: Color(0xff8a877f),
    subdued: Color(0xff636363),
    success: Color(0xff166441),
    warning: Color(0xff8b4b03),
    error: Color(0xff9b3232),
    info: Color(0xff365d95),
    alertBackground: Color(0xfff7ecd9),
    alertText: Color(0xff715124),
  );

  /// Development-only sample second brand used strictly inside the playground
  /// to verify that components consume theme tokens instead of hardcoded colors.
  static const sampleAlternate = BrandConfig(
    brandName: 'Royal Atelier',
    logoAsset: 'assets/branding/five_star.jpg',
    compactLogoAsset: 'assets/branding/five_star_logo.jpg',
    ink: Color(0xff14213d),
    navigation: Color(0xff0d1b2a),
    accent: Color(0xff5fa8d3),
    gold: Color(0xff1d5b79),
    canvas: Color(0xfff2f5f8),
    surface: Colors.white,
    border: Color(0xffd7e0e8),
    controlBorder: Color(0xff6c7d8c),
    subdued: Color(0xff51606e),
    success: Color(0xff156c5c),
    warning: Color(0xff9a5204),
    error: Color(0xffa62c3c),
    info: Color(0xff235789),
    alertBackground: Color(0xffe1eff6),
    alertText: Color(0xff164863),
  );
}
