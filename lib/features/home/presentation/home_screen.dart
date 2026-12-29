import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';

import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/demo_catalog.dart';
import '../../catalog/presentation/catalog_browser.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => CatalogBrowser(
    title: AppLocalizations.of(context)!.products,
    products: demoCatalog,
    onProduct: (product) => context.pushNamed(
      AppRoutes.productName,
      pathParameters: {AppRoutes.productCodeParam: product.code},
    ),
  );
}
