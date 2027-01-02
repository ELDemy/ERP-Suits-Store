import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/errors/app_error.dart';
import 'package:suits_store/features/settings/presentation/errors/settings_error_mapper.dart';
import 'package:suits_store/l10n/generated/app_localizations.dart';

void main() {
  test('maps settings/sync errors to feature-specific AR and EN messages',
      () async {
    final ar = await AppLocalizations.delegate.load(const Locale('ar'));
    final en = await AppLocalizations.delegate.load(const Locale('en'));

    expect(
      const HttpStatusError(statusCode: 404).toSettingsSyncMessage(ar),
      ar.settingsSyncErrorEndpointInvalid,
    );
    expect(
      const HttpStatusError(statusCode: 404).toSettingsSyncMessage(ar),
      isNot(ar.errorNotFound),
    );
    expect(
      const HttpStatusError(statusCode: 401).toSettingsSyncMessage(en),
      en.settingsSyncErrorSessionExpired,
    );
    expect(
      const HttpStatusError(statusCode: 403).toSettingsSyncMessage(en),
      en.settingsSyncErrorForbidden,
    );
    expect(
      const HttpStatusError(statusCode: 409).toSettingsSyncMessage(en),
      en.settingsSyncErrorConflict,
    );
    expect(
      const HttpStatusError(statusCode: 503).toSettingsSyncMessage(en),
      en.settingsSyncErrorServerUnavailable,
    );
    expect(
      ValidationError.requiredField.toSettingsSyncMessage(en),
      en.settingsSyncErrorDeviceNameRequired,
    );
    expect(
      LocalError.syncNotProvisioned.toSettingsSyncMessage(en),
      en.settingsSyncErrorDeviceNotProvisioned,
    );
    expect(
      const DeviceRevokedError(deviceId: 'dev-1').toSettingsSyncMessage(en),
      en.settingsSyncErrorDeviceRevoked,
    );
    expect(
      const NoInternetError().toSettingsSyncMessage(en),
      en.settingsSyncErrorNoInternet,
    );
  });
}

