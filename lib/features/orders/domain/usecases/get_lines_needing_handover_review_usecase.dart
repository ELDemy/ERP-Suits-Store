import '../../../../core/errors/result.dart';
import '../entities/order_entities.dart';
import '../repositories/order_repository.dart';

class GetLinesNeedingHandoverReviewUseCase {
  const GetLinesNeedingHandoverReviewUseCase(this._repository);
  final OrderRepository _repository;

  Future<Result<List<OrderLineEntity>>> call(String orgId) =>
      _repository.getLinesNeedingHandoverReview(orgId);
}

