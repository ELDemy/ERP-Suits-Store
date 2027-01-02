import '../../../../core/errors/app_error.dart';
import '../../domain/entities/catalog_entities.dart';

sealed class CatalogBrowserState {
  const CatalogBrowserState();
}

final class CatalogBrowserLoadingState extends CatalogBrowserState {
  const CatalogBrowserLoadingState();
}

final class CatalogBrowserLoadedState extends CatalogBrowserState {
  const CatalogBrowserLoadedState({
    required this.categories,
    required this.cards,
    this.isSeeding = false,
    this.seededUnitsCount,
    this.error,
  });

  final List<ProductCategoryEntity> categories;
  final List<CatalogVariantCardEntity> cards;
  final bool isSeeding;
  final int? seededUnitsCount;
  final AppError? error;

  CatalogBrowserLoadedState copyWith({
    List<ProductCategoryEntity>? categories,
    List<CatalogVariantCardEntity>? cards,
    bool? isSeeding,
    int? seededUnitsCount,
    bool clearSeededCount = false,
    AppError? error,
    bool clearError = false,
  }) =>
      CatalogBrowserLoadedState(
        categories: categories ?? this.categories,
        cards: cards ?? this.cards,
        isSeeding: isSeeding ?? this.isSeeding,
        seededUnitsCount: clearSeededCount
            ? null
            : (seededUnitsCount ?? this.seededUnitsCount),
        error: clearError ? null : (error ?? this.error),
      );
}

final class CatalogBrowserErrorState extends CatalogBrowserState {
  const CatalogBrowserErrorState(this.error);

  final AppError error;
}

