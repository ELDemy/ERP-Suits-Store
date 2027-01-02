import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/domain/erp_enums.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/params/catalog_params.dart';
import '../../domain/usecases/archive_product_usecase.dart';
import '../../domain/usecases/archive_variant_usecase.dart';
import '../../domain/usecases/change_unit_status_usecase.dart';
import '../../domain/usecases/create_category_usecase.dart';
import '../../domain/usecases/create_color_usecase.dart';
import '../../domain/usecases/create_physical_unit_usecase.dart';
import '../../domain/usecases/create_product_usecase.dart';
import '../../domain/usecases/create_variant_usecase.dart';
import '../../domain/usecases/get_unit_movements_usecase.dart';
import '../../domain/usecases/get_variant_details_usecase.dart';
import '../../domain/usecases/list_categories_usecase.dart';
import '../../domain/usecases/list_colors_usecase.dart';
import '../../domain/usecases/list_variant_cards_usecase.dart';
import '../../domain/usecases/update_product_usecase.dart';
import '../../domain/usecases/update_variant_usecase.dart';
import 'inventory_state.dart';

class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit({
    required this._listCategories,
    required this._listColors,
    required this._listVariantCards,
    required this._getVariantDetails,
    required this._createCategory,
    required this._createColor,
    required this._createProduct,
    required this._updateProduct,
    required this._archiveProduct,
    required this._createVariant,
    required this._updateVariant,
    required this._archiveVariant,
    required this._createPhysicalUnit,
    required this._changeUnitStatus,
    required this._getUnitMovements,
  }) : super(const InventoryLoadingState());

  final ListCategoriesUseCase _listCategories;
  final ListColorsUseCase _listColors;
  final ListVariantCardsUseCase _listVariantCards;
  final GetVariantDetailsUseCase _getVariantDetails;
  final CreateCategoryUseCase _createCategory;
  final CreateColorUseCase _createColor;
  final CreateProductUseCase _createProduct;
  final UpdateProductUseCase _updateProduct;
  final ArchiveProductUseCase _archiveProduct;
  final CreateVariantUseCase _createVariant;
  final UpdateVariantUseCase _updateVariant;
  final ArchiveVariantUseCase _archiveVariant;
  final CreatePhysicalUnitUseCase _createPhysicalUnit;
  final ChangeUnitStatusUseCase _changeUnitStatus;
  final GetUnitMovementsUseCase _getUnitMovements;

  String? _orgId;
  String? _branchId;

  Future<void> load({
    required String orgId,
    required String branchId,
    bool showLoading = true,
  }) async {
    _orgId = orgId;
    _branchId = branchId;
    if (showLoading) emit(const InventoryLoadingState());

    final catRes = await _listCategories(orgId);
    final colRes = await _listColors(orgId);
    final cardRes = await _listVariantCards(orgId: orgId, branchId: branchId);
    if (isClosed) return;

    switch ((catRes, colRes, cardRes)) {
      case (
          Success(data: final categories),
          Success(data: final colors),
          Success(data: final cards),
        ):
        emit(
          InventoryLoadedState(
            categories: categories,
            colors: colors,
            cards: cards,
          ),
        );
      case (Failure(:final error), _, _):
        emit(InventoryErrorState(error));
      case (_, Failure(:final error), _):
        emit(InventoryErrorState(error));
      case (_, _, Failure(:final error)):
        emit(InventoryErrorState(error));
    }
  }

  Future<void> refresh() async {
    final orgId = _orgId;
    final branchId = _branchId;
    if (orgId == null || branchId == null) return;
    await load(orgId: orgId, branchId: branchId, showLoading: false);
  }

  Future<Result<ProductColorEntity>> createColor(
    ActingContext actor,
    CreateColorParams params,
  ) async {
    final res = await _createColor(actor, params);
    if (res is Success<ProductColorEntity>) {
      await refresh();
    }
    return res;
  }

  Future<Result<ProductCategoryEntity>> createCategory(
    ActingContext actor,
    CreateCategoryParams params,
  ) async {
    final res = await _createCategory(actor, params);
    if (res is Success<ProductCategoryEntity>) {
      await refresh();
    }
    return res;
  }

  Future<Result<ProductVariantEntity>> createProductWithVariant({
    required ActingContext actor,
    required CreateProductParams productParams,
    required String color,
    required String size,
    String? sku,
    int? lowStockThreshold,
  }) async {
    final prodRes = await _createProduct(actor, productParams);
    if (prodRes case Failure(:final error)) return Failure(error);
    final product = (prodRes as Success<ProductEntity>).data;

    final varRes = await _createVariant(
      actor,
      CreateVariantParams(
        productId: product.id,
        color: color,
        size: size,
        sku: sku,
        lowStockThreshold: lowStockThreshold,
      ),
    );
    if (varRes is Success<ProductVariantEntity>) {
      await refresh();
    }
    return varRes;
  }

  Future<Result<void>> updateProduct(
    ActingContext actor,
    UpdateProductParams params,
  ) async {
    final res = await _updateProduct(actor, params);
    if (res is Success<void>) await refresh();
    return res;
  }

  Future<Result<void>> archiveProduct(
    ActingContext actor,
    String productId,
  ) async {
    final res = await _archiveProduct(actor: actor, productId: productId);
    if (res is Success<void>) await refresh();
    return res;
  }

  Future<Result<ProductVariantEntity>> createVariant(
    ActingContext actor,
    CreateVariantParams params,
  ) async {
    final res = await _createVariant(actor, params);
    if (res is Success<ProductVariantEntity>) await refresh();
    return res;
  }

  Future<Result<void>> updateVariant(
    ActingContext actor,
    UpdateVariantParams params,
  ) async {
    final res = await _updateVariant(actor, params);
    if (res is Success<void>) await refresh();
    return res;
  }

  Future<Result<void>> archiveVariant(
    ActingContext actor,
    String variantId,
  ) async {
    final res = await _archiveVariant(actor: actor, variantId: variantId);
    if (res is Success<void>) await refresh();
    return res;
  }

  Future<Result<CatalogVariantDetailsEntity?>> loadVariantDetails({
    required String orgId,
    required String branchId,
    required String variantId,
  }) =>
      _getVariantDetails(
        orgId: orgId,
        branchId: branchId,
        variantId: variantId,
      );

  Future<Result<int>> addUnitsBatch({
    required ActingContext actor,
    required String variantId,
    required String categoryPrefix,
    required String variantCode,
    int autoCount = 0,
    List<String> manualBarcodes = const [],
  }) async {
    var added = 0;
    for (final raw in manualBarcodes) {
      final code = raw.trim();
      if (code.isEmpty) continue;
      final res = await _createPhysicalUnit(
        actor,
        CreatePhysicalUnitParams(
          variantId: variantId,
          branchNum: 0,
          manualBarcode: code,
        ),
      );
      if (res case Failure(:final error)) {
        if (added > 0) await refresh();
        return Failure(error);
      }
      added++;
    }
    for (var i = 0; i < autoCount; i++) {
      final res = await _createPhysicalUnit(
        actor,
        CreatePhysicalUnitParams(
          variantId: variantId,
          branchNum: 0,
          autoCategoryPrefix: categoryPrefix,
          autoVariantCode: variantCode,
        ),
      );
      if (res case Failure(:final error)) {
        if (added > 0) await refresh();
        return Failure(error);
      }
      added++;
    }
    await refresh();
    return Success(added);
  }

  Future<Result<void>> changeUnitStatus(
    ActingContext actor, {
    required String physicalUnitId,
    required PhysicalUnitStatus newStatus,
    required StockMovementReason reason,
    String? note,
  }) async {
    final res = await _changeUnitStatus(
      actor,
      ChangeUnitStatusParams(
        physicalUnitId: physicalUnitId,
        newStatus: newStatus,
        reason: reason,
        note: note,
      ),
    );
    if (res is Success<void>) await refresh();
    return res;
  }

  Future<Result<List<StockMovementEntity>>> getUnitMovements({
    required String orgId,
    required String unitId,
  }) =>
      _getUnitMovements(orgId: orgId, unitId: unitId);
}

