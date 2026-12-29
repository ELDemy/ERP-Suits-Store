import 'package:material_ui/material_ui.dart';

import '../../../../l10n/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/app_theme.dart';
import '../../catalog_product.dart';

class ProductCardDetails extends StatelessWidget {
  const ProductCardDetails({
    super.key,
    required this.product,
    required this.gold,
  });

  final CatalogProduct product;
  final Color gold;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final rental = product.rentalPrice;

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name(l10n),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.size} ${product.sizeLabel(l10n)} · ${product.color(l10n)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.subdued,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${formatAmount(product.salePrice)} ${l10n.currency}',
            style: theme.textTheme.titleMedium?.copyWith(
              color: gold,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          // Reserve the rental line on sale-only cards.
          Visibility(
            visible: rental != null,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: Text(
              rental == null
                  ? ''
                  : '${l10n.rent} ${formatAmount(rental)} ${l10n.currency}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.subdued,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

