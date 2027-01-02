import '../../core/errors/app_error.dart';
import '../../l10n/formatters.dart';
import '../../l10n/generated/app_localizations.dart';

/// Presentation-layer mapper translating typed [AppError] values into localized
/// Arabic or English user-facing messages (exhaustive switch).
extension AppErrorMessageX on AppError {
  String toMessage(AppLocalizations l10n) => switch (this) {
        // Business errors
        NotFoundError() => l10n.errorNotFound,
        DuplicateBarcodeError(:final barcode) =>
          l10n.errorDuplicateBarcode(barcode),
        DuplicateColorError(:final name) =>
          l10n.catalogErrorDuplicateColor(name),
        RentalOverlapError(:final blockedFrom, :final blockedTo) =>
          l10n.errorRentalOverlap(blockedFrom, blockedTo),
        HandoverGateError(:final orderBalance) =>
          l10n.errorHandoverGate(
            formatEgpFromPiasters(orderBalance < 0 ? 0 : orderBalance),
          ),
        InvalidStateError() => l10n.errorInvalidState,

        // Remote errors
        NoInternetError() => l10n.errorNoInternet,
        RequestTimeoutError() => l10n.errorTimeout,
        SerializationError() => l10n.errorGeneric,
        HttpStatusError(:final statusCode) => switch (statusCode) {
            401 => l10n.errorUnauthorized,
            403 => l10n.errorForbidden,
            404 => l10n.errorNotFound,
            408 => l10n.errorTimeout,
            409 => l10n.errorConflict,
            _ => l10n.errorGeneric,
          },
        DeviceRevokedError() => l10n.errorDeviceRevoked,
        InvalidCredentialsError() => l10n.errorInvalidCredentials,
        EmployeeNotLinkedError() => l10n.errorEmployeeNotLinked,
        OfflineLoginNotAvailableError() => l10n.errorOfflineLoginNotAvailable,
        UsernameLoginUnavailableError() => l10n.errorUsernameLoginUnavailable,
        AuthLockedError(:final retryAfterSeconds) =>
          l10n.errorAuthLocked(retryAfterSeconds),
        SyncNotConfiguredError() => l10n.errorSyncNotConfigured,

        // Validation errors
        ValidationError.requiredField => l10n.fieldRequired,
        ValidationError.invalidPhoneNumber => l10n.invalidPhoneNumber,
        ValidationError.invalidAmount => l10n.errorInvalidAmount,
        ValidationError.invalidDiscount => l10n.errorInvalidDiscount,
        ValidationError.invalidInput => l10n.errorInvalidInput,

        // Local errors
        LocalError.media => l10n.errorMedia,
        LocalError.databaseConstraint => l10n.errorDatabaseConstraint,
        LocalError.databaseFull => l10n.errorDatabaseFull,
        LocalError.databaseCorrupt => l10n.errorDatabaseCorrupt,
        LocalError.databaseIo => l10n.errorDatabaseIo,
        LocalError.databaseError => l10n.errorGeneric,
        LocalError.syncNotProvisioned => l10n.errorSyncNotProvisioned,
        LocalError.unknown => l10n.errorGeneric,
      };
}

