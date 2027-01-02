import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/domain/entities/catalog_entities.dart';

/// Immutable multi-select filter state for the Drift-backed catalog (`HOME-01`).
final class LiveCatalogFilters {
  const LiveCatalogFilters({
    this.categoryIds = const {},
    this.sizes = const {},
    this.colors = const {},
    this.rentOnly = false,
  });

  final Set<String> categoryIds;
  final Set<String> sizes;
  final Set<String> colors;
  final bool rentOnly;

  int get count =>
      categoryIds.length + sizes.length + colors.length + (rentOnly ? 1 : 0);

  LiveCatalogFilters copyWith({
    Set<String>? categoryIds,
    Set<String>? sizes,
    Set<String>? colors,
    bool? rentOnly,
  }) =>
      LiveCatalogFilters(
        categoryIds: categoryIds ?? this.categoryIds,
        sizes: sizes ?? this.sizes,
        colors: colors ?? this.colors,
        rentOnly: rentOnly ?? this.rentOnly,
      );

  LiveCatalogFilters withCategory(String categoryId, bool selected) {
    final updated = {...categoryIds};
    if (selected) {
      updated.add(categoryId);
    } else {
      updated.remove(categoryId);
    }
    return copyWith(categoryIds: Set.unmodifiable(updated));
  }

  bool matches(CatalogVariantCardEntity card) {
    if (rentOnly && !card.product.isRentable) return false;
    if (categoryIds.isNotEmpty && !categoryIds.contains(card.category.id)) {
      return false;
    }
    if (sizes.isNotEmpty && !sizes.contains(card.variant.size)) return false;
    if (colors.isNotEmpty && !colors.contains(card.variant.color)) return false;
    return true;
  }
}

/// Filter dialog exposing all catalog filter groups: rental, categories,
/// sizes, and colors. Edits a draft copy so Cancel/Escape discards changes.
class LiveCatalogFilterDialog extends StatefulWidget {
  const LiveCatalogFilterDialog({
    super.key,
    required this.applied,
    required this.categories,
    required this.sizes,
    required this.colors,
  });

  final LiveCatalogFilters applied;
  final List<ProductCategoryEntity> categories;
  final List<String> sizes;
  final List<String> colors;

  @override
  State<LiveCatalogFilterDialog> createState() =>
      _LiveCatalogFilterDialogState();
}

class _LiveCatalogFilterDialogState extends State<LiveCatalogFilterDialog> {
  late final _categoryIds = {...widget.applied.categoryIds};
  late final _sizes = {...widget.applied.sizes};
  late final _colors = {...widget.applied.colors};
  late bool _rentOnly = widget.applied.rentOnly;

  void _toggle(Set<String> set, String value, bool selected) {
    setState(() {
      if (selected) {
        set.add(value);
      } else {
        set.remove(value);
      }
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      LiveCatalogFilters(
        categoryIds: Set.unmodifiable(_categoryIds),
        sizes: Set.unmodifiable(_sizes),
        colors: Set.unmodifiable(_colors),
        rentOnly: _rentOnly,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = l10n.localeName == 'ar';
    final heading = Theme.of(context).textTheme.titleSmall;

    return AlertDialog(
      scrollable: true,
      title: Text(l10n.productFilters),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      content: SizedBox(
        width: 410,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FilterChip(
              label: Text(l10n.catalogRentableOnly),
              selected: _rentOnly,
              onSelected: (selected) => setState(() => _rentOnly = selected),
            ),
            const SizedBox(height: 16),
            Text(l10n.categories, style: heading),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final category in widget.categories)
                  FilterChip(
                    label: Text(isArabic ? category.nameAr : category.nameEn),
                    selected: _categoryIds.contains(category.id),
                    onSelected: (selected) =>
                        _toggle(_categoryIds, category.id, selected),
                  ),
              ],
            ),
            if (widget.sizes.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(l10n.sizes, style: heading),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final size in widget.sizes)
                    FilterChip(
                      label: Text(size),
                      selected: _sizes.contains(size),
                      onSelected: (selected) =>
                          _toggle(_sizes, size, selected),
                    ),
                ],
              ),
            ],
            if (widget.colors.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(l10n.catalogColors, style: heading),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final color in widget.colors)
                    FilterChip(
                      label: Text(color),
                      selected: _colors.contains(color),
                      onSelected: (selected) =>
                          _toggle(_colors, color, selected),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() {
            _rentOnly = false;
            _categoryIds.clear();
            _sizes.clear();
            _colors.clear();
          }),
          child: Text(l10n.reset),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _apply, child: Text(l10n.applyFilters)),
      ],
    );
  }
}

