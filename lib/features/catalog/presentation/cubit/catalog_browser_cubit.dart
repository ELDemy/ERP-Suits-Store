import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/usecases/list_categories_usecase.dart';
import '../../domain/usecases/list_variant_cards_usecase.dart';
import '../../domain/usecases/seed_starter_catalog_usecase.dart';
import 'catalog_browser_state.dart';

class CatalogBrowserCubit extends Cubit<CatalogBrowserState> {
  CatalogBrowserCubit({
    required this._listCategories,
    required this._listVariantCards,
    required this._seedStarterCatalog,
  }) : super(const CatalogBrowserLoadingState());

  final ListCategoriesUseCase _listCategories;
  final ListVariantCardsUseCase _listVariantCards;
  final SeedStarterCatalogUseCase _seedStarterCatalog;

  String? _orgId;
  String? _branchId;

  Future<void> load({
    required String orgId,
    required String branchId,
    bool showLoading = true,
  }) async {
    _orgId = orgId;
    _branchId = branchId;
    if (showLoading) {
      emit(const CatalogBrowserLoadingState());
    }

    final categoriesResult = await _listCategories(orgId);
    final cardsResult = await _listVariantCards(
      orgId: orgId,
      branchId: branchId,
    );
    if (isClosed) return;

    switch ((categoriesResult, cardsResult)) {
      case (Success(data: final categories), Success(data: final cards)):
        emit(
          CatalogBrowserLoadedState(
            categories: categories,
            cards: cards,
          ),
        );
      case (Failure(:final error), _):
        emit(CatalogBrowserErrorState(error));
      case (_, Failure(:final error)):
        emit(CatalogBrowserErrorState(error));
    }
  }

  Future<void> refresh() async {
    final orgId = _orgId;
    final branchId = _branchId;
    if (orgId == null || branchId == null) return;
    await load(orgId: orgId, branchId: branchId, showLoading: false);
  }

  Future<void> seedStarterCatalog(ActingContext actor) async {
    final current = state;
    if (current is CatalogBrowserLoadedState) {
      emit(
        current.copyWith(
          isSeeding: true,
          clearError: true,
          clearSeededCount: true,
        ),
      );
    }

    final result = await _seedStarterCatalog(actor);
    if (isClosed) return;

    switch (result) {
      case Success(data: final count):
        await load(
          orgId: actor.orgId,
          branchId: actor.branchId,
          showLoading: false,
        );
        if (!isClosed && state is CatalogBrowserLoadedState) {
          final loaded = state as CatalogBrowserLoadedState;
          emit(loaded.copyWith(seededUnitsCount: count, isSeeding: false));
        }
      case Failure(:final error):
        if (current is CatalogBrowserLoadedState) {
          emit(current.copyWith(isSeeding: false, error: error));
        } else {
          emit(CatalogBrowserErrorState(error));
        }
    }
  }
}

