import 'package:material_ui/material_ui.dart';

import '../../catalog_product.dart';
import 'catalog_chip_row.dart';
import 'catalog_toolbar.dart';

class CatalogFilterBar extends StatelessWidget {
  const CatalogFilterBar({
    super.key,
    required this.searchController,
    required this.searchFocus,
    required this.filterCount,
    required this.rentOnly,
    required this.selectedCategories,
    required this.showClear,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onEditFilters,
    required this.onRentChanged,
    required this.onCategoryChanged,
    required this.onClear,
  });

  final TextEditingController searchController;
  final FocusNode searchFocus;
  final int filterCount;
  final bool rentOnly;
  final Set<ProductCategory> selectedCategories;
  final bool showClear;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onEditFilters;
  final ValueChanged<bool> onRentChanged;
  final void Function(ProductCategory category, bool selected)
  onCategoryChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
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
        CatalogChipRow(
          rentOnly: rentOnly,
          selectedCategories: selectedCategories,
          showClear: showClear,
          onRentChanged: onRentChanged,
          onCategoryChanged: onCategoryChanged,
          onClear: onClear,
        ),
      ],
    );
  }
}
