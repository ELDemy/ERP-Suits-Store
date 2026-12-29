import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/availability_rules.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/workshop_job_entities.dart';
import '../../domain/params/workshop_job_params.dart';

extension CreateTailoringJobParamsMapper on CreateTailoringJobParams {
  TailoringJobEntity toEntity({
    required String id,
    required ActingContext actor,
  }) =>
      TailoringJobEntity(
        id: id,
        orgId: actor.orgId,
        branchId: actor.branchId,
        orderLineId: orderLineId,
        physicalUnitId: physicalUnitId,
        customerId: customerId,
        itemDescription: itemDescription,
        tailorName: tailorName,
        measurementsJson: measurementsJson,
        alterationNotes: alterationNotes,
        sendDate: sendDate == null ? null : formatIsoDate(sendDate!),
        expectedReturnDate: expectedReturnDate == null
            ? null
            : formatIsoDate(expectedReturnDate!),
        cost: cost,
      );
}

extension CreateLaundryJobParamsMapper on CreateLaundryJobParams {
  LaundryJobEntity toEntity({
    required String id,
    required ActingContext actor,
  }) =>
      LaundryJobEntity(
        id: id,
        orgId: actor.orgId,
        branchId: actor.branchId,
        orderLineId: orderLineId,
        physicalUnitId: physicalUnitId,
        customerId: customerId,
        itemDescription: itemDescription,
        laundryName: laundryName,
        phase: phase,
        sendDate: sendDate == null ? null : formatIsoDate(sendDate!),
        expectedReturnDate: expectedReturnDate == null
            ? null
            : formatIsoDate(expectedReturnDate!),
        notes: notes,
      );
}

extension TailoringJobRowMapper on TailoringJob {
  TailoringJobEntity toEntity() => TailoringJobEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        orderLineId: orderLineId,
        physicalUnitId: physicalUnitId,
        customerId: customerId,
        itemDescription: itemDescription,
        tailorName: tailorName,
        measurementsJson: measurementsJson,
        alterationNotes: alterationNotes,
        sendDate: sendDate,
        sendDoneAt: sendDoneAt,
        expectedReturnDate: expectedReturnDate,
        returnDoneAt: returnDoneAt,
        cost: cost,
      );
}

extension TailoringJobEntityMapper on TailoringJobEntity {
  TailoringJobsCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      TailoringJobsCompanion.insert(
        id: id,
        orgId: orgId,
        branchId: branchId,
        orderLineId: Value(orderLineId),
        physicalUnitId: Value(physicalUnitId),
        customerId: Value(customerId),
        itemDescription: Value(itemDescription),
        tailorName: Value(tailorName),
        measurementsJson: Value(measurementsJson),
        alterationNotes: Value(alterationNotes),
        sendDate: Value(sendDate),
        expectedReturnDate: Value(expectedReturnDate),
        cost: Value(cost),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toSyncPayload({required String editedAt}) => {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orderLineId: orderLineId,
        SyncPayloadKeys.physicalUnitId: physicalUnitId,
        SyncPayloadKeys.customerId: customerId,
        SyncPayloadKeys.sendDate: sendDate,
        SyncPayloadKeys.expectedReturnDate: expectedReturnDate,
        SyncPayloadKeys.cost: cost,
        SyncPayloadKeys.editedAt: editedAt,
      };
}

extension LaundryJobRowMapper on LaundryJob {
  LaundryJobEntity toEntity() => LaundryJobEntity(
        id: id,
        orgId: orgId,
        branchId: branchId,
        orderLineId: orderLineId,
        physicalUnitId: physicalUnitId,
        customerId: customerId,
        itemDescription: itemDescription,
        laundryName: laundryName,
        phase: LaundryPhase.fromDb(phase),
        sendDate: sendDate,
        sendDoneAt: sendDoneAt,
        expectedReturnDate: expectedReturnDate,
        returnDoneAt: returnDoneAt,
        notes: notes,
      );
}

extension LaundryJobEntityMapper on LaundryJobEntity {
  LaundryJobsCompanion toInsertCompanion({
    required ActingContext actor,
    required String now,
  }) =>
      LaundryJobsCompanion.insert(
        id: id,
        orgId: orgId,
        branchId: branchId,
        orderLineId: Value(orderLineId),
        physicalUnitId: Value(physicalUnitId),
        customerId: Value(customerId),
        itemDescription: Value(itemDescription),
        laundryName: Value(laundryName),
        phase: phase.dbValue,
        sendDate: Value(sendDate),
        expectedReturnDate: Value(expectedReturnDate),
        notes: Value(notes),
        createdAt: now,
        editedAt: now,
        createdBy: Value(actor.employeeId),
        updatedBy: Value(actor.employeeId),
        deviceId: Value(actor.deviceId),
      );

  Map<String, Object?> toSyncPayload({required String editedAt}) => {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.phase: phase.dbValue,
        SyncPayloadKeys.orderLineId: orderLineId,
        SyncPayloadKeys.physicalUnitId: physicalUnitId,
        SyncPayloadKeys.customerId: customerId,
        SyncPayloadKeys.sendDate: sendDate,
        SyncPayloadKeys.expectedReturnDate: expectedReturnDate,
        SyncPayloadKeys.editedAt: editedAt,
      };
}
