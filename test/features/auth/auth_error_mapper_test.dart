import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/errors/app_error.dart';
import 'package:suits_store/features/auth/presentation/errors/auth_error_mapper.dart';
import 'package:suits_store/l10n/generated/app_localizations.dart';

void main() {
  test('maps auth errors to auth-specific AR and EN messages', () async {
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    // 404 on auth must explain invalid endpoint, never generic "item not found".
    const endpointError = HttpStatusError(
      statusCode: 404,
      serverMessage: 'PGRST125: Invalid path specified in request URL',
    );
    expect(endpointError.toAuthMessage(ar), ar.authErrorServerEndpointInvalid);
    expect(endpointError.toAuthMessage(en), en.authErrorServerEndpointInvalid);
    expect(endpointError.toAuthMessage(ar), isNot(ar.errorNotFound));
    expect(endpointError.toAuthMessage(en), isNot(en.errorNotFound));

    // Missing username-login Edge Function gets its own clear message.
    expect(
      const UsernameLoginUnavailableError().toAuthMessage(ar),
      ar.authErrorUsernameServiceUnavailable,
    );
    expect(
      const UsernameLoginUnavailableError().toAuthMessage(en),
      en.authErrorUsernameServiceUnavailable,
    );

    // Other auth failures return auth-scoped copy.
    expect(
      const InvalidCredentialsError().toAuthMessage(en),
      en.authErrorInvalidCredentials,
    );
    expect(
      ValidationError.requiredField.toAuthMessage(en),
      en.authErrorMissingCredentials,
    );
    expect(
      const HttpStatusError(statusCode: 403).toAuthMessage(en),
      en.authErrorAccessDenied,
    );
    expect(
      const HttpStatusError(statusCode: 503).toAuthMessage(en),
      en.authErrorServerUnavailable,
    );
    expect(
      const NoInternetError().toAuthMessage(en),
      en.authErrorNoInternet,
    );
    expect(
      const AuthLockedError(retryAfterSeconds: 30).toAuthMessage(en),
      contains('30'),
    );
  });
}

