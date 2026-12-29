import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/database/app_database.dart';
import 'package:suits_store/core/database/drift_transaction_runner.dart';
import 'package:suits_store/core/domain/erp_enums.dart';
import 'package:suits_store/core/errors/errors.dart';
import 'package:suits_store/core/sync/local_sequence_service.dart';
import 'package:suits_store/core/sync/outbox_writer.dart';
import 'package:suits_store/core/sync/sync_metadata.dart';
import 'package:suits_store/features/attachments/data/datasources/attachment_local_datasource_impl.dart';
import 'package:suits_store/features/attachments/data/repositories/attachment_repository_impl.dart';
import 'package:suits_store/features/attachments/domain/params/attachment_params.dart';
import 'package:suits_store/features/attachments/domain/usecases/get_pending_attachment_uploads_usecase.dart';
import 'package:suits_store/features/attachments/domain/usecases/record_attachment_usecase.dart';
import 'package:suits_store/features/cashbox/data/datasources/cash_session_local_datasource_impl.dart';
import 'package:suits_store/features/cashbox/data/repositories/cash_session_repository_impl.dart';
import 'package:suits_store/features/cashbox/domain/params/cash_session_params.dart';
import 'package:suits_store/features/cashbox/domain/usecases/close_cash_session_usecase.dart';
import 'package:suits_store/features/cashbox/domain/usecases/open_cash_session_usecase.dart';
import 'package:suits_store/features/catalog/data/datasources/catalog_local_datasource_impl.dart';
import 'package:suits_store/features/catalog/data/repositories/catalog_repository_impl.dart';
import 'package:suits_store/features/catalog/domain/entities/catalog_entities.dart';
import 'package:suits_store/features/catalog/domain/params/catalog_params.dart';
import 'package:suits_store/features/catalog/domain/usecases/change_unit_status_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_category_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_physical_unit_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_product_usecase.dart';
import 'package:suits_store/features/catalog/domain/usecases/create_variant_usecase.dart';
import 'package:suits_store/features/customers/data/datasources/customer_local_datasource_impl.dart';
import 'package:suits_store/features/customers/data/repositories/customer_repository_impl.dart';
import 'package:suits_store/features/customers/domain/params/customer_params.dart';
import 'package:suits_store/features/customers/domain/usecases/archive_customer_usecase.dart';
import 'package:suits_store/features/customers/domain/usecases/create_customer_usecase.dart';
import 'package:suits_store/features/customers/domain/usecases/find_customers_by_phone_usecase.dart';
import 'package:suits_store/features/customers/domain/usecases/search_customers_usecase.dart';
import 'package:suits_store/features/orders/data/datasources/order_local_datasource_impl.dart';
import 'package:suits_store/features/orders/data/repositories/order_repository_impl.dart';
import 'package:suits_store/features/orders/domain/entities/order_entities.dart';
import 'package:suits_store/features/orders/domain/params/order_params.dart';
import 'package:suits_store/features/orders/domain/usecases/cancel_order_usecase.dart';
import 'package:suits_store/features/orders/domain/usecases/create_order_usecase.dart';
import 'package:suits_store/features/orders/domain/usecases/get_lines_needing_handover_review_usecase.dart';
import 'package:suits_store/features/orders/domain/usecases/hand_over_line_atomic_usecase.dart';
import 'package:suits_store/features/payments/data/datasources/payment_local_datasource_impl.dart';
import 'package:suits_store/features/payments/data/repositories/payment_repository_impl.dart';
import 'package:suits_store/features/payments/domain/usecases/get_line_deposit_held_usecase.dart';
import 'package:suits_store/features/workshop/data/datasources/workshop_job_local_datasource_impl.dart';
import 'package:suits_store/features/workshop/data/repositories/workshop_job_repository_impl.dart';
import 'package:suits_store/features/workshop/domain/params/workshop_job_params.dart';
import 'package:suits_store/features/workshop/domain/usecases/create_tailoring_job_usecase.dart';

