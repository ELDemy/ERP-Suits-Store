import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/result.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/params/auth_params.dart';
import '../../domain/usecases/restore_session_usecase.dart';
import '../../domain/usecases/sign_in_with_email_usecase.dart';
import '../../domain/usecases/sign_in_with_username_usecase.dart';
import '../../domain/usecases/sign_out_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required this._restoreSession,
    required this._signInWithEmail,
    required this._signInWithUsername,
    required this._signOut,
  }) : super(const AuthInitialState());

  final RestoreSessionUseCase _restoreSession;
  final SignInWithEmailUseCase _signInWithEmail;
  final SignInWithUsernameUseCase _signInWithUsername;
  final SignOutUseCase _signOut;

  AuthSessionEntity? get currentSession => switch (state) {
        AuthAuthenticatedState(:final session) => session,
        AuthLoadingState(:final session) => session,
        _ => null,
      };

  Future<void> restoreSession() async {
    emit(const AuthLoadingState());
    final result = await _restoreSession();
    switch (result) {
      case Success(:final data):
        if (data == null) {
          emit(const AuthUnauthenticatedState());
        } else {
          emit(AuthAuthenticatedState(session: data));
        }
      case Failure(:final error):
        emit(AuthUnauthenticatedState(error: error));
    }
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    emit(AuthLoadingState(session: currentSession));
    final result = await _signInWithEmail(
      EmailSignInParams(email: email, password: password),
    );
    return switch (result) {
      Success(:final data) => () {
          emit(AuthAuthenticatedState(session: data));
          return true;
        }(),
      Failure(:final error) => () {
          emit(AuthUnauthenticatedState(error: error));
          return false;
        }(),
    };
  }

  Future<bool> signInWithUsername({
    required String username,
    required String password,
  }) async {
    emit(AuthLoadingState(session: currentSession));
    final result = await _signInWithUsername(
      UsernameSignInParams(username: username, password: password),
    );
    return switch (result) {
      Success(:final data) => () {
          emit(AuthAuthenticatedState(session: data));
          return true;
        }(),
      Failure(:final error) => () {
          emit(AuthUnauthenticatedState(error: error));
          return false;
        }(),
    };
  }

  Future<void> signOut() async {
    emit(AuthLoadingState(session: currentSession));
    await _signOut();
    emit(const AuthUnauthenticatedState());
  }
}
