/// Canonical enum values matching docs/architecture/DATABASE_SCHEMA.md (v2).
///
/// Each enum maps 1:1 to its stable database string code (`dbValue`) so SQLite
/// (Drift) and PostgreSQL (Supabase) share identical serialized values.
library;

enum PermissionKey {
  canDiscount('can_discount'),
  canRefund('can_refund'),
  canCancelOrder('can_cancel_order'),
  canResolveConflicts('can_resolve_conflicts'),
  canApproveCashDifference('can_approve_cash_difference'),
  canEditPrices('can_edit_prices'),
  canManageRoles('can_manage_roles'),
  canManageEmployees('can_manage_employees'),
  canViewAllBranches('can_view_all_branches'),
  canViewReports('can_view_reports'),
  canViewCustomerIds('can_view_customer_ids');

  const PermissionKey(this.dbValue);
  final String dbValue;

  static PermissionKey fromDb(String value) => _fromDb(values, value);
}

enum DevicePlatform {
  windows('windows'),
  android('android');

  const DevicePlatform(this.dbValue);
  final String dbValue;

  static DevicePlatform fromDb(String value) => _fromDb(values, value);
}

enum PhysicalUnitStatus {
  available('available'),
  sold('sold'),
  retired('retired'),
  lost('lost'),
  damagedOutOfService('damaged_out_of_service');

  const PhysicalUnitStatus(this.dbValue);
  final String dbValue;

  static PhysicalUnitStatus fromDb(String value) => _fromDb(values, value);
}

enum StockMovementReason {
  purchaseReceipt('purchase_receipt'),
  sale('sale'),
  saleCancelRestore('sale_cancel_restore'),
  adjustment('adjustment'),
  retired('retired'),
  lost('lost'),
  damageWriteoff('damage_writeoff');

  const StockMovementReason(this.dbValue);
  final String dbValue;

  static StockMovementReason fromDb(String value) => _fromDb(values, value);
}

enum OrderType {
  sale('sale'),
  rental('rental'),
  service('service');

  const OrderType(this.dbValue);
  final String dbValue;

  static OrderType fromDb(String value) => _fromDb(values, value);
}

enum OrderStatus {
  active('active'),
  completed('completed'),
  cancelled('cancelled');

  const OrderStatus(this.dbValue);
  final String dbValue;

  static OrderStatus fromDb(String value) => _fromDb(values, value);
}

enum DiscountType {
  fixed('fixed'),
  percent('percent');

  const DiscountType(this.dbValue);
  final String dbValue;

  static DiscountType fromDb(String value) => _fromDb(values, value);
}

enum OrderLineStage {
  booked('booked'),
  handedOver('handed_over'),
  returned('returned'),
  closed('closed'),
  cancelled('cancelled');

  const OrderLineStage(this.dbValue);
  final String dbValue;

  static OrderLineStage fromDb(String value) => _fromDb(values, value);
}

enum PieceCheckState {
  pending('pending'),
  ok('ok'),
  missing('missing'),
  damaged('damaged');

  const PieceCheckState(this.dbValue);
  final String dbValue;

  static PieceCheckState fromDb(String value) => _fromDb(values, value);
}

enum UnitConflictType {
  rentalOverlap('rental_overlap'),
  doubleSale('double_sale'),
  rentVsSale('rent_vs_sale');

  const UnitConflictType(this.dbValue);
  final String dbValue;

  static UnitConflictType fromDb(String value) => _fromDb(values, value);
}

enum ConflictStatus {
  open('open'),
  resolved('resolved');

  const ConflictStatus(this.dbValue);
  final String dbValue;

  static ConflictStatus fromDb(String value) => _fromDb(values, value);
}

enum LaundryPhase {
  prePickup('pre_pickup'),
  postReturn('post_return'),
  standalone('standalone');

  const LaundryPhase(this.dbValue);
  final String dbValue;

  static LaundryPhase fromDb(String value) => _fromDb(values, value);
}

enum CashSessionStatus {
  open('open'),
  closed('closed');

  const CashSessionStatus(this.dbValue);
  final String dbValue;

  static CashSessionStatus fromDb(String value) => _fromDb(values, value);
}

enum PaymentKind {
  payment('payment'),
  advance('advance'),
  depositIn('deposit_in'),
  damageDeduction('damage_deduction'),
  depositRefund('deposit_refund'),
  refund('refund');

  const PaymentKind(this.dbValue);
  final String dbValue;

  /// Whether `order_line_id` is required on this payment row.
  bool get requiresOrderLine =>
      this == depositIn || this == damageDeduction || this == depositRefund;

  static PaymentKind fromDb(String value) => _fromDb(values, value);
}

enum PaymentMethod {
  cash('cash'),
  vodafoneCash('vodafone_cash'),
  instapay('instapay'),
  bank('bank'),
  depositApplied('deposit_applied');

  const PaymentMethod(this.dbValue);
  final String dbValue;

  static PaymentMethod fromDb(String value) => _fromDb(values, value);
}

enum OutboxStatus {
  pending('pending'),
  syncing('syncing'),
  failed('failed'),
  done('done');

  const OutboxStatus(this.dbValue);
  final String dbValue;

  static OutboxStatus fromDb(String value) => _fromDb(values, value);
}

enum AttachmentUploadStatus {
  pending('pending'),
  uploading('uploading'),
  uploaded('uploaded'),
  failed('failed');

  const AttachmentUploadStatus(this.dbValue);
  final String dbValue;

  static AttachmentUploadStatus fromDb(String value) => _fromDb(values, value);
}

T _fromDb<T extends Enum>(List<T> values, String raw) {
  for (final value in values) {
    final dbValue = switch (value) {
      PermissionKey v => v.dbValue,
      DevicePlatform v => v.dbValue,
      PhysicalUnitStatus v => v.dbValue,
      StockMovementReason v => v.dbValue,
      OrderType v => v.dbValue,
      OrderStatus v => v.dbValue,
      DiscountType v => v.dbValue,
      OrderLineStage v => v.dbValue,
      PieceCheckState v => v.dbValue,
      UnitConflictType v => v.dbValue,
      ConflictStatus v => v.dbValue,
      LaundryPhase v => v.dbValue,
      CashSessionStatus v => v.dbValue,
      PaymentKind v => v.dbValue,
      PaymentMethod v => v.dbValue,
      OutboxStatus v => v.dbValue,
      AttachmentUploadStatus v => v.dbValue,
      _ => throw StateError('Unhandled enum type $T'),
    };
    if (dbValue == raw) {
      return value;
    }
  }
  throw ArgumentError.value(raw, 'raw', 'Unknown $T value');
}