void main() {
  late AppDatabase db;
  late CreateCustomerUseCase createCustomer;
  late ArchiveCustomerUseCase archiveCustomer;
  late FindCustomersByPhoneUseCase findCustomersByPhone;
  late SearchCustomersUseCase searchCustomers;
  late CreateCategoryUseCase createCategory;
  late CreateProductUseCase createProduct;
  late CreateVariantUseCase createVariant;
  late CreatePhysicalUnitUseCase createPhysicalUnit;
  late ChangeUnitStatusUseCase changeUnitStatus;
  late GetLineDepositHeldUseCase getLineDepositHeld;
  late CreateOrderUseCase createOrder;
  late HandOverLineAtomicUseCase handOverLine;
  late CancelOrderUseCase cancelOrder;
  late GetLinesNeedingHandoverReviewUseCase getHandoverReviews;
  late OpenCashSessionUseCase openCashSession;
  late CloseCashSessionUseCase closeCashSession;
  late CreateTailoringJobUseCase createTailoringJob;
  late RecordAttachmentUseCase recordAttachment;
  late GetPendingAttachmentUploadsUseCase getPendingUploads;
  late ActingContext actor;

  const orgId = 'org-1';
  const branchId = 'branch-1';
  const employeeId = 'emp-1';
  const deviceId = 'dev-1';
  final fixedNow = DateTime.utc(2026, 12, 29, 10, 0);

  setUp(() async {
    db = AppDatabase.inMemory();
    final tx = DriftTransactionRunner(db);
    final outbox = OutboxWriter(db);
    final sequences = LocalSequenceService(db);

    final customerRepo = CustomerRepositoryImpl(
      tx,
      CustomerLocalDataSourceImpl(db.customerDao),
      outbox,
    );
    final catalogRepo = CatalogRepositoryImpl(
      tx,
      CatalogLocalDataSourceImpl(db.catalogDao),
      outbox,
      sequences,
    );
    final paymentRepo = PaymentRepositoryImpl(
      tx,
      PaymentLocalDataSourceImpl(db.paymentDao),
      outbox,
    );
    final orderRepo = OrderRepositoryImpl(
      tx,
      OrderLocalDataSourceImpl(db.orderDao),
      outbox,
      sequences,
      paymentRepo,
    );
    final cashRepo = CashSessionRepositoryImpl(
      tx,
      CashSessionLocalDataSourceImpl(db.cashSessionDao),
      outbox,
    );
    final workshopRepo = WorkshopJobRepositoryImpl(
      tx,
      WorkshopJobLocalDataSourceImpl(db.workshopJobDao),
      outbox,
      orderRepo,
    );
    final attachmentRepo = AttachmentRepositoryImpl(
      tx,
      AttachmentLocalDataSourceImpl(db.attachmentDao),
      outbox,
    );

    createCustomer = CreateCustomerUseCase(customerRepo);
    archiveCustomer = ArchiveCustomerUseCase(customerRepo);
    findCustomersByPhone = FindCustomersByPhoneUseCase(customerRepo);
    searchCustomers = SearchCustomersUseCase(customerRepo);
    createCategory = CreateCategoryUseCase(catalogRepo);
    createProduct = CreateProductUseCase(catalogRepo);
    createVariant = CreateVariantUseCase(catalogRepo);
    createPhysicalUnit = CreatePhysicalUnitUseCase(catalogRepo);
    changeUnitStatus = ChangeUnitStatusUseCase(catalogRepo);
    getLineDepositHeld = GetLineDepositHeldUseCase(paymentRepo);
    createOrder = CreateOrderUseCase(orderRepo);
    handOverLine = HandOverLineAtomicUseCase(orderRepo);
    cancelOrder = CancelOrderUseCase(orderRepo);
    getHandoverReviews = GetLinesNeedingHandoverReviewUseCase(orderRepo);
    openCashSession = OpenCashSessionUseCase(cashRepo);
    closeCashSession = CloseCashSessionUseCase(cashRepo);
    createTailoringJob = CreateTailoringJobUseCase(workshopRepo);
    recordAttachment = RecordAttachmentUseCase(attachmentRepo);
    getPendingUploads = GetPendingAttachmentUploadsUseCase(attachmentRepo);

    actor = ActingContext(
      orgId: orgId,
      branchId: branchId,
      employeeId: employeeId,
      deviceId: deviceId,
      clock: () => fixedNow,
    );

    final iso = fixedNow.toIso8601String();
    await db.into(db.organizations).insert(
          OrganizationsCompanion.insert(
            id: orgId,
            name: 'Five Star',
            createdAt: iso,
            editedAt: iso,
          ),
        );
    await db.into(db.branches).insert(
          BranchesCompanion.insert(
            id: branchId,
            orgId: orgId,
            branchNum: 1,
            name: 'Main',
            createdAt: iso,
            editedAt: iso,
          ),
        );
    await db.into(db.roles).insert(
          RolesCompanion.insert(
            id: 'role-owner',
            orgId: orgId,
            nameAr: 'مالك',
            nameEn: 'Owner',
            createdAt: iso,
            editedAt: iso,
          ),
        );
    await db.into(db.employees).insert(
          EmployeesCompanion.insert(
            id: employeeId,
            orgId: orgId,
            branchId: branchId,
            roleId: 'role-owner',
            name: 'Owner',
            createdAt: iso,
            editedAt: iso,
          ),
        );
    await db.into(db.localSyncState).insert(
          LocalSyncStateCompanion.insert(
            orgId: orgId,
            deviceId: deviceId,
            deviceNum: 2,
          ),
        );
  });

  tearDown(() => db.close());

  Future<PhysicalUnitEntity> seedSuitUnit({String? manualBarcode}) async {
    final category = (await createCategory(
      actor,
      const CreateCategoryParams(
        nameAr: 'بدل',
        nameEn: 'Suits',
        codePrefix: 'SUIT',
      ),
    ))
        .dataOrNull!;
    final product = (await createProduct(
      actor,
      CreateProductParams(
        categoryId: category.id,
        name: 'بدلة كحلي',
        salePrice: 500000,
        isRentable: true,
        rentalPrice: 150000,
        defaultDeposit: 50000,
      ),
    ))
        .dataOrNull!;
    final variant = (await createVariant(
      actor,
      CreateVariantParams(productId: product.id, color: 'Navy', size: '52'),
    ))
        .dataOrNull!;
    return (await createPhysicalUnit(
      actor,
      CreatePhysicalUnitParams(
        variantId: variant.id,
        branchNum: 1,
        manualBarcode: manualBarcode,
        autoCategoryPrefix: 'SUIT',
        autoVariantCode: 'NV52',
      ),
    ))
        .dataOrNull!;
  }

  test('customers usecases normalize Arabic search, archive, and queue outbox', () async {
    final created = (await createCustomer(
      actor,
      const CreateCustomerParams(
        name: 'أحمد إبراهيم محمد',
        primaryPhone: '٠١٠٩٧٦٦٢٢١٢',
      ),
    ))
        .dataOrNull!;
    expect(created.primaryPhone, '01097662212');
    expect((await findCustomersByPhone(orgId, '01097662212')).dataOrNull, hasLength(1));
    expect((await searchCustomers(orgId, 'احمد ابراهيم')).dataOrNull, hasLength(1));

    await archiveCustomer(actor: actor, customerId: created.id);
    expect((await findCustomersByPhone(orgId, '01097662212')).dataOrNull, isEmpty);
    expect(await db.select(db.localOutboxOps).get(), hasLength(2));
  });

  test('catalog returns DuplicateBarcodeError and audits status changes via DAO', () async {
    final unit = await seedSuitUnit(manualBarcode: 'SUIT-001');
    final dup = await createPhysicalUnit(
      actor,
      CreatePhysicalUnitParams(
        variantId: unit.variantId,
        branchNum: 1,
        manualBarcode: 'suit-001',
      ),
    );
    expect(dup.errorOrNull, isA<DuplicateBarcodeError>());

    await changeUnitStatus(
      actor,
      ChangeUnitStatusParams(
        physicalUnitId: unit.id,
        newStatus: PhysicalUnitStatus.damagedOutOfService,
        reason: StockMovementReason.damageWriteoff,
        note: 'Torn sleeve',
      ),
    );
    final movements = await db.catalogDao.getMovementsForUnit(unit.id);
    expect(movements.map((m) => m.reason).toSet(), {
      'purchase_receipt',
      'damage_writeoff',
    });
  });

  test('rental returns RentalOverlapError, syncs workshop dates, and cancels', () async {
    final customer = (await createCustomer(
      actor,
      const CreateCustomerParams(name: 'كريم حسن', primaryPhone: '01112345678'),
    ))
        .dataOrNull!;
    final unit = await seedSuitUnit();
    final first = (await createOrder(
      actor,
      CreateOrderParams(
        branchNum: 1,
        customerId: customer.id,
        orderType: OrderType.rental,
        lines: [
          NewOrderLineInput(
            physicalUnitId: unit.id,
            unitPrice: 150000,
            securityDeposit: 50000,
            handoverDate: DateTime.utc(2026, 12, 10),
            returnDueDate: DateTime.utc(2026, 12, 12),
            pieceChecklist: const [('jacket', 'جاكت'), ('pants', 'بنطلون')],
          ),
        ],
      ),
    ))
        .dataOrNull!;
    final firstLine = first.lines.single;
    expect(firstLine.blockedFrom, '2026-12-10');
    expect(firstLine.blockedTo, '2026-12-14');

    final overlap = await createOrder(
      actor,
      CreateOrderParams(
        branchNum: 1,
        customerId: customer.id,
        orderType: OrderType.rental,
        lines: [
          NewOrderLineInput(
            physicalUnitId: unit.id,
            unitPrice: 150000,
            handoverDate: DateTime.utc(2026, 12, 14),
            returnDueDate: DateTime.utc(2026, 12, 16),
          ),
        ],
      ),
    );
    expect(overlap.errorOrNull, isA<RentalOverlapError>());

    await createTailoringJob(
      actor,
      CreateTailoringJobParams(
        orderLineId: firstLine.id,
        physicalUnitId: unit.id,
        sendDate: DateTime.utc(2026, 12, 8),
      ),
    );
    final updatedLine = await db.orderDao.getOrderLineById(firstLine.id);
    expect(updatedLine.blockedFrom, '2026-12-08');

    await cancelOrder(
      actor,
      CancelOrderParams(orderId: first.order.id, reason: 'Customer rescheduled'),
    );
    final second = (await createOrder(
      actor,
      CreateOrderParams(
        branchNum: 1,
        customerId: customer.id,
        orderType: OrderType.rental,
        lines: [
          NewOrderLineInput(
            physicalUnitId: unit.id,
            unitPrice: 150000,
            handoverDate: DateTime.utc(2026, 12, 14),
            returnDueDate: DateTime.utc(2026, 12, 16),
          ),
        ],
      ),
    ))
        .dataOrNull!;
    expect(second.order.invoiceNumber, '01002000002');
  });

  test('atomic handover gate returns HandoverGateError and rolls back cleanly', () async {
    final customer = (await createCustomer(
      actor,
      const CreateCustomerParams(name: 'يوسف عادل', primaryPhone: '01212345678'),
    ))
        .dataOrNull!;
    final unit = await seedSuitUnit();
    final session = (await openCashSession(
      actor,
      const OpenCashSessionParams(openingCash: 100000),
    ))
        .dataOrNull!;
    final created = (await createOrder(
      actor,
      CreateOrderParams(
        branchNum: 1,
        customerId: customer.id,
        orderType: OrderType.rental,
        initialAdvanceAmount: 50000,
        initialAdvanceMethod: PaymentMethod.cash,
        cashSessionId: session.id,
        lines: [
          NewOrderLineInput(
            physicalUnitId: unit.id,
            unitPrice: 150000,
            securityDeposit: 50000,
            handoverDate: DateTime.utc(2026, 12, 20),
            returnDueDate: DateTime.utc(2026, 12, 22),
          ),
        ],
      ),
    ))
        .dataOrNull!;
    final line = created.lines.single;

    final blocked = await handOverLine(
      actor,
      HandOverLineParams(
        orderLineId: line.id,
        collectDepositAmount: 50000,
        cashSessionId: session.id,
      ),
    );
    expect(blocked.errorOrNull, isA<HandoverGateError>());
    expect((await getLineDepositHeld(line.id)).dataOrNull, 0);

    final handedOver = (await handOverLine(
      actor,
      HandOverLineParams(
        orderLineId: line.id,
        collectBalanceAmount: 100000,
        balanceMethod: PaymentMethod.instapay,
        collectDepositAmount: 50000,
        depositMethod: PaymentMethod.cash,
        cashSessionId: session.id,
      ),
    ))
        .dataOrNull!;
    expect(handedOver.stage, OrderLineStage.handedOver);

    final closed = (await closeCashSession(
      actor,
      CloseCashSessionParams(
        sessionId: session.id,
        actualCash: 195000,
        diffNote: 'Short 50 EGP',
      ),
    ))
        .dataOrNull!;
    expect(closed.expectedCash, 200000);
    expect(closed.diffAmount, -5000);
    expect((await getHandoverReviews(orgId)).dataOrNull, isEmpty);
  });

  test('attachment writes synced metadata and device-only queue atomically', () async {
    final customer = (await createCustomer(
      actor,
      const CreateCustomerParams(name: 'مصطفى سامي', primaryPhone: '01512345678'),
    ))
        .dataOrNull!;
    final meta = (await recordAttachment(
      actor,
      RecordAttachmentParams(
        ownerType: 'customer',
        ownerId: customer.id,
        purpose: 'id_photo',
        localPath: '/app/files/id.jpg',
        mimeType: 'image/jpeg',
        byteSize: 20480,
        branchScoped: false,
      ),
    ))
        .dataOrNull!;
    final queue = (await getPendingUploads()).dataOrNull!;
    expect(queue.single.attachmentId, meta.id);
    expect(meta.branchId, isNull);
  });
}
