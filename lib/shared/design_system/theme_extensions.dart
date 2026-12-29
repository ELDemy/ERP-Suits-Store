import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'brand_config.dart';
import 'density/display_density.dart';

/// Semantic and brand-derived colors exposed via [Theme.of].
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.navigation,
    required this.accent,
    required this.gold,
    required this.canvas,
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

  factory AppSemanticColors.fromBrand(BrandConfig brand) => AppSemanticColors(
    navigation: brand.navigation,
    accent: brand.accent,
    gold: brand.gold,
    canvas: brand.canvas,
    border: brand.border,
    controlBorder: brand.controlBorder,
    subdued: brand.subdued,
    success: brand.success,
    warning: brand.warning,
    error: brand.error,
    info: brand.info,
    alertBackground: brand.alertBackground,
    alertText: brand.alertText,
  );

  final Color navigation;
  final Color accent;
  final Color gold;
  final Color canvas;
  final Color border;
  final Color controlBorder;
  final Color subdued;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;
  final Color alertBackground;
  final Color alertText;

  @override
  AppSemanticColors copyWith({
    Color? navigation,
    Color? accent,
    Color? gold,
    Color? canvas,
    Color? border,
    Color? controlBorder,
    Color? subdued,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
    Color? alertBackground,
    Color? alertText,
  }) => AppSemanticColors(
    navigation: navigation ?? this.navigation,
    accent: accent ?? this.accent,
    gold: gold ?? this.gold,
    canvas: canvas ?? this.canvas,
    border: border ?? this.border,
    controlBorder: controlBorder ?? this.controlBorder,
    subdued: subdued ?? this.subdued,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    info: info ?? this.info,
    alertBackground: alertBackground ?? this.alertBackground,
    alertText: alertText ?? this.alertText,
  );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      navigation: Color.lerp(navigation, other.navigation, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      border: Color.lerp(border, other.border, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
      subdued: Color.lerp(subdued, other.subdued, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
      alertBackground: Color.lerp(alertBackground, other.alertBackground, t)!,
      alertText: Color.lerp(alertText, other.alertText, t)!,
    );
  }
}

/// Spacing and row-height metrics driven by [DisplayDensity].
@immutable
class AppDensityTokens extends ThemeExtension<AppDensityTokens> {
  const AppDensityTokens({
    required this.density,
    required this.minRowHeight,
    required this.itemGap,
    required this.sectionGap,
    required this.fieldVerticalPadding,
    required this.fieldHorizontalPadding,
    required this.cardPadding,
  });

  factory AppDensityTokens.forDensity(DisplayDensity density) =>
      AppDensityTokens(
        density: density,
        minRowHeight: density.minRowHeight,
        itemGap: density.itemGap,
        sectionGap: density.sectionGap,
        fieldVerticalPadding: density.fieldVerticalPadding,
        fieldHorizontalPadding: density.fieldHorizontalPadding,
        cardPadding: density.cardPadding,
      );

  final DisplayDensity density;
  final double minRowHeight;
  final double itemGap;
  final double sectionGap;
  final double fieldVerticalPadding;
  final double fieldHorizontalPadding;
  final double cardPadding;

  @override
  AppDensityTokens copyWith({
    DisplayDensity? density,
    double? minRowHeight,
    double? itemGap,
    double? sectionGap,
    double? fieldVerticalPadding,
    double? fieldHorizontalPadding,
    double? cardPadding,
  }) => AppDensityTokens(
    density: density ?? this.density,
    minRowHeight: minRowHeight ?? this.minRowHeight,
    itemGap: itemGap ?? this.itemGap,
    sectionGap: sectionGap ?? this.sectionGap,
    fieldVerticalPadding: fieldVerticalPadding ?? this.fieldVerticalPadding,
    fieldHorizontalPadding:
        fieldHorizontalPadding ?? this.fieldHorizontalPadding,
    cardPadding: cardPadding ?? this.cardPadding,
  );

  @override
  AppDensityTokens lerp(AppDensityTokens? other, double t) {
    if (other == null) return this;
    return AppDensityTokens(
      density: t < 0.5 ? density : other.density,
      minRowHeight: lerpDouble(minRowHeight, other.minRowHeight, t)!,
      itemGap: lerpDouble(itemGap, other.itemGap, t)!,
      sectionGap: lerpDouble(sectionGap, other.sectionGap, t)!,
      fieldVerticalPadding:
          lerpDouble(fieldVerticalPadding, other.fieldVerticalPadding, t)!,
      fieldHorizontalPadding:
          lerpDouble(fieldHorizontalPadding, other.fieldHorizontalPadding, t)!,
      cardPadding: lerpDouble(cardPadding, other.cardPadding, t)!,
    );
  }
}

extension DesignSystemThemeContext on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ??
      AppSemanticColors.fromBrand(BrandConfig.fiveStar);

  AppDensityTokens get densityTokens =>
      Theme.of(this).extension<AppDensityTokens>() ??
      AppDensityTokens.forDensity(DisplayDensity.comfortable);
}

