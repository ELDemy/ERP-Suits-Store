import '../../../../core/errors/app_error.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Settings/sync-scoped error mapper translating typed [AppError] values into
/// clear localized copy for device registration and manual synchronization.
extension SettingsSyncErrorMessageX on AppError {
  String toSettingsSyncMessage(AppLocalizations l10n) => switch (this) {
        SyncNotConfiguredError() => l10n.settingsSyncErrorNotConfigured,
        DeviceRevokedError() => l10n.settingsSyncErrorDeviceRevoked,
        NoInternetError() => l10n.settingsSyncErrorNoInternet,
        RequestTimeoutError() => l10n.settingsSyncErrorTimeout,
        ValidationError.requiredField =>
          l10n.settingsSyncErrorDeviceNameRequired,
        HttpStatusError(:final statusCode) => switch (statusCode) {
            401 => l10n.settingsSyncErrorSessionExpired,
            403 => l10n.settingsSyncErrorForbidden,
            404 => l10n.settingsSyncErrorEndpointInvalid,
            408 => l10n.settingsSyncErrorTimeout,
            409 => l10n.settingsSyncErrorConflict,
            >= 500 => l10n.settingsSyncErrorServerUnavailable,
            _ => l10n.settingsSyncErrorFailed,
          },
        LocalError.syncNotProvisioned =>
          l10n.settingsSyncErrorDeviceNotProvisioned,
        LocalError.databaseFull => l10n.settingsSyncErrorStorageFull,
        LocalError.databaseCorrupt => l10n.settingsSyncErrorLocalDbCorrupt,
        LocalError.databaseIo => l10n.settingsSyncErrorLocalStorageIo,
        LocalError.databaseConstraint => l10n.settingsSyncErrorLocalConstraint,
        _ => l10n.settingsSyncErrorFailed,
      };
}

