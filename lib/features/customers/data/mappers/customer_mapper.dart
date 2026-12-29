import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/domain/arabic_text.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/params/customer_params.dart';

extension CustomerRowMapper on Customer {
  CustomerEntity toEntity() => CustomerEntity(
        id: id,
        orgId: orgId,
        name: name,
        nameSearch: nameSearch,
        primaryPhone: primaryPhone,
        secondaryPhone: secondaryPhone,
        notes: notes,
        measurementsJson: measurementsJson,
        promoConsent: promoConsent,
        createdAt: createdAt,
        editedAt: editedAt,
        archivedAt: archivedAt,
        createdBy: createdBy,
        updatedBy: updatedBy,
        deviceId: deviceId,
      );
}

extension CustomerParamsMapper on CreateCustomerParams {
  CustomerEntity toEntity({
    required String id,
    required ActingContext actor,
    required String now,
  }) {
    final trimmedName = name.trim();
    final normalizedPrimary = normalizeToWesternDigits(primaryPhone.trim());
    final rawSecondary = secondaryPhone == null
        ? null
        : normalizeToWesternDigits(secondaryPhone!.trim());
    return CustomerEntity(
      id: id,
      orgId: actor.orgId,
      name: trimmedName,
      nameSearch: normalizeArabicSearch(trimmedName),
      primaryPhone: normalizedPrimary,
      secondaryPhone: (rawSecondary?.isEmpty ?? true) ? null : rawSecondary,
      notes: notes,
      measurementsJson: measurementsJson,
      promoConsent: promoConsent,
      createdAt: now,
      editedAt: now,
      createdBy: actor.employeeId,
      updatedBy: actor.employeeId,
      deviceId: actor.deviceId,
    );
  }
}

extension CustomerEntityMapper on CustomerEntity {
  CustomerEntity mergeWith(
    UpdateCustomerParams params, {
    required ActingContext actor,
    required String now,
  }) {
    final nextName = params.name?.trim() ?? name;
    final nextPrimary = params.primaryPhone == null
        ? primaryPhone
        : normalizeToWesternDigits(params.primaryPhone!.trim());
    final rawSecondary = params.secondaryPhone == null
        ? secondaryPhone
        : normalizeToWesternDigits(params.secondaryPhone!.trim());
    return CustomerEntity(
      id: id,
      orgId: orgId,
      name: nextName,
      nameSearch: normalizeArabicSearch(nextName),
      primaryPhone: nextPrimary,
      secondaryPhone: (rawSecondary?.isEmpty ?? true) ? null : rawSecondary,
      notes: params.notes ?? notes,
      measurementsJson: params.measurementsJson ?? measurementsJson,
      promoConsent: params.promoConsent ?? promoConsent,
      createdAt: createdAt,
      editedAt: now,
      archivedAt: archivedAt,
      createdBy: createdBy,
      updatedBy: actor.employeeId,
      deviceId: actor.deviceId,
    );
  }

  CustomersCompanion toInsertCompanion() => CustomersCompanion.insert(
        id: id,
        orgId: orgId,
        name: name,
        nameSearch: nameSearch,
        primaryPhone: primaryPhone,
        secondaryPhone: Value(secondaryPhone),
        notes: Value(notes),
        measurementsJson: Value(measurementsJson),
        promoConsent: Value(promoConsent),
        createdAt: createdAt,
        editedAt: editedAt,
        createdBy: Value(createdBy),
        updatedBy: Value(updatedBy),
        deviceId: Value(deviceId),
      );

  CustomersCompanion toUpdateCompanion() => CustomersCompanion(
        name: Value(name),
        nameSearch: Value(nameSearch),
        primaryPhone: Value(primaryPhone),
        secondaryPhone: Value(secondaryPhone),
        notes: Value(notes),
        measurementsJson: Value(measurementsJson),
        promoConsent: Value(promoConsent),
        editedAt: Value(editedAt),
        updatedBy: Value(updatedBy),
        deviceId: Value(deviceId),
      );

  Map<String, Object?> toSyncPayload() => {
        SyncPayloadKeys.id: id,
        SyncPayloadKeys.orgId: orgId,
        SyncPayloadKeys.name: name,
        SyncPayloadKeys.nameSearch: nameSearch,
        SyncPayloadKeys.primaryPhone: primaryPhone,
        SyncPayloadKeys.secondaryPhone: secondaryPhone,
        SyncPayloadKeys.notes: notes,
        SyncPayloadKeys.measurementsJson: measurementsJson,
        SyncPayloadKeys.promoConsent: promoConsent,
        SyncPayloadKeys.createdAt: createdAt,
        SyncPayloadKeys.editedAt: editedAt,
        SyncPayloadKeys.createdBy: createdBy,
        SyncPayloadKeys.updatedBy: updatedBy,
        SyncPayloadKeys.deviceId: deviceId,
      };
}
