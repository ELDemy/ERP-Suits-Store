import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/page_content.dart';
import '../../catalog/catalog_product.dart';
import '../cashier_cubit.dart';

class CashierScreen extends StatelessWidget {
  const CashierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<CashierCubit, List<CatalogProduct>>(
      builder: (context, products) {
        final total = products.fold(
          0,
          (sum, product) => sum + product.salePrice,
        );
        return PageContent(
          title: l10n.cashier,
          actions: [
            FilledButton(
              onPressed: () => context.push('/cashier/products'),
              child: SelectionContainer.disabled(
                child: Text(l10n.pickProducts),
              ),
            ),
          ],
          children: [
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  if (products.isEmpty) ListTile(title: Text(l10n.emptyCart)),
                  for (final p in products)
                    ListTile(
                      title: Text(p.name(l10n)),
                      subtitle: Text(
                        '${formatAmount(p.salePrice)} ${l10n.currency}',
                      ),
                      trailing: TextButton(
                        onPressed: () =>
                            context.read<CashierCubit>().removeProduct(p.code),
                        child: SelectionContainer.disabled(
                          child: Text(l10n.remove),
                        ),
                      ),
                    ),
                  if (products.isNotEmpty)
                    ListTile(
                      title: Text(l10n.total),
                      subtitle: Text('${formatAmount(total)} ${l10n.currency}'),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
