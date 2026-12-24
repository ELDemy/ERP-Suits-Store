import 'package:flutter_bloc/flutter_bloc.dart';

import '../catalog/catalog_product.dart';

class CashierCubit extends Cubit<List<CatalogProduct>> {
  CashierCubit() : super(const []);

  void addProducts(Iterable<CatalogProduct> products) {
    final byCode = {for (final product in state) product.code: product};
    for (final product in products) {
      byCode[product.code] = product;
    }
    emit(List.unmodifiable(byCode.values));
  }

  void removeProduct(String code) =>
      emit(List.unmodifiable(state.where((product) => product.code != code)));
}
