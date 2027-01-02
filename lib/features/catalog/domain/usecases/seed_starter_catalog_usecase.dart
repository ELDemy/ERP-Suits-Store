import 'package:uuid/uuid.dart';

import '../../../../core/errors/app_error.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../params/catalog_params.dart';
import '../repositories/catalog_repository.dart';

/// Seeds starter categories, colors, products, variants, and barcoded units
/// locally through the normal repository/outbox path so they appear offline
/// immediately and sync to Supabase on the next sync.
///
/// Idempotent: deterministic UUIDv5 keys + existing-record checks prevent
/// duplicate rows or duplicate outbox ops if triggered more than once.
class SeedStarterCatalogUseCase {
  const SeedStarterCatalogUseCase(this._repository);

  final CatalogRepository _repository;

  static const _uuid = Uuid();
  static const _namespace = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';

  String _detId(String orgId, String key) =>
      _uuid.v5(_namespace, 'five-star-erp:$orgId:$key');

  Future<Result<int>> call(ActingContext actor) async {
    final existingCategoriesResult =
        await _repository.listCategories(actor.orgId);
    switch (existingCategoriesResult) {
      case Failure(:final error):
        return Failure(error);
      case Success(:final data) when data.isNotEmpty:
        return const Success(0);
      case Success():
        break;
    }

    var createdUnits = 0;

    final categories = <_SeedCategory>[
      const _SeedCategory('suits', 'بدل', 'Suits', 'SUIT', '["jacket","pants","vest"]'),
      const _SeedCategory('shirts', 'قمصان', 'Shirts', 'SHRT', '[]'),
      const _SeedCategory('shoes', 'أحذية', 'Shoes', 'SHOE', '[]'),
      const _SeedCategory('accessories', 'إكسسوارات', 'Accessories', 'ACC', '[]'),
    ];
    final categoryIds = <String, String>{};
    for (final cat in categories) {
      final id = _detId(actor.orgId, 'cat:${cat.key}');
      final res = await _repository.createCategory(
        actor,
        CreateCategoryParams(
          id: id,
          nameAr: cat.nameAr,
          nameEn: cat.nameEn,
          codePrefix: cat.prefix,
          pieceChecklistJson: cat.checklistJson,
        ),
      );
      if (res case Failure(:final error)) return Failure(error);
      categoryIds[cat.key] = id;
    }

    final existingColorsResult = await _repository.listColors(actor.orgId);
    final Set<String> existingColorNames;
    switch (existingColorsResult) {
      case Failure(:final error):
        return Failure(error);
      case Success(:final data):
        existingColorNames = data.map((c) => c.nameSearch).toSet();
    }

    const colors = <_SeedColor>[
      _SeedColor('black', 'أسود', 'BK'),
      _SeedColor('navy', 'كحلي', 'NV'),
      _SeedColor('charcoal', 'رمادي', 'CH'),
      _SeedColor('brown', 'بني', 'BR'),
      _SeedColor('white', 'أبيض', 'WH'),
      _SeedColor('blue', 'أزرق', 'BL'),
      _SeedColor('blush', 'وردي', 'PK'),
    ];
    for (final color in colors) {
      final id = _detId(actor.orgId, 'color:${color.key}');
      final res = await _repository.createColor(
        actor,
        CreateColorParams(id: id, name: color.name, code: color.code),
      );
      if (res case Failure(:final error)) {
        if (error is! DuplicateColorError &&
            !existingColorNames.contains(color.name)) {
          return Failure(error);
        }
      }
    }

    const items = <_SeedItem>[
      _SeedItem('tuxedo', 'suits', 'بدلة توكسيدو سوداء', 'أسود', 'BK', '52', 'FS-TUX-52', 650000, 180000, 350000, 100000, true, 2),
      _SeedItem('navy-suit', 'suits', 'بدلة كحلي كلاسيك', 'كحلي', 'NV', '50', 'FS-NVY-50', 580000, 150000, 310000, 80000, true, 2),
      _SeedItem('charcoal-suit', 'suits', 'بدلة رمادي فحمي', 'رمادي', 'CH', '54', 'FS-CHR-54', 600000, 160000, 320000, 80000, true, 2),
      _SeedItem('brown-suit', 'suits', 'بدلة بني مودرن', 'بني', 'BR', '48', 'FS-BRN-48', 590000, 155000, 315000, 80000, true, 2),
      _SeedItem('white-shirt', 'shirts', 'قميص رسمي أبيض', 'أبيض', 'WH', '42', 'FS-SHW-42', 85000, null, 45000, null, false, 3),
      _SeedItem('blue-shirt', 'shirts', 'قميص سماوي سليم', 'أزرق', 'BL', '41', 'FS-SHB-41', 90000, null, 48000, null, false, 2),
      _SeedItem('blush-shirt', 'shirts', 'قميص وردي كلاسيك', 'وردي', 'PK', '40', 'FS-SHP-40', 88000, null, 46000, null, false, 2),
      _SeedItem('black-oxford', 'shoes', 'حذاء أوكسفورد أسود', 'أسود', 'BK', '43', 'FS-OXB-43', 240000, null, 130000, null, false, 2),
      _SeedItem('brown-oxford', 'shoes', 'حذاء أوكسفورد بني', 'بني', 'BR', '42', 'FS-OXR-42', 250000, null, 135000, null, false, 2),
      _SeedItem('black-belt', 'accessories', 'حزام جلد أسود', 'أسود', 'BK', '110', 'FS-BLB-110', 65000, null, 32000, null, false, 3),
      _SeedItem('brown-belt', 'accessories', 'حزام جلد بني', 'بني', 'BR', '105', 'FS-BLR-105', 65000, null, 32000, null, false, 2),
      _SeedItem('tie', 'accessories', 'ربطة عنق حرير', 'أزرق', 'BL', 'STD', 'FS-TIE-01', 45000, null, 20000, null, false, 3),
    ];

    final categoryPrefixes = {
      for (final c in categories) c.key: c.prefix,
    };

    for (final item in items) {
      final productId = _detId(actor.orgId, 'prod:${item.key}');
      final variantId = _detId(actor.orgId, 'var:${item.key}');
      final prodRes = await _repository.createProduct(
        actor,
        CreateProductParams(
          id: productId,
          categoryId: categoryIds[item.categoryKey]!,
          name: item.name,
          salePrice: item.salePrice,
          purchasePrice: item.purchasePrice,
          isRentable: item.isRentable,
          rentalPrice: item.rentalPrice,
          defaultDeposit: item.defaultDeposit,
        ),
      );
      if (prodRes case Failure(:final error)) return Failure(error);

      final varRes = await _repository.createVariant(
        actor,
        CreateVariantParams(
          id: variantId,
          productId: productId,
          color: item.colorName,
          size: item.size,
          sku: item.sku,
          lowStockThreshold: 1,
        ),
      );
      if (varRes case Failure(:final error)) return Failure(error);

      final prefix = categoryPrefixes[item.categoryKey]!;
      final variantCode = '${item.colorCode}${item.size.replaceAll(RegExp(r'[^A-Za-z0-9]'), '')}';
      for (var i = 0; i < item.unitCount; i++) {
        final unitId = _detId(actor.orgId, 'unit:${actor.branchId}:${item.key}:$i');
        final unitRes = await _repository.createPhysicalUnit(
          actor,
          CreatePhysicalUnitParams(
            id: unitId,
            variantId: variantId,
            branchNum: 0,
            autoCategoryPrefix: prefix,
            autoVariantCode: variantCode,
          ),
        );
        if (unitRes case Failure(:final error)) return Failure(error);
        createdUnits++;
      }
    }

    return Success(createdUnits);
  }
}

final class _SeedCategory {
  const _SeedCategory(this.key, this.nameAr, this.nameEn, this.prefix, this.checklistJson);
  final String key;
  final String nameAr;
  final String nameEn;
  final String prefix;
  final String checklistJson;
}

final class _SeedColor {
  const _SeedColor(this.key, this.name, this.code);
  final String key;
  final String name;
  final String code;
}

final class _SeedItem {
  const _SeedItem(
    this.key,
    this.categoryKey,
    this.name,
    this.colorName,
    this.colorCode,
    this.size,
    this.sku,
    this.salePrice,
    this.rentalPrice,
    this.purchasePrice,
    this.defaultDeposit,
    this.isRentable,
    this.unitCount,
  );

  final String key;
  final String categoryKey;
  final String name;
  final String colorName;
  final String colorCode;
  final String size;
  final String sku;
  final int salePrice;
  final int? rentalPrice;
  final int purchasePrice;
  final int? defaultDeposit;
  final bool isRentable;
  final int unitCount;
}

