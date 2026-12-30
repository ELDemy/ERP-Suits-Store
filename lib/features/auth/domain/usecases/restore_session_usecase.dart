import '../../../../core/errors/result.dart';
import '../entities/auth_entities.dart';
import '../repositories/auth_repository.dart';

class RestoreSessionUseCase {
  const RestoreSessionUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSessionEntity?>> call() => _repository.restoreSession();
}

