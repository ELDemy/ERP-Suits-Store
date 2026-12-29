/// Encapsulated parameters for creating a customer.
final class CreateCustomerParams {
  const CreateCustomerParams({
    required this.name,
    required this.primaryPhone,
    this.secondaryPhone,
    this.notes,
    this.measurementsJson,
    this.promoConsent = false,
    this.id,
  });

  final String name;
  final String primaryPhone;
  final String? secondaryPhone;
  final String? notes;
  final String? measurementsJson;
  final bool promoConsent;
  final String? id;
}

/// Encapsulated parameters for updating an existing customer.
final class UpdateCustomerParams {
  const UpdateCustomerParams({
    required this.customerId,
    this.name,
    this.primaryPhone,
    this.secondaryPhone,
    this.notes,
    this.measurementsJson,
    this.promoConsent,
  });

  final String customerId;
  final String? name;
  final String? primaryPhone;
  final String? secondaryPhone;
  final String? notes;
  final String? measurementsJson;
  final bool? promoConsent;
}

