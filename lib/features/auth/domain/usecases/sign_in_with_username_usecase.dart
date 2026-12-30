import '../../../../core/errors/result.dart';
import '../entities/auth_entities.dart';
import '../params/auth_params.dart';
import '../repositories/auth_repository.dart';

class SignInWithUsernameUseCase {
  const SignInWithUsernameUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSessionEntity>> call(UsernameSignInParams params) =>
      _repository.signInWithUsername(params);
}

