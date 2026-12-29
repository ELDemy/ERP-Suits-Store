import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';

import 'brand_config.dart';
import 'content_motion.dart';
import 'density/display_density.dart';
import 'theme_extensions.dart';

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
const dialogRadius = BorderRadius.all(Radius.circular(16));
const sheetTopRadius = BorderRadius.vertical(top: Radius.circular(20));
const compactWidth = 720.0;

ThemeData buildAppTheme({
  BrandConfig brand = BrandConfig.fiveStar,
  DisplayDensity density = DisplayDensity.comfortable,
}) {
  final palette = ColorScheme.fromSeed(seedColor: brand.accent).copyWith(
    primary: brand.ink,
    onPrimary: Colors.white,
    secondary: brand.gold,
    onSecondary: Colors.white,
    error: brand.error,
    onError: Colors.white,
    surface: brand.surface,
    onSurface: brand.ink,
    outline: brand.controlBorder,
    outlineVariant: brand.border,
  );
  final base = ThemeData(
    colorScheme: palette,
    scaffoldBackgroundColor: brand.canvas,
    fontFamily: 'IBMPlexSansArabic',
    dividerColor: brand.border,
    focusColor: brand.gold.withValues(alpha: 0.14),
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
          return BorderSide(color: brand.border);
        }
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: brand.gold, width: 2);
        }
        return BorderSide(
          color: states.contains(WidgetState.selected) ? brand.gold : idleColor,
        );
      });

  return base.copyWith(
    extensions: [
      AppSemanticColors.fromBrand(brand),
      AppDensityTokens.forDensity(density),
    ],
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
      fillColor: brand.surface,
      contentPadding: EdgeInsets.symmetric(
        horizontal: density.fieldHorizontalPadding,
        vertical: density.fieldVerticalPadding,
      ),
      border: inputBorder(brand.border),
      enabledBorder: inputBorder(brand.border),
      disabledBorder: inputBorder(brand.border),
      focusedBorder: inputBorder(brand.gold, 2),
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
        side: controlSide(brand.controlBorder),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: brand.gold,
        shape: buttonShape,
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: brand.surface,
      selectedColor: brand.alertBackground,
      side: controlSide(brand.border),
      shape: const StadiumBorder(),
    ),
    cardTheme: CardThemeData(
      color: brand.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: panelRadius,
        side: BorderSide(color: brand.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: brand.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: dialogRadius),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: brand.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: sheetTopRadius),
    ),
  );
}
