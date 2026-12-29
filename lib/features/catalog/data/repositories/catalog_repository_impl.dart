import '../../../../core/database/transaction_runner.dart';
import '../../../../core/domain/arabic_text.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/sync/local_sequence_service.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/catalog_entities.dart';
import '../../domain/params/catalog_params.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_local_datasource.dart';
import '../mappers/catalog_mapper.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(
    this._transactions,
    this._local,
    this._outbox,
    this._sequences,
  );

  final TransactionRunner _transactions;
  final CatalogLocalDataSource _local;
  final OutboxWriter _outbox;
  final LocalSequenceService _sequences;

  @override
  Future<Result<ProductCategoryEntity>> createCategory(
    ActingContext actor,
    CreateCategoryParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final category = ProductCategoryEntity(
          id: params.id ?? ActingContext.newId(),
          orgId: actor.orgId,
          nameAr: params.nameAr.trim(),
          nameEn: params.nameEn.trim(),
          codePrefix: params.codePrefix.trim().toUpperCase(),
          pieceChecklistJson: params.pieceChecklistJson,
        );
        return _transactions.run(() async {
          final saved = await _local.insertCategory(
            category,
            actor: actor,
            now: now,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.upsertProductCategory,
            includeBranch: false,
            writes: [SyncEntity.category.key(saved.id)],
            payload: saved.toSyncPayload(editedAt: now),
          );
          return saved;
        });
      });

  @override
  Future<Result<ProductEntity>> createProduct(
    ActingContext actor,
    CreateProductParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final trimmedName = params.name.trim();
        final product = ProductEntity(
          id: params.id ?? ActingContext.newId(),
          orgId: actor.orgId,
          categoryId: params.categoryId,
          name: trimmedName,
          nameSearch: normalizeArabicSearch(trimmedName),
          brand: params.brand,
          description: params.description,
          isRentable: params.isRentable,
          purchasePrice: params.purchasePrice,
          wholesalePrice: params.wholesalePrice,
          salePrice: params.salePrice,
          rentalPrice: params.rentalPrice,
          defaultDeposit: params.defaultDeposit,
        );
        return _transactions.run(() async {
          final saved = await _local.insertProduct(
            product,
            actor: actor,
            now: now,
            pieceChecklistOverrideJson: params.pieceChecklistOverrideJson,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.upsertProduct,
            includeBranch: false,
            writes: [SyncEntity.product.key(saved.id)],
            needs: [SyncEntity.category.key(saved.categoryId)],
            payload: saved.toSyncPayload(editedAt: now),
          );
          return saved;
        });
      });

  @override
  Future<Result<ProductVariantEntity>> createVariant(
    ActingContext actor,
    CreateVariantParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final variant = ProductVariantEntity(
          id: params.id ?? ActingContext.newId(),
          orgId: actor.orgId,
          productId: params.productId,
          color: params.color.trim(),
          size: params.size.trim(),
          sku: params.sku,
          lowStockThreshold: params.lowStockThreshold,
        );
        return _transactions.run(() async {
          final saved = await _local.insertVariant(
            variant,
            actor: actor,
            now: now,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.upsertProductVariant,
            includeBranch: false,
            writes: [SyncEntity.variant.key(saved.id)],
            needs: [SyncEntity.product.key(saved.productId)],
            payload: saved.toSyncPayload(editedAt: now),
          );
          return saved;
        });
      });

  @override
  Future<Result<PhysicalUnitEntity>> createPhysicalUnit(
    ActingContext actor,
    CreatePhysicalUnitParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final unitId = params.id ?? ActingContext.newId();
        final movementId = ActingContext.newId();
        final manual = params.manualBarcode?.trim();
        final normalizedManual = (manual != null && manual.isNotEmpty)
            ? normalizeToWesternDigits(manual.toUpperCase())
            : null;

        return _transactions.run(() async {
          final barcode = normalizedManual ??
              await _sequences.nextAutoBarcode(
                orgId: actor.orgId,
                categoryPrefix: params.autoCategoryPrefix!,
                variantCode: params.autoVariantCode!,
                branchNum: params.branchNum,
              );
          final duplicate = await _local.findUnitByBarcode(
            orgId: actor.orgId,
            normalizedBarcode: barcode,
          );
          if (duplicate != null) {
            throw DuplicateBarcodeError(
              barcode: barcode,
              existingUnitId: duplicate.id,
            );
          }
          final unit = PhysicalUnitEntity(
            id: unitId,
            orgId: actor.orgId,
            variantId: params.variantId,
            branchId: actor.branchId,
            barcode: barcode,
            status: PhysicalUnitStatus.available,
            conditionNote: params.conditionNote,
          );
          final saved = await _local.insertUnitWithMovement(
            unit: unit,
            movementId: movementId,
            actor: actor,
            now: now,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.createPhysicalUnit,
            writes: [
              SyncEntity.unit.key(saved.id),
              SyncEntity.stockMovement.key(movementId),
            ],
            needs: [SyncEntity.variant.key(saved.variantId)],
            payload: saved.toSyncPayload(movementId: movementId, now: now),
          );
          return saved;
        });
      });

  @override
  Future<Result<void>> changeUnitStatus(
    ActingContext actor,
    ChangeUnitStatusParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final movementId = ActingContext.newId();
        return _transactions.run(() async {
          final unit = await _local.findUnitById(
            orgId: actor.orgId,
            id: params.physicalUnitId,
          );
          if (unit == null) {
            throw NotFoundError(
              entity: AppEntityType.physicalUnit,
              id: params.physicalUnitId,
            );
          }
          await _local.updateUnitStatusWithMovement(
            physicalUnitId: params.physicalUnitId,
            newStatus: params.newStatus,
            reason: params.reason,
            movementId: movementId,
            actor: actor,
            now: now,
            orderLineId: params.orderLineId,
            note: params.note,
            fallbackConditionNote: unit.conditionNote,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.changeUnitStatus,
            writes: [
              SyncEntity.unit.key(params.physicalUnitId),
              SyncEntity.stockMovement.key(movementId),
            ],
            needs: [
              if (params.orderLineId != null)
                SyncEntity.orderLine.key(params.orderLineId!),
            ],
            payload: {
              SyncPayloadKeys.physicalUnitId: params.physicalUnitId,
              SyncPayloadKeys.movementId: movementId,
              SyncPayloadKeys.status: params.newStatus.dbValue,
              SyncPayloadKeys.reason: params.reason.dbValue,
              SyncPayloadKeys.orderLineId: params.orderLineId,
              SyncPayloadKeys.note: params.note,
              SyncPayloadKeys.editedAt: now,
            },
          );
        });
      });

  @override
  Future<Result<PhysicalUnitEntity?>> findUnitByBarcode(
    String orgId,
    String rawBarcode,
  ) =>
      safeCall(() {
        final normalized = normalizeToWesternDigits(
          rawBarcode.trim().toUpperCase(),
        );
        return _local.findUnitByBarcode(
          orgId: orgId,
          normalizedBarcode: normalized,
        );
      });

  @override
  Future<Result<List<PhysicalUnitEntity>>> getAvailableUnitsForVariant(
    String orgId,
    String variantId,
  ) =>
      safeCall(
        () => _local.getAvailableUnitsForVariant(
          orgId: orgId,
          variantId: variantId,
        ),
      );
}
