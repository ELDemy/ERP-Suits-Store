import '../../../../core/domain/erp_enums.dart';

final class CashSessionEntity {
  const CashSessionEntity({
    required this.id,
    required this.orgId,
    required this.branchId,
    required this.employeeId,
    required this.openedAt,
    this.closedAt,
    required this.openingCash,
    this.expectedCash,
    this.actualCash,
    this.diffAmount,
    required this.status,
    this.diffApprovedBy,
    this.diffApprovedAt,
    this.diffNote,
  });

  final String id;
  final String orgId;
  final String branchId;
  final String employeeId;
  final String openedAt;
  final String? closedAt;
  final int openingCash;
  final int? expectedCash;
  final int? actualCash;
  final int? diffAmount;
  final CashSessionStatus status;
  final String? diffApprovedBy;
  final String? diffApprovedAt;
  final String? diffNote;
}

