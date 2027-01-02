/// Centralized constants for outbox RPC names, dependency keys, and sync
/// payload keys so repositories and mappers contain zero magic strings.
library;

/// Entity prefixes used in `local_outbox_ops.writes_json` / `needs_json`.
enum SyncEntity {
  customer('customer'),
  category('category'),
  color('color'),
  product('product'),
  variant('variant'),
  unit('unit'),
  stockMovement('stock_movement'),
  order('order'),
  orderLine('order_line'),
  pieceCheck('piece_check'),
  payment('payment'),
  cashSession('cash_session'),
  tailoringJob('tailoring_job'),
  laundryJob('laundry_job'),
  attachment('attachment'),
  employee('employee');

  const SyncEntity(this.prefix);
  final String prefix;

  String key(String id) => '$prefix:$id';
}

/// Canonical Supabase RPC names enqueued in `local_outbox_ops.rpc_name`.
abstract final class SyncRpcNames {
  static const upsertCustomer = 'upsert_customer';
  static const archiveCustomer = 'archive_customer';

  static const upsertProductCategory = 'upsert_product_category';
  static const upsertProductColor = 'upsert_product_color';
  static const upsertProduct = 'upsert_product';
  static const upsertProductVariant = 'upsert_product_variant';
  static const createPhysicalUnit = 'create_physical_unit';
  static const changeUnitStatus = 'change_unit_status';

  static const createOrder = 'create_order';
  static const handOverOrderLine = 'hand_over_order_line';
  static const returnOrderLine = 'return_order_line';
  static const cancelOrder = 'cancel_order';

  static const recordPayment = 'record_payment';

  static const openCashSession = 'open_cash_session';
  static const closeCashSession = 'close_cash_session';
  static const approveCashDifference = 'approve_cash_difference';

  static const upsertTailoringJob = 'upsert_tailoring_job';
  static const completeTailoringJob = 'complete_tailoring_job';
  static const upsertLaundryJob = 'upsert_laundry_job';
  static const completeLaundryJob = 'complete_laundry_job';

  static const upsertAttachmentMetadata = 'upsert_attachment_metadata';

  // Sync control & read-only cross-branch RPCs (not enqueued in local_outbox_ops)
  static const registerDevice = 'register_device';
  static const pullChanges = 'pull_changes';
  static const getOtherBranchUnitCounts = 'get_other_branch_unit_counts';
}

/// Canonical Supabase RPC parameter names.
abstract final class SyncRpcParams {
  static const operationId = 'p_operation_id';
  static const payload = 'p_payload';
  static const deviceId = 'p_device_id';
  static const name = 'p_name';
  static const platform = 'p_platform';
  static const lastPulledSeq = 'p_last_pulled_seq';
  static const branchId = 'p_branch_id';
  static const variantId = 'p_variant_id';
}

/// Parent-before-child table order returned by `pull_changes`.
abstract final class SyncTableNames {
  static const organizations = 'organizations';
  static const branches = 'branches';
  static const roles = 'roles';
  static const rolePermissions = 'role_permissions';
  static const employees = 'employees';
  static const productCategories = 'product_categories';
  static const productColors = 'product_colors';
  static const products = 'products';
  static const productVariants = 'product_variants';
  static const customers = 'customers';
  static const physicalUnits = 'physical_units';
  static const orders = 'orders';
  static const orderLines = 'order_lines';
  static const orderLinePieceChecks = 'order_line_piece_checks';
  static const unitConflicts = 'unit_conflicts';
  static const stockMovements = 'stock_movements';
  static const tailoringJobs = 'tailoring_jobs';
  static const laundryJobs = 'laundry_jobs';
  static const cashSessions = 'cash_sessions';
  static const payments = 'payments';
  static const attachments = 'attachments';

  /// Ordered so every foreign-key parent is inserted before its children.
  static const List<String> pullOrder = [
    organizations,
    branches,
    roles,
    rolePermissions,
    employees,
    productCategories,
    productColors,
    products,
    productVariants,
    customers,
    physicalUnits,
    orders,
    orderLines,
    orderLinePieceChecks,
    unitConflicts,
    stockMovements,
    tailoringJobs,
    laundryJobs,
    cashSessions,
    payments,
    attachments,
  ];
}

