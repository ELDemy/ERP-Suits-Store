import '../../../catalog/catalog_product.dart';

sealed class CashierState {
  const CashierState();
}

final class CashierInitialState extends CashierState {
  const CashierInitialState();
}

final class CashierLoadingState extends CashierState {
  const CashierLoadingState();
}

final class CashierLoadedState extends CashierState {
  const CashierLoadedState({this.products = const []});

  final List<CatalogProduct> products;

  int get total => products.fold(0, (sum, product) => sum + product.salePrice);
}

final class CashierErrorState extends CashierState {
  const CashierErrorState(this.message);

  final String message;
}
