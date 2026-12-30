import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/config/app_config.dart';
import '../../../app/router/app_routes.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/errors/error_mapper.dart';
import 'components/login_form_card.dart';
import 'components/set_pin_dialog.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({
    super.key,
    required this.config,
    this.returnOnSuccess = false,
  });

  final AppConfig config;
  final bool returnOnSuccess;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous is! AuthAuthenticatedState &&
          current is AuthAuthenticatedState,
      listener: (context, state) async {
        if (state is! AuthAuthenticatedState) return;
        if (state.justSignedInViaCloud && !state.session.employee.hasLocalPin) {
          context.read<AuthCubit>().acknowledgePostSignInPrompt();
          await SetPinDialog.show(context);
          if (!context.mounted) return;
        }
        if (returnOnSuccess && context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.home);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoadingState;
        final error = switch (state) {
          AuthUnauthenticatedState(:final error) => error,
          AuthAuthenticatedState(:final error) => error,
          _ => null,
        };
        return Scaffold(
          appBar: returnOnSuccess ? AppBar(title: Text(l10n.signIn)) : null,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: LoginFormCard(
                    brandName: config.brandName,
                    logoAsset: config.logoAsset,
                    isLoading: isLoading,
                    errorMessage: error?.toMessage(l10n),
                    onEmailSubmit: (email, password) => context
                        .read<AuthCubit>()
                        .signInWithEmail(email: email, password: password),
                    onUsernamePasswordSubmit: (username, password) => context
                        .read<AuthCubit>()
                        .signInWithUsername(
                          username: username,
                          password: password,
                        ),
                    onUsernamePinSubmit: (username, pin) => context
                        .read<AuthCubit>()
                        .unlockWithPin(username: username, pin: pin),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

