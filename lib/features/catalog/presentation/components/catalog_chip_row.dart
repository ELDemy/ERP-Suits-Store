import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../catalog_product.dart';
import 'catalog_chip.dart';

class CatalogChipRow extends StatelessWidget {
  const CatalogChipRow({
    super.key,
    required this.rentOnly,
    required this.selectedCategories,
    required this.showClear,
    required this.onRentChanged,
    required this.onCategoryChanged,
    required this.onClear,
  });

  final bool rentOnly;
  final Set<ProductCategory> selectedCategories;
  final bool showClear;
  final ValueChanged<bool> onRentChanged;
  final void Function(ProductCategory category, bool selected)
  onCategoryChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SelectionContainer.disabled(
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          dragDevices: {
            ...ScrollConfiguration.of(context).dragDevices,
            PointerDeviceKind.mouse,
          },
        ),
        child: SingleChildScrollView(
          key: const ValueKey('catalog-chip-row'),
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              CatalogChip(
                label: l10n.rent,
                icon: LucideIcons.keyRound,
                selected: rentOnly,
                onSelected: onRentChanged,
              ),
              for (final category in ProductCategory.values)
                CatalogChip(
                  label: category.label(l10n),
                  icon: switch (category) {
                    ProductCategory.suit => LucideIcons.briefcaseBusiness,
                    ProductCategory.shirt => LucideIcons.shirt,
                    ProductCategory.shoe => LucideIcons.footprints,
                    ProductCategory.accessory => LucideIcons.watch,
                  },
                  selected: selectedCategories.contains(category),
                  onSelected: (selected) =>
                      onCategoryChanged(category, selected),
                ),
              if (showClear)
                TextButton.icon(
                  onPressed: onClear,
                  icon: const Icon(LucideIcons.rotateCcw, size: 16),
                  label: Text(l10n.clearFilters),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
