import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../catalog_product.dart';

class CatalogFilters {
  const CatalogFilters({this.categories = const {}, this.sizes = const {}});

  final Set<ProductCategory> categories;
  // A null size represents the catalog's one-size option.
  final Set<String?> sizes;

  int get count => categories.length + sizes.length;

  CatalogFilters withCategory(ProductCategory category, bool selected) {
    final updated = {...categories};
    if (selected) {
      updated.add(category);
    } else {
      updated.remove(category);
    }
    return CatalogFilters(categories: Set.unmodifiable(updated), sizes: sizes);
  }

  bool matches(CatalogProduct product) =>
      (categories.isEmpty || categories.contains(product.category)) &&
      (sizes.isEmpty || sizes.contains(product.size));
}

class CatalogFilterDialog extends StatefulWidget {
  const CatalogFilterDialog({
    super.key,
    required this.applied,
    required this.sizes,
  });

  final CatalogFilters applied;
  final Set<String?> sizes;

  @override
  State<CatalogFilterDialog> createState() => _CatalogFilterDialogState();
}

class _CatalogFilterDialogState extends State<CatalogFilterDialog> {
  // Edit copies so Escape, barrier dismissal and Cancel all discard the draft.
  late final _categories = {...widget.applied.categories};
  late final _sizes = {...widget.applied.sizes};

  void _toggle<T>(Set<T> choices, T value, bool selected) {
    setState(() {
      if (selected) {
        choices.add(value);
      } else {
        choices.remove(value);
      }
    });
  }

  void _apply() {
    Navigator.of(context).pop(
      CatalogFilters(
        categories: Set.unmodifiable(_categories),
        sizes: Set.unmodifiable(_sizes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sizes = widget.sizes.whereType<String>().toList()..sort();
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
            Text(l10n.categories, style: heading),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final category in ProductCategory.values)
                  FilterChip(
                    label: Text(category.label(l10n)),
                    selected: _categories.contains(category),
                    onSelected: (selected) =>
                        _toggle(_categories, category, selected),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(l10n.sizes, style: heading),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final size in [
                  ...sizes,
                  if (widget.sizes.contains(null)) null,
                ])
                  FilterChip(
                    label: Text(size ?? l10n.oneSize),
                    selected: _sizes.contains(size),
                    onSelected: (selected) => _toggle(_sizes, size, selected),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() {
            _categories.clear();
            _sizes.clear();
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
