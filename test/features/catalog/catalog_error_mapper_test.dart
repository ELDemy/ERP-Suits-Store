import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/errors/app_error.dart';
import 'package:suits_store/features/catalog/presentation/errors/catalog_error_mapper.dart';
import 'package:suits_store/l10n/generated/app_localizations_ar.dart';
import 'package:suits_store/l10n/generated/app_localizations_en.dart';

void main() {
  final ar = AppLocalizationsAr();
  final en = AppLocalizationsEn();

  test('maps catalog errors to distinct localized AR and EN messages', () {
    const dupColor = DuplicateColorError(name: 'أسود', existingColorId: 'c1');
    expect(dupColor.toCatalogMessage(ar), contains('أسود'));
    expect(dupColor.toCatalogMessage(en), contains('أسود'));

    const dupBarcode =
        DuplicateBarcodeError(barcode: 'SUIT-BK520100001', existingUnitId: 'u1');
    expect(dupBarcode.toCatalogMessage(ar), contains('SUIT-BK520100001'));
    expect(dupBarcode.toCatalogMessage(en), contains('SUIT-BK520100001'));

    expect(
      LocalError.syncNotProvisioned.toCatalogMessage(ar),
      ar.catalogErrorDeviceNotProvisioned,
    );
    expect(
      LocalError.syncNotProvisioned.toCatalogMessage(en),
      en.catalogErrorDeviceNotProvisioned,
    );
  });
}

