import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../catalog/demo_catalog.dart';
import '../../catalog/presentation/catalog_browser.dart';
import 'cubit/cashier_cubit.dart';

class ProductPickerScreen extends StatefulWidget {
  const ProductPickerScreen({super.key});

  @override
  State<ProductPickerScreen> createState() => _ProductPickerScreenState();
}

class _ProductPickerScreenState extends State<ProductPickerScreen> {
  final _selection = <String>{};

  void _close() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.cashier);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CatalogBrowser(
      title: l10n.pickProducts,
      onBack: _close,
      products: demoCatalog,
      selectedCodes: _selection,
      onProduct: (product) => setState(() {
        if (!_selection.remove(product.code)) _selection.add(product.code);
      }),
      actions: [
        if (MediaQuery.sizeOf(context).width >= compactWidth)
          OutlinedButton(
            onPressed: _close,
            child: SelectionContainer.disabled(child: Text(l10n.backToCashier)),
          ),
        Text(l10n.selectedCount(_selection.length.toString())),
        FilledButton(
          onPressed: _selection.isEmpty
              ? null
              : () {
                  context.read<CashierCubit>().addProducts(
                    demoCatalog.where(
                      (product) => _selection.contains(product.code),
                    ),
                  );
                  _close();
                },
          child: SelectionContainer.disabled(child: Text(l10n.addToCashier)),
        ),
      ],
    );
  }
}
