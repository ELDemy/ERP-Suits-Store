import '../../../../core/domain/erp_enums.dart';

final class CreateTailoringJobParams {
  const CreateTailoringJobParams({
    this.orderLineId,
    this.physicalUnitId,
    this.customerId,
    this.itemDescription,
    this.tailorName,
    this.measurementsJson,
    this.alterationNotes,
    this.sendDate,
    this.expectedReturnDate,
    this.cost = 0,
    this.id,
  });

  final String? orderLineId;
  final String? physicalUnitId;
  final String? customerId;
  final String? itemDescription;
  final String? tailorName;
  final String? measurementsJson;
  final String? alterationNotes;
  final DateTime? sendDate;
  final DateTime? expectedReturnDate;
  final int cost;
  final String? id;
}

final class CreateLaundryJobParams {
  const CreateLaundryJobParams({
    required this.phase,
    this.orderLineId,
    this.physicalUnitId,
    this.customerId,
    this.itemDescription,
    this.laundryName,
    this.sendDate,
    this.expectedReturnDate,
    this.notes,
    this.id,
  });

  final LaundryPhase phase;
  final String? orderLineId;
  final String? physicalUnitId;
  final String? customerId;
  final String? itemDescription;
  final String? laundryName;
  final DateTime? sendDate;
  final DateTime? expectedReturnDate;
  final String? notes;
  final String? id;
}

