import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/domain/entities/catalog_entities.dart';
import '../../../catalog/presentation/components/catalog_chip.dart';
import '../../../catalog/presentation/components/catalog_toolbar.dart';

/// Matches the agreed Home filter layout: search + filter dialog button above
/// one horizontally scrollable row containing only Rent and main categories.
class LiveCatalogFilterBar extends StatelessWidget {
  const LiveCatalogFilterBar({
    super.key,
    required this.searchController,
    required this.searchFocus,
    required this.categories,
    required this.filterCount,
    required this.rentOnly,
    required this.selectedCategoryIds,
    required this.showClear,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onEditFilters,
    required this.onRentToggled,
    required this.onCategoryToggled,
    required this.onReset,
  });

  final TextEditingController searchController;
  final FocusNode searchFocus;
  final List<ProductCategoryEntity> categories;
  final int filterCount;
  final bool rentOnly;
  final Set<String> selectedCategoryIds;
  final bool showClear;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onEditFilters;
  final ValueChanged<bool> onRentToggled;
  final void Function(String categoryId, bool selected) onCategoryToggled;
  final VoidCallback onReset;

  IconData _categoryIcon(String codePrefix) =>
      switch (codePrefix.trim().toUpperCase()) {
        'SUIT' || 'SUT' => LucideIcons.jacket,
        'SHRT' || 'SHIR' || 'SH' => LucideIcons.shirt,
        'SHOE' || 'SHO' => LucideIcons.footprints,
        'ACC' || 'ACCS' || 'BELT' || 'TIE' => LucideIcons.watch,
        _ => LucideIcons.tag,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = l10n.localeName == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CatalogToolbar(
          searchController: searchController,
          searchFocus: searchFocus,
          filterCount: filterCount,
          onSearchChanged: onSearchChanged,
          onClearSearch: onClearSearch,
          onEditFilters: onEditFilters,
        ),
        const SizedBox(height: 12),
        SelectionContainer.disabled(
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
                    onSelected: onRentToggled,
                  ),
                  for (final category in categories)
                    CatalogChip(
                      label: isArabic ? category.nameAr : category.nameEn,
                      icon: _categoryIcon(category.codePrefix),
                      selected: selectedCategoryIds.contains(category.id),
                      onSelected: (selected) =>
                          onCategoryToggled(category.id, selected),
                    ),
                  if (showClear)
                    TextButton.icon(
                      onPressed: onReset,
                      icon: const Icon(LucideIcons.rotateCcw, size: 16),
                      label: Text(l10n.clearFilters),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
