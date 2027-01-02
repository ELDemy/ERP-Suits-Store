import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/result.dart';
import '../../domain/usecases/get_other_branch_unit_counts_usecase.dart';
import '../../domain/usecases/get_variant_details_usecase.dart';
import 'product_details_state.dart';

class ProductDetailsCubit extends Cubit<ProductDetailsState> {
  ProductDetailsCubit({
    required this._getVariantDetails,
    required this._getOtherBranchUnitCounts,
  }) : super(const ProductDetailsLoadingState());

  final GetVariantDetailsUseCase _getVariantDetails;
  final GetOtherBranchUnitCountsUseCase _getOtherBranchUnitCounts;

  String? _orgId;
  String? _branchId;
  String? _variantId;

  Future<void> load({
    required String orgId,
    required String branchId,
    required String variantId,
  }) async {
    _orgId = orgId;
    _branchId = branchId;
    _variantId = variantId;
    emit(const ProductDetailsLoadingState());
    final result = await _getVariantDetails(
      orgId: orgId,
      branchId: branchId,
      variantId: variantId,
    );
    if (isClosed) return;

    switch (result) {
      case Success(data: final details) when details != null:
        emit(ProductDetailsLoadedState(details));
      case Success():
        emit(const ProductDetailsNotFoundState());
      case Failure(:final error):
        emit(ProductDetailsErrorState(error));
    }
  }

  Future<void> checkOtherBranches() async {
    final current = state;
    final orgId = _orgId;
    final branchId = _branchId;
    final variantId = _variantId;
    if (current is! ProductDetailsLoadedState ||
        orgId == null ||
        branchId == null ||
        variantId == null ||
        current.isCheckingOtherBranches) {
      return;
    }

    emit(
      current.copyWith(
        isCheckingOtherBranches: true,
        clearOtherBranchesError: true,
      ),
    );
    final result = await _getOtherBranchUnitCounts(
      orgId: orgId,
      branchId: branchId,
      variantId: variantId,
    );
    if (isClosed) return;

    switch (result) {
      case Success(data: final counts):
        emit(
          current.copyWith(
            otherBranchCounts: counts,
            isCheckingOtherBranches: false,
            clearOtherBranchesError: true,
          ),
        );
      case Failure(:final error):
        emit(
          current.copyWith(
            isCheckingOtherBranches: false,
            otherBranchesError: error,
          ),
        );
    }
  }
}
