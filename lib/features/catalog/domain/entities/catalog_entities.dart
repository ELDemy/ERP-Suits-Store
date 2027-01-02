import '../../../../core/domain/erp_enums.dart';

final class ProductCategoryEntity {
  const ProductCategoryEntity({
    required this.id,
    required this.orgId,
    required this.nameAr,
    required this.nameEn,
    required this.codePrefix,
    this.pieceChecklistJson = '[]',
  });

  final String id;
  final String orgId;
  final String nameAr;
  final String nameEn;
  final String codePrefix;
  final String pieceChecklistJson;
}

final class ProductColorEntity {
  const ProductColorEntity({
    required this.id,
    required this.orgId,
    required this.name,
    required this.nameSearch,
    this.code,
  });

  final String id;
  final String orgId;
  final String name;
  final String nameSearch;
  final String? code;
}

final class ProductEntity {
  const ProductEntity({
    required this.id,
    required this.orgId,
    required this.categoryId,
    required this.name,
    required this.nameSearch,
    this.brand,
    this.description,
    this.isRentable = false,
    required this.purchasePrice,
    this.wholesalePrice,
    required this.salePrice,
    this.rentalPrice,
    this.defaultDeposit,
  });

  final String id;
  final String orgId;
  final String categoryId;
  final String name;
  final String nameSearch;
  final String? brand;
  final String? description;
  final bool isRentable;
  final int purchasePrice;
  final int? wholesalePrice;
  final int salePrice;
  final int? rentalPrice;
  final int? defaultDeposit;
}

final class ProductVariantEntity {
  const ProductVariantEntity({
    required this.id,
    required this.orgId,
    required this.productId,
    required this.color,
    required this.size,
    this.sku,
    this.lowStockThreshold,
  });

  final String id;
  final String orgId;
  final String productId;
  final String color;
  final String size;
  final String? sku;
  final int? lowStockThreshold;
}

final class PhysicalUnitEntity {
  const PhysicalUnitEntity({
    required this.id,
    required this.orgId,
    required this.variantId,
    required this.branchId,
    required this.barcode,
    required this.status,
    this.conditionNote,
  });

  final String id;
  final String orgId;
  final String variantId;
  final String branchId;
  final String barcode;
  final PhysicalUnitStatus status;
  final String? conditionNote;
}

final class StockMovementEntity {
  const StockMovementEntity({
    required this.id,
    required this.orgId,
    required this.branchId,
    required this.physicalUnitId,
    required this.reason,
    this.orderLineId,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String physicalUnitId;
  final StockMovementReason reason;
  final String? orderLineId;
  final String? note;
  final String createdAt;
}

/// Aggregated read model powering the variant-level catalog grid (`HOME-01`).
final class CatalogVariantCardEntity {
  const CatalogVariantCardEntity({
    required this.variant,
    required this.product,
    required this.category,
    required this.availableCount,
    this.totalUnitCount = 0,
    this.photoLocalPath,
  });

  final ProductVariantEntity variant;
  final ProductEntity product;
  final ProductCategoryEntity category;
  final int availableCount;
  final int totalUnitCount;
  final String? photoLocalPath;

  bool get isLowStock {
    final threshold = variant.lowStockThreshold;
    return threshold != null && availableCount <= threshold;
  }

  /// Display code shown on card photo overlay (SKU if set, else category-color-size).
  String get displayCode {
    final sku = variant.sku?.trim();
    if (sku != null && sku.isNotEmpty) return sku;
    return '${category.codePrefix}-${variant.size}'.toUpperCase();
  }
}

/// Full variant read model for `ProductDetailsScreen` (`HOME-01` / `INV-03`).
final class CatalogVariantDetailsEntity {
  const CatalogVariantDetailsEntity({
    required this.card,
    required this.units,
    this.rentedUnitIds = const {},
  });

  final CatalogVariantCardEntity card;
  final List<PhysicalUnitEntity> units;

  /// Unit IDs currently handed out on an active rental line (`stage = handed_over`).
  final Set<String> rentedUnitIds;

  /// Active-branch units eligible to show in the details list (available only,
  /// including currently rented pieces flagged separately).
  List<PhysicalUnitEntity> get displayableUnits => units
      .where((u) => u.status == PhysicalUnitStatus.available)
      .toList(growable: false);
}

/// Aggregated available unit count for another branch (no barcodes/PII).
final class BranchUnitCountEntity {
  const BranchUnitCountEntity({
    required this.branchId,
    required this.branchName,
    required this.availableCount,
  });

  final String branchId;
  final String branchName;
  final int availableCount;
}
