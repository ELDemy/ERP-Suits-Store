/// Display density presets shared across forms, rows, and spacing.
enum DisplayDensity {
  compact(
    storageKey: 'compact',
    minRowHeight: 44,
    itemGap: 8,
    sectionGap: 16,
    fieldVerticalPadding: 10,
    fieldHorizontalPadding: 12,
    cardPadding: 12,
  ),
  comfortable(
    storageKey: 'comfortable',
    minRowHeight: 56,
    itemGap: 12,
    sectionGap: 24,
    fieldVerticalPadding: 14,
    fieldHorizontalPadding: 14,
    cardPadding: 16,
  ),
  spacious(
    storageKey: 'spacious',
    minRowHeight: 68,
    itemGap: 16,
    sectionGap: 32,
    fieldVerticalPadding: 18,
    fieldHorizontalPadding: 16,
    cardPadding: 20,
  );

  const DisplayDensity({
    required this.storageKey,
    required this.minRowHeight,
    required this.itemGap,
    required this.sectionGap,
    required this.fieldVerticalPadding,
    required this.fieldHorizontalPadding,
    required this.cardPadding,
  });

  final String storageKey;
  final double minRowHeight;
  final double itemGap;
  final double sectionGap;
  final double fieldVerticalPadding;
  final double fieldHorizontalPadding;
  final double cardPadding;

  static DisplayDensity fromStorage(String? value) => DisplayDensity.values
      .firstWhere(
        (preset) => preset.storageKey == value,
        orElse: () => DisplayDensity.comfortable,
      );
}

