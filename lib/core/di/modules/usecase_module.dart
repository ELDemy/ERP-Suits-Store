import 'package:get_it/get_it.dart';

import '../../../features/attachments/domain/repositories/attachment_repository.dart';
import '../../../features/attachments/domain/usecases/get_pending_attachment_uploads_usecase.dart';
import '../../../features/attachments/domain/usecases/record_attachment_usecase.dart';
import '../../../features/attachments/domain/usecases/update_attachment_upload_status_usecase.dart';
import '../../../features/auth/domain/repositories/auth_repository.dart';
import '../../../features/auth/domain/usecases/restore_session_usecase.dart';
import '../../../features/auth/domain/usecases/sign_in_with_email_usecase.dart';
import '../../../features/auth/domain/usecases/sign_in_with_username_usecase.dart';
import '../../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../../features/cashbox/domain/repositories/cash_session_repository.dart';
import '../../../features/cashbox/domain/usecases/approve_cash_difference_usecase.dart';
import '../../../features/cashbox/domain/usecases/close_cash_session_usecase.dart';
import '../../../features/cashbox/domain/usecases/compute_expected_cash_usecase.dart';
import '../../../features/cashbox/domain/usecases/open_cash_session_usecase.dart';
import '../../../features/catalog/domain/repositories/catalog_repository.dart';
import '../../../features/catalog/domain/usecases/archive_product_usecase.dart';
import '../../../features/catalog/domain/usecases/archive_variant_usecase.dart';
import '../../../features/catalog/domain/usecases/change_unit_status_usecase.dart';
import '../../../features/catalog/domain/usecases/create_category_usecase.dart';
import '../../../features/catalog/domain/usecases/create_color_usecase.dart';
import '../../../features/catalog/domain/usecases/create_physical_unit_usecase.dart';
import '../../../features/catalog/domain/usecases/create_product_usecase.dart';
import '../../../features/catalog/domain/usecases/create_variant_usecase.dart';
import '../../../features/catalog/domain/usecases/find_unit_by_barcode_usecase.dart';
import '../../../features/catalog/domain/usecases/get_available_units_for_variant_usecase.dart';
import '../../../features/catalog/domain/usecases/get_other_branch_unit_counts_usecase.dart';
import '../../../features/catalog/domain/usecases/get_unit_movements_usecase.dart';
import '../../../features/catalog/domain/usecases/get_variant_details_usecase.dart';
import '../../../features/catalog/domain/usecases/list_categories_usecase.dart';
import '../../../features/catalog/domain/usecases/list_colors_usecase.dart';
import '../../../features/catalog/domain/usecases/list_variant_cards_usecase.dart';
import '../../../features/catalog/domain/usecases/seed_starter_catalog_usecase.dart';
import '../../../features/catalog/domain/usecases/update_product_usecase.dart';
import '../../../features/catalog/domain/usecases/update_variant_usecase.dart';
import '../../../features/customers/domain/repositories/customer_repository.dart';
import '../../../features/customers/domain/usecases/archive_customer_usecase.dart';
import '../../../features/customers/domain/usecases/create_customer_usecase.dart';
import '../../../features/customers/domain/usecases/find_customers_by_phone_usecase.dart';
import '../../../features/customers/domain/usecases/search_customers_usecase.dart';
import '../../../features/customers/domain/usecases/update_customer_usecase.dart';
import '../../../features/orders/domain/repositories/order_repository.dart';
import '../../../features/orders/domain/usecases/cancel_order_usecase.dart';
import '../../../features/orders/domain/usecases/create_order_usecase.dart';
import '../../../features/orders/domain/usecases/get_lines_needing_handover_review_usecase.dart';
import '../../../features/orders/domain/usecases/hand_over_line_atomic_usecase.dart';
import '../../../features/orders/domain/usecases/recalculate_line_blocking_interval_usecase.dart';
import '../../../features/orders/domain/usecases/return_rental_line_usecase.dart';
import '../../../features/payments/domain/repositories/payment_repository.dart';
import '../../../features/payments/domain/usecases/get_line_deposit_held_usecase.dart';
import '../../../features/payments/domain/usecases/get_order_financial_summary_usecase.dart';
import '../../../features/payments/domain/usecases/get_order_payments_usecase.dart';
import '../../../features/payments/domain/usecases/record_payment_usecase.dart';
import '../../../features/workshop/domain/repositories/workshop_job_repository.dart';
import '../../../features/workshop/domain/usecases/create_laundry_job_usecase.dart';
import '../../../features/workshop/domain/usecases/create_tailoring_job_usecase.dart';
import '../../../features/workshop/domain/usecases/mark_laundry_returned_usecase.dart';
import '../../../features/workshop/domain/usecases/mark_tailoring_returned_usecase.dart';
import '../../../features/sync/domain/usecases/get_sync_status_usecase.dart';
import '../../../features/sync/domain/usecases/register_device_usecase.dart';
import '../../../features/sync/domain/usecases/run_full_sync_usecase.dart';
import '../../storage/attachment_sync_service.dart';
import '../../storage/media_capture_service.dart';
import '../../storage/media_capture_service_impl.dart';
import '../../sync/sync_engine.dart';
import '../../sync/sync_local_store.dart';

