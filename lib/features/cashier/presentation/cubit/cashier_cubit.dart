import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../catalog/catalog_product.dart';
import 'cashier_state.dart';

class CashierCubit extends Cubit<CashierState> {
  CashierCubit() : super(const CashierLoadedState());

  List<CatalogProduct> get _currentProducts => switch (state) {
    CashierLoadedState(:final products) => products,
    _ => const [],
  };

  void addProducts(Iterable<CatalogProduct> products) {
    final byCode = {
      for (final product in _currentProducts) product.code: product,
    };
    for (final product in products) {
      byCode[product.code] = product;
    }
    emit(CashierLoadedState(products: List.unmodifiable(byCode.values)));
  }

  void removeProduct(String code) => emit(
    CashierLoadedState(
      products: List.unmodifiable(
        _currentProducts.where((product) => product.code != code),
      ),
    ),
  );
}
