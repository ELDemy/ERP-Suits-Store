import 'package:material_ui/material_ui.dart';

import '../../catalog_product.dart';
import 'product_card.dart';

class CatalogGrid extends StatelessWidget {
  const CatalogGrid({
    super.key,
    required this.products,
    required this.selectedCodes,
    required this.onProduct,
  });

  final List<CatalogProduct> products;
  final Set<String>? selectedCodes;
  final ValueChanged<CatalogProduct> onProduct;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final maxWidth = constraints.maxWidth;
        // Keep desktop cards at least 230 logical pixels wide.
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final columns = switch (maxWidth / textScale.clamp(1.0, 2.0)) {
          < 285 => 1,
          < 722 => 2,
          < 968 => 3,
          < 1460 => 4,
          _ => 5,
        };
        final width = (maxWidth - (columns - 1) * gap) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final product in products)
              SizedBox(
                key: ValueKey('slot-${product.code}'),
                width: width,
                child: ProductCard(
                  key: ValueKey(product.code),
                  product: product,
                  selected: selectedCodes?.contains(product.code),
                  onPressed: () => onProduct(product),
                ),
              ),
          ],
        );
      },
    );
  }
}