/// Registers single-method UseCases (Cubits import only UseCases).
void registerUseCaseModule(GetIt container) {
  // Customers
  container.registerFactory(
    () => CreateCustomerUseCase(container<CustomerRepository>()),
  );
  container.registerFactory(
    () => UpdateCustomerUseCase(container<CustomerRepository>()),
  );
  container.registerFactory(
    () => ArchiveCustomerUseCase(container<CustomerRepository>()),
  );
  container.registerFactory(
    () => FindCustomersByPhoneUseCase(container<CustomerRepository>()),
  );
  container.registerFactory(
    () => SearchCustomersUseCase(container<CustomerRepository>()),
  );

  // Catalog
  container.registerFactory(
    () => CreateCategoryUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => ListCategoriesUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => CreateColorUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => ListColorsUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => CreateProductUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => UpdateProductUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => ArchiveProductUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => CreateVariantUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => UpdateVariantUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => ArchiveVariantUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => ListVariantCardsUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => GetVariantDetailsUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => CreatePhysicalUnitUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => ChangeUnitStatusUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => FindUnitByBarcodeUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => GetAvailableUnitsForVariantUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => GetOtherBranchUnitCountsUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => GetUnitMovementsUseCase(container<CatalogRepository>()),
  );
  container.registerFactory(
    () => SeedStarterCatalogUseCase(container<CatalogRepository>()),
  );

  // Payments
  container.registerFactory(
    () => RecordPaymentUseCase(container<PaymentRepository>()),
  );
  container.registerFactory(
    () => GetOrderPaymentsUseCase(container<PaymentRepository>()),
  );
  container.registerFactory(
    () => GetOrderFinancialSummaryUseCase(container<PaymentRepository>()),
  );
  container.registerFactory(
    () => GetLineDepositHeldUseCase(container<PaymentRepository>()),
  );

  // Orders
  container.registerFactory(
    () => CreateOrderUseCase(container<OrderRepository>()),
  );
  container.registerFactory(
    () => HandOverLineAtomicUseCase(container<OrderRepository>()),
  );
  container.registerFactory(
    () => ReturnRentalLineUseCase(container<OrderRepository>()),
  );
  container.registerFactory(
    () => CancelOrderUseCase(container<OrderRepository>()),
  );
  container.registerFactory(
    () => RecalculateLineBlockingIntervalUseCase(container<OrderRepository>()),
  );
  container.registerFactory(
    () => GetLinesNeedingHandoverReviewUseCase(container<OrderRepository>()),
  );

  // Cashbox
  container.registerFactory(
    () => OpenCashSessionUseCase(container<CashSessionRepository>()),
  );
  container.registerFactory(
    () => ComputeExpectedCashUseCase(container<CashSessionRepository>()),
  );
  container.registerFactory(
    () => CloseCashSessionUseCase(container<CashSessionRepository>()),
  );
  container.registerFactory(
    () => ApproveCashDifferenceUseCase(container<CashSessionRepository>()),
  );

  // Workshop
  container.registerFactory(
    () => CreateTailoringJobUseCase(container<WorkshopJobRepository>()),
  );
  container.registerFactory(
    () => MarkTailoringReturnedUseCase(container<WorkshopJobRepository>()),
  );
  container.registerFactory(
    () => CreateLaundryJobUseCase(container<WorkshopJobRepository>()),
  );
  container.registerFactory(
    () => MarkLaundryReturnedUseCase(container<WorkshopJobRepository>()),
  );

  // Attachments
  container.registerFactory(
    () => RecordAttachmentUseCase(container<AttachmentRepository>()),
  );
  container.registerFactory(
    () => GetPendingAttachmentUploadsUseCase(container<AttachmentRepository>()),
  );
  container.registerFactory(
    () =>
        UpdateAttachmentUploadStatusUseCase(container<AttachmentRepository>()),
  );
  container.registerLazySingleton<MediaCaptureService>(
    () => MediaCaptureServiceImpl(
      recordAttachment: container<RecordAttachmentUseCase>(),
    ),
  );

  // Auth
  container.registerFactory(
    () => RestoreSessionUseCase(container<AuthRepository>()),
  );
  container.registerFactory(
    () => SignInWithEmailUseCase(container<AuthRepository>()),
  );
  container.registerFactory(
    () => SignInWithUsernameUseCase(container<AuthRepository>()),
  );
  container.registerFactory(
    () => SignOutUseCase(container<AuthRepository>()),
  );

  // Sync
  container.registerFactory(
    () => GetSyncStatusUseCase(container<SyncLocalStore>()),
  );
  container.registerFactory(
    () => RegisterDeviceUseCase(
      container.isRegistered<SyncEngine>() ? container<SyncEngine>() : null,
    ),
  );
  container.registerFactory(
    () => RunFullSyncUseCase(
      syncEngine:
          container.isRegistered<SyncEngine>() ? container<SyncEngine>() : null,
      attachmentSyncService: container.isRegistered<AttachmentSyncService>()
          ? container<AttachmentSyncService>()
          : null,
    ),
  );
}

