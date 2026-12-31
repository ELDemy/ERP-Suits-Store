import '../../../../core/errors/result.dart';
import '../entities/auth_entities.dart';
import '../params/auth_params.dart';

abstract interface class AuthRepository {
  bool get isRemoteConfigured;

  Future<Result<AuthSessionEntity?>> restoreSession();

  Future<Result<AuthSessionEntity>> signInWithEmail(EmailSignInParams params);

  Future<Result<AuthSessionEntity>> signInWithUsername(
    UsernameSignInParams params,
  );

  Future<Result<void>> signOut();
}
