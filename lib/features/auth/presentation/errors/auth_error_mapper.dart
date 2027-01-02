import '../../../../core/errors/app_error.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Auth-scoped error mapper translating typed [AppError] values into clear,
/// localized sign-in messages instead of generic cross-screen errors.
extension AuthErrorMessageX on AppError {
  String toAuthMessage(AppLocalizations l10n) => switch (this) {
        InvalidCredentialsError() => l10n.authErrorInvalidCredentials,
        EmployeeNotLinkedError() => l10n.authErrorEmployeeNotLinked,
        OfflineLoginNotAvailableError() =>
          l10n.authErrorOfflineLoginNotAvailable,
        AuthLockedError(:final retryAfterSeconds) =>
          l10n.authErrorLocked(retryAfterSeconds),
        UsernameLoginUnavailableError() =>
          l10n.authErrorUsernameServiceUnavailable,
        ValidationError.requiredField => l10n.authErrorMissingCredentials,
        ValidationError.invalidInput => l10n.authErrorInvalidCredentials,
        NoInternetError() => l10n.authErrorNoInternet,
        RequestTimeoutError() => l10n.authErrorTimeout,
        DeviceRevokedError() => l10n.authErrorDeviceRevoked,
        SyncNotConfiguredError() => l10n.authErrorServiceNotConfigured,
        HttpStatusError(:final statusCode) => switch (statusCode) {
            401 => l10n.authErrorInvalidCredentials,
            403 => l10n.authErrorAccessDenied,
            404 => l10n.authErrorServerEndpointInvalid,
            408 => l10n.authErrorTimeout,
            >= 500 => l10n.authErrorServerUnavailable,
            _ => l10n.authErrorSignInFailed,
          },
        _ => l10n.authErrorSignInFailed,
      };
}

