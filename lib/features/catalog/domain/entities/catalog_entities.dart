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

