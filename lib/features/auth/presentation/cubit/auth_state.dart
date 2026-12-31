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
    this.error,
  });

  final AuthSessionEntity session;
  final AppError? error;
}
