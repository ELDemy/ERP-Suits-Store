/// Pure Dart customer domain entity (no Drift/Flutter imports).
final class CustomerEntity {
  const CustomerEntity({
    required this.id,
    required this.orgId,
    required this.name,
    required this.nameSearch,
    required this.primaryPhone,
    this.secondaryPhone,
    this.notes,
    this.measurementsJson,
    this.promoConsent = false,
    required this.createdAt,
    required this.editedAt,
    this.archivedAt,
    this.createdBy,
    this.updatedBy,
    this.deviceId,
  });

  final String id;
  final String orgId;
  final String name;
  final String nameSearch;
  final String primaryPhone;
  final String? secondaryPhone;
  final String? notes;
  final String? measurementsJson;
  final bool promoConsent;
  final String createdAt;
  final String editedAt;
  final String? archivedAt;
  final String? createdBy;
  final String? updatedBy;
  final String? deviceId;
}

