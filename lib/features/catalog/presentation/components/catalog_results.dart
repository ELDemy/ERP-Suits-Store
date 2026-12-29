import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/content_motion.dart';
import '../../catalog_product.dart';
import 'catalog_empty_state.dart';
import 'catalog_grid.dart';

class CatalogResults extends StatelessWidget {
  const CatalogResults({
    super.key,
    required this.products,
    required this.selectedCodes,
    required this.onProduct,
    required this.onReset,
  });

  final List<CatalogProduct> products;
  final Set<String>? selectedCodes;
  final ValueChanged<CatalogProduct> onProduct;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ContentFade(
      revision: Object.hashAll(products.map((product) => product.code)),
      child: products.isEmpty
          ? CatalogEmptyState(
              message: l10n.noProducts,
              actionLabel: l10n.clearFilters,
              onReset: onReset,
            )
          : CatalogGrid(
              products: products,
              selectedCodes: selectedCodes,
              onProduct: onProduct,
            ),
    );
  }
}

