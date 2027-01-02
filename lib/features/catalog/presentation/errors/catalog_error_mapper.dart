import '../../../../core/errors/app_error.dart';
import '../../../../l10n/generated/app_localizations.dart';

extension CatalogErrorMapper on AppError {
  /// Maps catalog/inventory errors to localized, context-specific copy.
  String toCatalogMessage(AppLocalizations l10n) => switch (this) {
        DuplicateColorError(:final name) =>
          l10n.catalogErrorDuplicateColor(name),
        DuplicateBarcodeError(:final barcode) =>
          l10n.catalogErrorDuplicateBarcode(barcode),
        NotFoundError() => l10n.catalogErrorNotFound,
        ValidationError.requiredField => l10n.catalogErrorRequiredField,
        LocalError.syncNotProvisioned => l10n.catalogErrorDeviceNotProvisioned,
        LocalError.databaseFull => l10n.catalogErrorStorageFull,
        NoInternetError() ||
        RequestTimeoutError() ||
        HttpStatusError() =>
          l10n.catalogErrorOtherBranchesOffline,
        LocalError.databaseConstraint ||
        LocalError.databaseCorrupt ||
        LocalError.databaseIo ||
        LocalError.databaseError =>
          l10n.catalogErrorDatabase,
        _ => l10n.catalogErrorGeneric,
      };
}

