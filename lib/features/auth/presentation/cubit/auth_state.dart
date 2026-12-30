import '../../../../core/errors/app_error.dart';
import '../../domain/entities/auth_entities.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthInitialState extends AuthState {
  const AuthInitialState();
}

final class AuthLoadingState extends AuthState {
  const AuthLoadingState({this.session});

  final AuthSessionEntity? session;
}

final class AuthUnauthenticatedState extends AuthState {
  const AuthUnauthenticatedState({this.error});

  final AppError? error;
}

final class AuthAuthenticatedState extends AuthState {
  const AuthAuthenticatedState({
    required this.session,
    this.justSignedInViaCloud = false,
    this.pinUpdated = false,
    this.error,
  });

  final AuthSessionEntity session;

  /// Triggers an optional "Set offline PIN" prompt right after cloud login when
  /// the employee does not yet have a PIN on this device.
  final bool justSignedInViaCloud;
  final bool pinUpdated;
  final AppError? error;
}

