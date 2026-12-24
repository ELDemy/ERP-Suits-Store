import '../../l10n/generated/app_localizations.dart';

enum ProductCategory {
  suit,
  shirt,
  shoe,
  accessory;

  String label(AppLocalizations l10n) => switch (this) {
    suit => l10n.suits,
    shirt => l10n.shirts,
    shoe => l10n.shoes,
    accessory => l10n.accessories,
  };
}

class CatalogProduct {
  const CatalogProduct({
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.colorAr,
    required this.colorEn,
    required this.category,
    required this.photo,
    required this.salePrice,
    this.size,
    this.rentalPrice,
  });

  final String code;
  final String nameAr;
  final String nameEn;
  final String colorAr;
  final String colorEn;
  final ProductCategory category;
  final String photo;
  final int salePrice;
  final String? size;
  final int? rentalPrice;

  bool _arabic(AppLocalizations l10n) => l10n.localeName == 'ar';

  String name(AppLocalizations l10n) => _arabic(l10n) ? nameAr : nameEn;
  String color(AppLocalizations l10n) => _arabic(l10n) ? colorAr : colorEn;
  String sizeLabel(AppLocalizations l10n) => size ?? l10n.oneSize;
  String get photoAsset => 'assets/demo/products/$photo.jpg';
}
