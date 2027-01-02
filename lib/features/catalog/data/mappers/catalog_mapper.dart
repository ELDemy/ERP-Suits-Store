import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/arabic_text.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/params/catalog_params.dart';

extension CreateCategoryParamsMapper on CreateCategoryParams {
  ProductCategoryEntity toEntity({
    required String id,
    required ActingContext actor,
  }) =>
      ProductCategoryEntity(
        id: id,
        orgId: actor.orgId,
        nameAr: nameAr.trim(),
        nameEn: nameEn.trim(),
        codePrefix: codePrefix.trim().toUpperCase(),
        pieceChecklistJson: pieceChecklistJson,
      );
}

extension CreateColorParamsMapper on CreateColorParams {
  ProductColorEntity toEntity({
    required String id,
    required ActingContext actor,
  }) {
    final trimmedName = name.trim();
    final trimmedCode = code?.trim().toUpperCase();
    return ProductColorEntity(
      id: id,
      orgId: actor.orgId,
      name: trimmedName,
      nameSearch: normalizeArabicSearch(trimmedName),
      code: (trimmedCode == null || trimmedCode.isEmpty) ? null : trimmedCode,
    );
  }
}

extension CreateProductParamsMapper on CreateProductParams {
  ProductEntity toEntity({
    required String id,
    required ActingContext actor,
  }) {
    final trimmedName = name.trim();
    return ProductEntity(
      id: id,
      orgId: actor.orgId,
      categoryId: categoryId,
      name: trimmedName,
      nameSearch: normalizeArabicSearch(trimmedName),
      brand: brand?.trim(),
      description: description?.trim(),
      isRentable: isRentable,
      purchasePrice: purchasePrice,
      wholesalePrice: wholesalePrice,
      salePrice: salePrice,
      rentalPrice: rentalPrice,
      defaultDeposit: defaultDeposit,
    );
  }
}

extension UpdateProductParamsMapper on UpdateProductParams {
  ProductEntity toEntity({required ActingContext actor}) {
    final trimmedName = name.trim();
    return ProductEntity(
      id: id,
      orgId: actor.orgId,
      categoryId: categoryId,
      name: trimmedName,
      nameSearch: normalizeArabicSearch(trimmedName),
      brand: brand?.trim(),
      description: description?.trim(),
      isRentable: isRentable,
      purchasePrice: purchasePrice,
      wholesalePrice: wholesalePrice,
      salePrice: salePrice,
      rentalPrice: rentalPrice,
      defaultDeposit: defaultDeposit,
    );
  }
}

extension CreateVariantParamsMapper on CreateVariantParams {
  ProductVariantEntity toEntity({
    required String id,
    required ActingContext actor,
  }) =>
      ProductVariantEntity(
        id: id,
        orgId: actor.orgId,
        productId: productId,
        color: color.trim(),
        size: size.trim(),
        sku: sku?.trim(),
        lowStockThreshold: lowStockThreshold,
      );
}

extension UpdateVariantParamsMapper on UpdateVariantParams {
  ProductVariantEntity toEntity({
    required String productId,
    required ActingContext actor,
  }) =>
      ProductVariantEntity(
        id: id,
        orgId: actor.orgId,
        productId: productId,
        color: color.trim(),
        size: size.trim(),
        sku: sku?.trim(),
        lowStockThreshold: lowStockThreshold,
      );
}

extension CreatePhysicalUnitParamsMapper on CreatePhysicalUnitParams {
  PhysicalUnitEntity toEntity({
    required String id,
    required String barcode,
    required ActingContext actor,
  }) =>
      PhysicalUnitEntity(
        id: id,
        orgId: actor.orgId,
        variantId: variantId,
        branchId: actor.branchId,
        barcode: barcode,
        status: PhysicalUnitStatus.available,
        conditionNote: conditionNote,
      );
}

extension ProductCategoryRowMapper on ProductCategory {
  ProductCategoryEntity toEntity() => ProductCategoryEntity(
        id: id,
        orgId: orgId,
        nameAr: nameAr,
        nameEn: nameEn,
        codePrefix: codePrefix,
        pieceChecklistJson: pieceChecklistJson,
      );
}

