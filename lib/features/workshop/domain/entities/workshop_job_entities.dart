import '../../../../core/domain/erp_enums.dart';

final class TailoringJobEntity {
  const TailoringJobEntity({
    required this.id,
    required this.orgId,
    required this.branchId,
    this.orderLineId,
    this.physicalUnitId,
    this.customerId,
    this.itemDescription,
    this.tailorName,
    this.measurementsJson,
    this.alterationNotes,
    this.sendDate,
    this.sendDoneAt,
    this.expectedReturnDate,
    this.returnDoneAt,
    required this.cost,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String? orderLineId;
  final String? physicalUnitId;
  final String? customerId;
  final String? itemDescription;
  final String? tailorName;
  final String? measurementsJson;
  final String? alterationNotes;
  final String? sendDate;
  final String? sendDoneAt;
  final String? expectedReturnDate;
  final String? returnDoneAt;
  final int cost;
}

final class LaundryJobEntity {
  const LaundryJobEntity({
    required this.id,
    required this.orgId,
    required this.branchId,
    this.orderLineId,
    this.physicalUnitId,
    this.customerId,
    this.itemDescription,
    this.laundryName,
    required this.phase,
    this.sendDate,
    this.sendDoneAt,
    this.expectedReturnDate,
    this.returnDoneAt,
    this.notes,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String? orderLineId;
  final String? physicalUnitId;
  final String? customerId;
  final String? itemDescription;
  final String? laundryName;
  final LaundryPhase phase;
  final String? sendDate;
  final String? sendDoneAt;
  final String? expectedReturnDate;
  final String? returnDoneAt;
  final String? notes;
}

