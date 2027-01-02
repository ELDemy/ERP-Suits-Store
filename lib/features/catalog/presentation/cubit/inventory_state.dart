import '../../../../core/errors/app_error.dart';
import '../../domain/entities/catalog_entities.dart';

sealed class InventoryState {
  const InventoryState();
}

final class InventoryLoadingState extends InventoryState {
  const InventoryLoadingState();
}

final class InventoryLoadedState extends InventoryState {
  const InventoryLoadedState({
    required this.categories,
    required this.colors,
    required this.cards,
    this.isBusy = false,
    this.error,
    this.messageCode,
  });

  final List<ProductCategoryEntity> categories;
  final List<ProductColorEntity> colors;
  final List<CatalogVariantCardEntity> cards;
  final bool isBusy;
  final AppError? error;
  final String? messageCode;

  InventoryLoadedState copyWith({
    List<ProductCategoryEntity>? categories,
    List<ProductColorEntity>? colors,
    List<CatalogVariantCardEntity>? cards,
    bool? isBusy,
    AppError? error,
    bool clearError = false,
    String? messageCode,
    bool clearMessage = false,
  }) =>
      InventoryLoadedState(
        categories: categories ?? this.categories,
        colors: colors ?? this.colors,
        cards: cards ?? this.cards,
        isBusy: isBusy ?? this.isBusy,
        error: clearError ? null : (error ?? this.error),
        messageCode: clearMessage ? null : (messageCode ?? this.messageCode),
      );
}

final class InventoryErrorState extends InventoryState {
  const InventoryErrorState(this.error);

  final AppError error;
}