/// Canonical JSON keys shared across outbox payloads and Supabase RPC params.
abstract final class SyncPayloadKeys {
  // Common audit/tenancy
  static const id = 'id';
  static const orgId = 'org_id';
  static const branchId = 'branch_id';
  static const createdAt = 'created_at';
  static const editedAt = 'edited_at';
  static const archivedAt = 'archived_at';
  static const createdBy = 'created_by';
  static const updatedBy = 'updated_by';
  static const deviceId = 'device_id';
  static const note = 'note';

  // Customers
  static const name = 'name';
  static const nameSearch = 'name_search';
  static const primaryPhone = 'primary_phone';
  static const secondaryPhone = 'secondary_phone';
  static const notes = 'notes';
  static const measurementsJson = 'measurements_json';
  static const promoConsent = 'promo_consent';

  // Catalog
  static const nameAr = 'name_ar';
  static const nameEn = 'name_en';
  static const codePrefix = 'code_prefix';
  static const pieceChecklistJson = 'piece_checklist_json';
  static const code = 'code';
  static const categoryId = 'category_id';
  static const brand = 'brand';
  static const description = 'description';
  static const isRentable = 'is_rentable';
  static const purchasePrice = 'purchase_price';
  static const wholesalePrice = 'wholesale_price';
  static const salePrice = 'sale_price';
  static const rentalPrice = 'rental_price';
  static const defaultDeposit = 'default_deposit';
  static const productId = 'product_id';
  static const color = 'color';
  static const size = 'size';
  static const sku = 'sku';
  static const lowStockThreshold = 'low_stock_threshold';
  static const movementId = 'movement_id';
  static const variantId = 'variant_id';
  static const barcode = 'barcode';
  static const status = 'status';
  static const conditionNote = 'condition_note';
  static const physicalUnitId = 'physical_unit_id';
  static const reason = 'reason';

  // Orders
  static const orderId = 'order_id';
  static const orderLineId = 'order_line_id';
  static const customerId = 'customer_id';
  static const orderType = 'order_type';
  static const invoiceNumber = 'invoice_number';
  static const paperInvoiceRef = 'paper_invoice_ref';
  static const subtotal = 'subtotal';
  static const discountType = 'discount_type';
  static const discountValue = 'discount_value';
  static const discountAmount = 'discount_amount';
  static const totalAmount = 'total_amount';
  static const lineIds = 'line_ids';
  static const lines = 'lines';
  static const serviceDescription = 'service_description';
  static const unitPrice = 'unit_price';
  static const fittingDate = 'fitting_date';
  static const handoverDate = 'handover_date';
  static const returnDueDate = 'return_due_date';
  static const blockedFrom = 'blocked_from';
  static const blockedTo = 'blocked_to';
  static const securityDeposit = 'security_deposit';

  // Device registration & delta pull responses
  static const deviceNum = 'device_num';
  static const isRevoked = 'is_revoked';
  static const platform = 'platform';
  static const registeredAt = 'registered_at';
  static const upToSeq = 'up_to_seq';
  static const syncSeq = 'sync_seq';
  static const applied = 'applied';
  static const handoverDoneAt = 'handover_done_at';
  static const handoverBy = 'handover_by';
  static const damageFee = 'damage_fee';
  static const returnDoneAt = 'return_done_at';
  static const returnBy = 'return_by';
  static const cancelReason = 'cancel_reason';
  static const cancelledAt = 'cancelled_at';
  static const cancelledBy = 'cancelled_by';

  // Payments
  static const cashSessionId = 'cash_session_id';
  static const kind = 'kind';
  static const method = 'method';
  static const amount = 'amount';
  static const isReversal = 'is_reversal';
  static const reversesPaymentId = 'reverses_payment_id';
  static const reference = 'reference';
  static const recordedAt = 'recorded_at';

  // Cashbox
  static const employeeId = 'employee_id';
  static const openedAt = 'opened_at';
  static const openingCash = 'opening_cash';
  static const closedAt = 'closed_at';
  static const expectedCash = 'expected_cash';
  static const actualCash = 'actual_cash';
  static const diffAmount = 'diff_amount';
  static const diffNote = 'diff_note';
  static const diffApprovedBy = 'diff_approved_by';
  static const diffApprovedAt = 'diff_approved_at';

  // Workshop
  static const sendDate = 'send_date';
  static const expectedReturnDate = 'expected_return_date';
  static const cost = 'cost';
  static const phase = 'phase';

  // Attachments
  static const ownerType = 'owner_type';
  static const ownerId = 'owner_id';
  static const purpose = 'purpose';
  static const mimeType = 'mime_type';
  static const byteSize = 'byte_size';
}

