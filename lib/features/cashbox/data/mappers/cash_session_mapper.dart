import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/cash_session_entity.dart';
import '../../domain/params/cash_session_params.dart';

extension OpenCashSessionParamsMapper on OpenCashSessionParams {
  CashSessionEntity toEntity({
    required String id,
    required ActingContext actor,
    required String now,
  }) =>
      CashSessionEntity(
        id: id,
        orgId: actor.orgId,
        branchId: actor.branchId,
        employeeId: actor.employeeId,
        openedAt: now,
        openingCash: openingCash,
        status: CashSessionStatus.open,
      );
}

extension CashSessionRowMapper on CashSession {
  CashSessionEntity toEntity() => CashSessionEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        employeeId: employeeId,
        openedAt: openedAt,
        closedAt: closedAt,
        openingCash: openingCash,
        expectedCash: expectedCash,
        actualCash: actualCash,
        diffAmount: diffAmount,
        status: CashSessionStatus.fromDb(status),
        diffApprovedBy: diffApprovedBy,
        diffApprovedAt: diffApprovedAt,
        diffNote: diffNote,
      );
}

extension CashSessionEntityMapper on CashSessionEntity {
  CashSessionsCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      CashSessionsCompanion.insert(
        id: id,
        orgId: orgId,
        branchId: branchId,
        employeeId: employeeId,
        openedAt: openedAt,
        openingCash: Value(openingCash),
        status: status.dbValue,
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toOpenPayload({required String editedAt}) => {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.branchId: branchId,
        SyncPayloadKeys.employeeId: employeeId,
        SyncPayloadKeys.openedAt: openedAt,
        SyncPayloadKeys.openingCash: openingCash,
        SyncPayloadKeys.status: status.dbValue,
        SyncPayloadKeys.editedAt: editedAt,
      };
}