extension ProductCategoryEntityMapper on ProductCategoryEntity {
  ProductCategoriesCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      ProductCategoriesCompanion.insert(
        id: id,
        orgId: orgId,
        nameAr: nameAr,
        nameEn: nameEn,
        codePrefix: codePrefix,
        pieceChecklistJson: Value(pieceChecklistJson),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toSyncPayload({required String editedAt}) => {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.nameAr: nameAr,
        SyncPayloadKeys.nameEn: nameEn,
        SyncPayloadKeys.codePrefix: codePrefix,
        SyncPayloadKeys.pieceChecklistJson: pieceChecklistJson,
        SyncPayloadKeys.editedAt: editedAt,
      };
}

extension ProductColorRowMapper on ProductColor {
  ProductColorEntity toEntity() => ProductColorEntity(
        id: id,
        orgId: orgId,
        name: name,
        nameSearch: nameSearch,
        code: code,
      );
}

extension ProductColorEntityMapper on ProductColorEntity {
  ProductColorsCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      ProductColorsCompanion.insert(
        id: id,
        orgId: orgId,
        name: name,
        nameSearch: nameSearch,
        code: Value(code),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toSyncPayload({
    required ActingContext actor,
    required String editedAt,
  }) =>
      {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.name: name,
        SyncPayloadKeys.nameSearch: nameSearch,
        SyncPayloadKeys.code: code,
        SyncPayloadKeys.createdAt: editedAt,
        SyncPayloadKeys.editedAt: editedAt,
        SyncPayloadKeys.createdBy: actor.employeeId,
        SyncPayloadKeys.updatedBy: actor.employeeId,
        SyncPayloadKeys.deviceId: actor.deviceId,
      };
}

extension ProductRowMapper on Product {
  ProductEntity toEntity() => ProductEntity(
        id: id,
        orgId: orgId,
        categoryId: categoryId,
        name: name,
        nameSearch: nameSearch,
        brand: brand,
        description: description,
        isRentable: isRentable,
        purchasePrice: purchasePrice,
        wholesalePrice: wholesalePrice,
        salePrice: salePrice,
        rentalPrice: rentalPrice,
        defaultDeposit: defaultDeposit,
      );
}

extension ProductEntityMapper on ProductEntity {
  ProductsCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
    String? pieceChecklistOverrideJson,
  }) =>
      ProductsCompanion.insert(
        id: id,
        orgId: orgId,
        categoryId: categoryId,
        name: name,
        nameSearch: nameSearch,
        brand: Value(brand),
        description: Value(description),
        isRentable: Value(isRentable),
        purchasePrice: Value(purchasePrice),
        wholesalePrice: Value(wholesalePrice),
        salePrice: Value(salePrice),
        rentalPrice: Value(rentalPrice),
        defaultDeposit: Value(defaultDeposit),
        pieceChecklistOverrideJson: Value(pieceChecklistOverrideJson),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  ProductsCompanion toUpdateCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      ProductsCompanion(
        categoryId: Value(categoryId),
        name: Value(name),
        nameSearch: Value(nameSearch),
        brand: Value(brand),
        description: Value(description),
        isRentable: Value(isRentable),
        purchasePrice: Value(purchasePrice),
        wholesalePrice: Value(wholesalePrice),
        salePrice: Value(salePrice),
        rentalPrice: Value(rentalPrice),
        defaultDeposit: Value(defaultDeposit),
        editedAt: Value(now),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toSyncPayload({
    required String editedAt,
    String? archivedAt,
  }) =>
      {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.categoryId: categoryId,
        SyncPayloadKeys.name: name,
        SyncPayloadKeys.nameSearch: nameSearch,
        SyncPayloadKeys.brand: brand,
        SyncPayloadKeys.description: description,
        SyncPayloadKeys.isRentable: isRentable,
        SyncPayloadKeys.purchasePrice: purchasePrice,
        SyncPayloadKeys.wholesalePrice: wholesalePrice,
        SyncPayloadKeys.salePrice: salePrice,
        SyncPayloadKeys.rentalPrice: rentalPrice,
        SyncPayloadKeys.defaultDeposit: defaultDeposit,
        SyncPayloadKeys.archivedAt: archivedAt,
        SyncPayloadKeys.editedAt: editedAt,
      };
}

extension ProductVariantRowMapper on ProductVariant {
  ProductVariantEntity toEntity() => ProductVariantEntity(
        id: id,
        orgId: orgId,
        productId: productId,
        color: color,
        size: size,
        sku: sku,
        lowStockThreshold: lowStockThreshold,
      );
}

extension ProductVariantEntityMapper on ProductVariantEntity {
  ProductVariantsCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      ProductVariantsCompanion.insert(
        id: id,
        orgId: orgId,
        productId: productId,
        color: color,
        size: size,
        sku: Value(sku),
        lowStockThreshold: Value(lowStockThreshold),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  ProductVariantsCompanion toUpdateCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      ProductVariantsCompanion(
        color: Value(color),
        size: Value(size),
        sku: Value(sku),
        lowStockThreshold: Value(lowStockThreshold),
        editedAt: Value(now),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toSyncPayload({
    required String editedAt,
    String? archivedAt,
  }) =>
      {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.productId: productId,
        SyncPayloadKeys.color: color,
        SyncPayloadKeys.size: size,
        SyncPayloadKeys.sku: sku,
        SyncPayloadKeys.lowStockThreshold: lowStockThreshold,
        SyncPayloadKeys.archivedAt: archivedAt,
        SyncPayloadKeys.editedAt: editedAt,
      };
}

extension PhysicalUnitRowMapper on PhysicalUnit {
  PhysicalUnitEntity toEntity() => PhysicalUnitEntity(
        id: id,
        orgId: orgId,
        variantId: variantId,
        branchId: branchId,
        barcode: barcode,
        status: PhysicalUnitStatus.fromDb(status),
        conditionNote: conditionNote,
      );
}

extension PhysicalUnitEntityMapper on PhysicalUnitEntity {
  PhysicalUnitsCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      PhysicalUnitsCompanion.insert(
        id: id,
        orgId: orgId,
        variantId: variantId,
        branchId: branchId,
        barcode: barcode,
        status: status.dbValue,
        conditionNote: Value(conditionNote),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toSyncPayload({
    required String movementId,
    required String now,
  }) =>
      {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.movementId: movementId,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.branchId: branchId,
        SyncPayloadKeys.variantId: variantId,
        SyncPayloadKeys.barcode: barcode,
        SyncPayloadKeys.status: status.dbValue,
        SyncPayloadKeys.conditionNote: conditionNote,
        SyncPayloadKeys.createdAt: now,
        SyncPayloadKeys.editedAt: now,
      };
}

extension StockMovementRowMapper on StockMovement {
  StockMovementEntity toEntity() => StockMovementEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        physicalUnitId: physicalUnitId,
        reason: StockMovementReason.fromDb(reason),
        orderLineId: orderLineId,
        note: note,
        createdAt: createdAt,
      );
}
