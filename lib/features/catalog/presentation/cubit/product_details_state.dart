import '../../../../core/errors/app_error.dart';
import '../../domain/entities/catalog_entities.dart';

sealed class ProductDetailsState {
  const ProductDetailsState();
}

final class ProductDetailsLoadingState extends ProductDetailsState {
  const ProductDetailsLoadingState();
}

final class ProductDetailsLoadedState extends ProductDetailsState {
  const ProductDetailsLoadedState(
    this.details, {
    this.otherBranchCounts,
    this.isCheckingOtherBranches = false,
    this.otherBranchesError,
  });

  final CatalogVariantDetailsEntity details;
  final List<BranchUnitCountEntity>? otherBranchCounts;
  final bool isCheckingOtherBranches;
  final AppError? otherBranchesError;

  ProductDetailsLoadedState copyWith({
    CatalogVariantDetailsEntity? details,
    List<BranchUnitCountEntity>? otherBranchCounts,
    bool? isCheckingOtherBranches,
    AppError? otherBranchesError,
    bool clearOtherBranchesError = false,
  }) =>
      ProductDetailsLoadedState(
        details ?? this.details,
        otherBranchCounts: otherBranchCounts ?? this.otherBranchCounts,
        isCheckingOtherBranches:
            isCheckingOtherBranches ?? this.isCheckingOtherBranches,
        otherBranchesError: clearOtherBranchesError
            ? null
            : (otherBranchesError ?? this.otherBranchesError),
      );
}

final class ProductDetailsNotFoundState extends ProductDetailsState {
  const ProductDetailsNotFoundState();
}

final class ProductDetailsErrorState extends ProductDetailsState {
  const ProductDetailsErrorState(this.error);

  final AppError error;
}
