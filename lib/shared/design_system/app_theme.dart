import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const ink = Color(0xff191919);
  static const navigation = Color(0xff101010);
  static const accent = Color(0xffc7a76e);
  static const canvas = Color(0xfff6f5f2);
  static const border = Color(0xffe5e4df);
  static const subdued = Color(0xff636363);
  static const scheduleHeader = Color(0xffefefed);
  static const scheduleSection = Color(0xfff7f7f6);
  static const scheduleStatus = Color(0xffeeefed);
  static const photoBackdrop = Color(0xffded8d1);
  static const panelShadow = BoxShadow(
    color: Color(0x1a0a0d12),
    offset: Offset(0, 2),
    blurRadius: 6,
  );
  static const alertBackground = Color(0xfff7ecd9);
  static const alertText = Color(0xff715124);
}

const panelRadius = BorderRadius.all(Radius.circular(11));
const compactWidth = 720.0;

ThemeData buildAppTheme() {
  final palette = ColorScheme.fromSeed(seedColor: AppColors.accent).copyWith(
    primary: AppColors.ink,
    secondary: const Color(0xff80612e),
    surface: Colors.white,
    outlineVariant: AppColors.border,
  );
  final base = ThemeData(
    colorScheme: palette,
    scaffoldBackgroundColor: AppColors.canvas,
    fontFamily: 'IBMPlexSansArabic',
    dividerColor: AppColors.border,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: panelRadius),
      filled: true,
      fillColor: Colors.white,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 28.sp.clamp(24.0, 32.0).toDouble(),
        fontWeight: FontWeight.w700,
      ),
      titleLarge: base.textTheme.titleLarge?.copyWith(
        fontSize: 20.sp.clamp(18.0, 24.0).toDouble(),
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 15.sp.clamp(14.0, 16.0).toDouble(),
      ),
    ),
  );
}
