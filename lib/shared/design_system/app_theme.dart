import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'content_motion.dart';

abstract final class AppColors {
  static const ink = Color(0xff191919);
  static const navigation = Color(0xff101010);
  static const accent = Color(0xffc7a76e); // decoration and dark navigation
  static const controlBorder = Color(0xff8a877f);
  static const gold = Color(0xff80612e); // text, icons, focus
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
    onPrimary: Colors.white,
    secondary: AppColors.gold,
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.ink,
    outline: AppColors.controlBorder,
    outlineVariant: AppColors.border,
  );
  final base = ThemeData(
    colorScheme: palette,
    scaffoldBackgroundColor: AppColors.canvas,
    fontFamily: 'IBMPlexSansArabic',
    dividerColor: AppColors.border,
  );

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: panelRadius,
        borderSide: BorderSide(color: color, width: width),
      );

  const buttonSize = Size(64, 48);
  const buttonShape = RoundedRectangleBorder(borderRadius: panelRadius);
  WidgetStateBorderSide controlSide(Color idleColor) =>
      WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return const BorderSide(color: AppColors.border);
        }
        if (states.contains(WidgetState.focused)) {
          return const BorderSide(color: AppColors.gold, width: 2);
        }
        return BorderSide(
          color: states.contains(WidgetState.selected)
              ? AppColors.gold
              : idleColor,
        );
      });

  return base.copyWith(
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.windows: ScreenFadeTransitions(),
        TargetPlatform.android: ScreenFadeTransitions(),
      },
    ),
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
        fontSize: 16.sp.clamp(14.0, 18.0).toDouble(),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: inputBorder(AppColors.border),
      enabledBorder: inputBorder(AppColors.border),
      disabledBorder: inputBorder(AppColors.border),
      focusedBorder: inputBorder(AppColors.gold, 2),
      errorBorder: inputBorder(palette.error),
      focusedErrorBorder: inputBorder(palette.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        shape: buttonShape,
        side: controlSide(AppColors.controlBorder),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.gold,
        shape: buttonShape,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: AppColors.alertBackground,
      side: controlSide(AppColors.border),
      shape: const StadiumBorder(),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: panelRadius,
        side: BorderSide(color: AppColors.border),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: buttonShape,
    ),
  );
}
