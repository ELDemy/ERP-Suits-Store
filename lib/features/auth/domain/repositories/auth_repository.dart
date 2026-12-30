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

  /// Verifies the local salted PBKDF2 PIN hash and, when online with a stored
  /// session, attempts a silent Supabase token refresh.
  Future<Result<AuthSessionEntity>> unlockWithPin(PinUnlockParams params);

  Future<Result<void>> setPin(SetPinParams params);

  Future<Result<void>> signOut();
}

