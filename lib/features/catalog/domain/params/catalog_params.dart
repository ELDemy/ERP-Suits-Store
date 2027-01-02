import '../../../../core/domain/erp_enums.dart';

final class CreateCategoryParams {
  const CreateCategoryParams({
    required this.nameAr,
    required this.nameEn,
    required this.codePrefix,
    this.pieceChecklistJson = '[]',
    this.id,
  });

  final String nameAr;
  final String nameEn;
  final String codePrefix;
  final String pieceChecklistJson;
  final String? id;
}

final class CreateColorParams {
  const CreateColorParams({
    required this.name,
    this.code,
    this.id,
  });

  final String name;
  final String? code;
  final String? id;
}

final class CreateProductParams {
  const CreateProductParams({
    required this.categoryId,
    required this.name,
    required this.salePrice,
    this.purchasePrice = 0,
    this.wholesalePrice,
    this.isRentable = false,
    this.rentalPrice,
    this.defaultDeposit,
    this.brand,
    this.description,
    this.pieceChecklistOverrideJson,
    this.id,
  });

  final String categoryId;
  final String name;
  final int salePrice;
  final int purchasePrice;
  final int? wholesalePrice;
  final bool isRentable;
  final int? rentalPrice;
  final int? defaultDeposit;
  final String? brand;
  final String? description;
  final String? pieceChecklistOverrideJson;
  final String? id;
}

final class UpdateProductParams {
  const UpdateProductParams({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.salePrice,
    this.purchasePrice = 0,
    this.wholesalePrice,
    this.isRentable = false,
    this.rentalPrice,
    this.defaultDeposit,
    this.brand,
    this.description,
  });

  final String id;
  final String categoryId;
  final String name;
  final int salePrice;
  final int purchasePrice;
  final int? wholesalePrice;
  final bool isRentable;
  final int? rentalPrice;
  final int? defaultDeposit;
  final String? brand;
  final String? description;
}

final class CreateVariantParams {
  const CreateVariantParams({
    required this.productId,
    required this.color,
    required this.size,
    this.sku,
    this.lowStockThreshold,
    this.id,
  });

  final String productId;
  final String color;
  final String size;
  final String? sku;
  final int? lowStockThreshold;
  final String? id;
}

final class UpdateVariantParams {
  const UpdateVariantParams({
    required this.id,
    required this.color,
    required this.size,
    this.sku,
    this.lowStockThreshold,
  });

  final String id;
  final String color;
  final String size;
  final String? sku;
  final int? lowStockThreshold;
}

final class CreatePhysicalUnitParams {
  const CreatePhysicalUnitParams({
    required this.variantId,
    required this.branchNum,
    this.manualBarcode,
    this.autoCategoryPrefix,
    this.autoVariantCode,
    this.conditionNote,
    this.id,
  });

  final String variantId;
  final int branchNum;
  final String? manualBarcode;
  final String? autoCategoryPrefix;
  final String? autoVariantCode;
  final String? conditionNote;
  final String? id;
}

final class ChangeUnitStatusParams {
  const ChangeUnitStatusParams({
    required this.physicalUnitId,
    required this.newStatus,
    required this.reason,
    this.orderLineId,
    this.note,
  });

  final String physicalUnitId;
  final PhysicalUnitStatus newStatus;
  final StockMovementReason reason;
  final String? orderLineId;
  final String? note;
}
