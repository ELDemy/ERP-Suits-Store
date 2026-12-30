import '../../../../core/errors/result.dart';
import '../entities/auth_entities.dart';
import '../params/auth_params.dart';
import '../repositories/auth_repository.dart';

class UnlockWithPinUseCase {
  const UnlockWithPinUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSessionEntity>> call(PinUnlockParams params) =>
      _repository.unlockWithPin(params);
}

