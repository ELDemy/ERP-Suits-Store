import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/app_theme.dart';

class CatalogToolbar extends StatelessWidget {
  const CatalogToolbar({
    super.key,
    required this.searchController,
    required this.searchFocus,
    required this.filterCount,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onEditFilters,
  });

  final TextEditingController searchController;
  final FocusNode searchFocus;
  final int filterCount;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final VoidCallback onEditFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = filterCount > 0;

    return SelectionContainer.disabled(
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('catalog-search'),
              controller: searchController,
              focusNode: searchFocus,
              textInputAction: TextInputAction.search,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                hintText: l10n.searchProducts,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                prefixIcon: const Icon(LucideIcons.search, size: 19),
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: MaterialLocalizations.of(context)
                            .clearButtonTooltip,
                        onPressed: onClearSearch,
                        icon: const Icon(LucideIcons.x, size: 18),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.outlined(
            key: const ValueKey('catalog-filters'),
            tooltip: l10n.productFilters,
            onPressed: onEditFilters,
            style: IconButton.styleFrom(
              minimumSize: const Size(52, 52),
              shape: const RoundedRectangleBorder(borderRadius: panelRadius),
              backgroundColor: filtered
                  ? AppColors.alertBackground
                  : Colors.white,
              side: BorderSide(
                color: filtered ? AppColors.gold : AppColors.border,
              ),
            ),
            icon: Badge(
              isLabelVisible: filtered,
              backgroundColor: Theme.of(context).colorScheme.secondary,
              textColor: Colors.white,
              label: Text(
                '$filterCount',
                semanticsLabel: l10n.filterCount('$filterCount'),
              ),
              child: const Icon(LucideIcons.slidersHorizontal, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

