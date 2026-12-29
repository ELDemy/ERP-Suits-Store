import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/page_content.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../catalog/catalog_product.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final CatalogProduct product;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rental = product.rentalPrice;
    final rows = <String, String>{
      l10n.code: product.code,
      l10n.category: product.category.label(l10n),
      l10n.size: product.sizeLabel(l10n),
      l10n.color: product.color(l10n),
      l10n.salePrice: '${formatAmount(product.salePrice)} ${l10n.currency}',
      if (rental != null)
        l10n.rentalPrice: '${formatAmount(rental)} ${l10n.currency}',
    };
    final image = ClipRRect(
      borderRadius: panelRadius,
      child: Image.asset(
        product.photoAsset,
        frameBuilder: shimmerFrame,
        fit: BoxFit.contain,
        semanticLabel: product.name(l10n),
      ),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.productDetails,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        for (final row in rows.entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(child: Text(row.key)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    row.value,
                    textDirection: row.key == l10n.code
                        ? TextDirection.ltr
                        : null,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
    return PageContent(
      title: product.name(l10n),
      loadingLayout: LoadingLayout.details,
      compactBack: BackButton(
        onPressed: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.home),
      ),
      actions: [
        if (MediaQuery.sizeOf(context).width >= compactWidth)
          OutlinedButton(
            onPressed: () =>
                context.canPop() ? context.pop() : context.go(AppRoutes.home),
            child: SelectionContainer.disabled(
              child: Text(l10n.backToProducts),
            ),
          ),
      ],
      children: [
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: LayoutBuilder(
              builder: (context, constraints) => constraints.maxWidth < 550
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [image, const SizedBox(height: 14), details],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: image),
                        const SizedBox(width: 20),
                        Expanded(child: details),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
