import '../../../../core/database/transaction_runner.dart';
import '../../../../core/domain/arabic_text.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/params/customer_params.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_local_datasource.dart';
import '../mappers/customer_mapper.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  const CustomerRepositoryImpl(
    this._transactions,
    this._local,
    this._outbox,
  );

  final TransactionRunner _transactions;
  final CustomerLocalDataSource _local;
  final OutboxWriter _outbox;

  @override
  Future<Result<CustomerEntity>> createCustomer(
    ActingContext actor,
    CreateCustomerParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final entity = params.toEntity(
          id: params.id ?? ActingContext.newId(),
          actor: actor,
          now: now,
        );
        if (entity.name.isEmpty || entity.primaryPhone.isEmpty) {
          throw ValidationError.requiredField;
        }
        return _transactions.run(() async {
          final saved = await _local.insert(entity);
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.upsertCustomer,
            includeBranch: false,
            writes: [SyncEntity.customer.key(saved.id)],
            payload: saved.toSyncPayload(),
          );
          return saved;
        });
      });

  @override
  Future<Result<void>> updateCustomer(
    ActingContext actor,
    UpdateCustomerParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        return _transactions.run(() async {
          final existing = await _local.findById(
            orgId: actor.orgId,
            id: params.customerId,
          );
          if (existing == null) {
            throw NotFoundError(
              entity: AppEntityType.customer,
              id: params.customerId,
            );
          }
          final updated = existing.mergeWith(params, actor: actor, now: now);
          await _local.update(updated);
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.upsertCustomer,
            includeBranch: false,
            writes: [SyncEntity.customer.key(updated.id)],
            payload: updated.toSyncPayload(),
          );
        });
      });

  @override
  Future<Result<void>> archiveCustomer({
    required ActingContext actor,
    required String customerId,
  }) =>
      safeCall(() {
        final now = actor.nowIso();
        return _transactions.run(() async {
          final existing = await _local.findById(
            orgId: actor.orgId,
            id: customerId,
          );
          if (existing == null) {
            throw NotFoundError(
              entity: AppEntityType.customer,
              id: customerId,
            );
          }
          await _local.archive(
            customerId: customerId,
            actor: actor,
            archivedAt: now,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.archiveCustomer,
            includeBranch: false,
            writes: [SyncEntity.customer.key(customerId)],
            payload: {
              SyncPayloadKeys.id: customerId,
              SyncPayloadKeys.orgId: actor.orgId,
              SyncPayloadKeys.archivedAt: now,
              SyncPayloadKeys.editedAt: now,
              SyncPayloadKeys.updatedBy: actor.employeeId,
            },
          );
        });
      });

  @override
  Future<Result<List<CustomerEntity>>> findByPhone(
    String orgId,
    String rawPhone,
  ) =>
      safeCall(() async {
        final normalized = normalizeToWesternDigits(rawPhone.trim());
        if (normalized.isEmpty) return const [];
        return _local.findByPhone(orgId: orgId, normalizedPhone: normalized);
      });

  @override
  Future<Result<List<CustomerEntity>>> search(String orgId, String rawQuery) =>
      safeCall(() {
        final q = normalizeArabicSearch(rawQuery);
        return q.isEmpty
            ? _local.listActive(orgId)
            : _local.searchActive(orgId: orgId, normalizedQuery: q);
      });
}
