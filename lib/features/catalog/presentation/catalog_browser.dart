import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../../shared/design_system/page_content.dart';
import '../catalog_product.dart';
import 'catalog_filter_dialog.dart';
import 'components/catalog_filter_bar.dart';
import 'components/catalog_results.dart';

class CatalogBrowser extends StatefulWidget {
  const CatalogBrowser({
    super.key,
    required this.title,
    required this.products,
    required this.onProduct,
    this.selectedCodes,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final List<CatalogProduct> products;
  final ValueChanged<CatalogProduct> onProduct;
  final Set<String>? selectedCodes;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  State<CatalogBrowser> createState() => _CatalogBrowserState();
}

class _CatalogBrowserState extends State<CatalogBrowser> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _pageScroll = ScrollController();
  CatalogFilters _filters = const CatalogFilters();
  bool _rentOnly = false;

  bool get _isNarrowed =>
      _search.text.isNotEmpty || _rentOnly || _filters.count > 0;

  void _focusSearch() {
    if (_pageScroll.hasClients) _pageScroll.jumpTo(0);
    // A long catalog may have recycled the search field above the viewport.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ModalRoute.isCurrentOf(context) == true) {
        _searchFocus.requestFocus();
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _editFilters() async {
    final filters = await showDialog<CatalogFilters>(
      context: context,
      builder: (_) => CatalogFilterDialog(
        applied: _filters,
        sizes: widget.products.map((product) => product.size).toSet(),
      ),
    );
    if (mounted && filters != null) setState(() => _filters = filters);
  }

  void _reset() => setState(() {
    _search.clear();
    _rentOnly = false;
    _filters = const CatalogFilters();
  });

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _pageScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = westernDigits(_search.text.trim().toLowerCase());
    final matches = widget.products.where((product) {
      final text = '${product.code} ${product.nameAr} ${product.nameEn}';
      return text.toLowerCase().contains(query) &&
          (!_rentOnly || product.rentalPrice != null) &&
          _filters.matches(product);
    }).toList();
    final compact = MediaQuery.sizeOf(context).width < compactWidth;

    // Desktop: Ctrl+F focuses the search field, Esc clears it.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _focusSearch,
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            setState(_search.clear),
      },
      child: Focus(
        autofocus: true,
        child: PageContent(
          title: widget.onBack == null && compact ? l10n.branch : widget.title,
          scrollController: _pageScroll,
          loadingLayout: LoadingLayout.catalog,
          compactBack: widget.onBack == null
              ? null
              : BackButton(onPressed: widget.onBack),
          actions: [
            Text(
              l10n.productCount(matches.length.toString()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            ...widget.actions,
          ],
          children: [
            CatalogFilterBar(
              searchController: _search,
              searchFocus: _searchFocus,
              filterCount: _filters.count,
              rentOnly: _rentOnly,
              selectedCategories: _filters.categories,
              showClear: _isNarrowed,
              onSearchChanged: (_) => setState(() {}),
              onClearSearch: () => setState(_search.clear),
              onEditFilters: _editFilters,
              onRentChanged: (value) => setState(() => _rentOnly = value),
              onCategoryChanged: (category, selected) => setState(() {
                _filters = _filters.withCategory(category, selected);
              }),
              onClear: _reset,
            ),
            const SizedBox(height: 16),
            CatalogResults(
              products: matches,
              selectedCodes: widget.selectedCodes,
              onProduct: widget.onProduct,
              onReset: _isNarrowed ? _reset : null,
            ),
          ],
        ),
      ),
    );
  }
}
