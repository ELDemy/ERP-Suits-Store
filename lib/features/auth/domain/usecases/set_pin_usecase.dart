import '../../../../core/errors/result.dart';
import '../params/auth_params.dart';
import '../repositories/auth_repository.dart';

class SetPinUseCase {
  const SetPinUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<void>> call(SetPinParams params) => _repository.setPin(params);
}

