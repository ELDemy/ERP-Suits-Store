import '../../../../core/database/transaction_runner.dart';
import '../../../../core/domain/availability_rules.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../../orders/domain/repositories/order_repository.dart';
import '../../domain/entities/workshop_job_entities.dart';
import '../../domain/params/workshop_job_params.dart';
import '../../domain/repositories/workshop_job_repository.dart';
import '../datasources/workshop_job_local_datasource.dart';
import '../mappers/workshop_job_mapper.dart';

class WorkshopJobRepositoryImpl implements WorkshopJobRepository {
  const WorkshopJobRepositoryImpl(
    this._transactions,
    this._local,
    this._outbox,
    this._orders,
  );

  final TransactionRunner _transactions;
  final WorkshopJobLocalDataSource _local;
  final OutboxWriter _outbox;
  final OrderRepository _orders;

  @override
  Future<Result<TailoringJobEntity>> createTailoringJob(
    ActingContext actor,
    CreateTailoringJobParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final job = TailoringJobEntity(
          id: params.id ?? ActingContext.newId(),
          orgId: actor.orgId,
          branchId: actor.branchId,
          orderLineId: params.orderLineId,
          physicalUnitId: params.physicalUnitId,
          customerId: params.customerId,
          itemDescription: params.itemDescription,
          tailorName: params.tailorName,
          measurementsJson: params.measurementsJson,
          alterationNotes: params.alterationNotes,
          sendDate: params.sendDate == null
              ? null
              : formatIsoDate(params.sendDate!),
          expectedReturnDate: params.expectedReturnDate == null
              ? null
              : formatIsoDate(params.expectedReturnDate!),
          cost: params.cost,
        );

        return _transactions.run(() async {
          final saved = await _local.insertTailoringJob(
            job,
            actor: actor,
            now: now,
          );
          if (params.orderLineId != null) {
            final res = await _orders.recalculateLineBlockingInterval(
              params.orderLineId!,
            );
            if (res case Failure(:final error)) throw error;
          }
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.upsertTailoringJob,
            writes: [SyncEntity.tailoringJob.key(saved.id)],
            needs: [
              if (params.orderLineId != null)
                SyncEntity.orderLine.key(params.orderLineId!),
              if (params.physicalUnitId != null)
                SyncEntity.unit.key(params.physicalUnitId!),
              if (params.customerId != null)
                SyncEntity.customer.key(params.customerId!),
            ],
            payload: saved.toSyncPayload(editedAt: now),
          );
          return saved;
        });
      });

  @override
  Future<Result<void>> markTailoringReturned({
    required ActingContext actor,
    required String jobId,
  }) =>
      safeCall(() {
        final now = actor.nowIso();
        return _transactions.run(() async {
          final job = await _local.findTailoringJobById(
            orgId: actor.orgId,
            id: jobId,
          );
          if (job == null) {
            throw NotFoundError(entity: AppEntityType.tailoringJob, id: jobId);
          }
          await _local.markTailoringReturned(
            jobId: jobId,
            actor: actor,
            now: now,
          );
          if (job.orderLineId != null) {
            final res = await _orders.recalculateLineBlockingInterval(
              job.orderLineId!,
            );
            if (res case Failure(:final error)) throw error;
          }
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.completeTailoringJob,
            writes: [SyncEntity.tailoringJob.key(jobId)],
            payload: {
              SyncPayloadKeys.id: jobId,
              SyncPayloadKeys.returnDoneAt: now,
              SyncPayloadKeys.editedAt: now,
            },
          );
        });
      });

  @override
  Future<Result<LaundryJobEntity>> createLaundryJob(
    ActingContext actor,
    CreateLaundryJobParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final job = LaundryJobEntity(
          id: params.id ?? ActingContext.newId(),
          orgId: actor.orgId,
          branchId: actor.branchId,
          orderLineId: params.orderLineId,
          physicalUnitId: params.physicalUnitId,
          customerId: params.customerId,
          itemDescription: params.itemDescription,
          laundryName: params.laundryName,
          phase: params.phase,
          sendDate: params.sendDate == null
              ? null
              : formatIsoDate(params.sendDate!),
          expectedReturnDate: params.expectedReturnDate == null
              ? null
              : formatIsoDate(params.expectedReturnDate!),
          notes: params.notes,
        );

        return _transactions.run(() async {
          final saved = await _local.insertLaundryJob(
            job,
            actor: actor,
            now: now,
          );
          if (params.orderLineId != null) {
            final res = await _orders.recalculateLineBlockingInterval(
              params.orderLineId!,
            );
            if (res case Failure(:final error)) throw error;
          }
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.upsertLaundryJob,
            writes: [SyncEntity.laundryJob.key(saved.id)],
            needs: [
              if (params.orderLineId != null)
                SyncEntity.orderLine.key(params.orderLineId!),
              if (params.physicalUnitId != null)
                SyncEntity.unit.key(params.physicalUnitId!),
              if (params.customerId != null)
                SyncEntity.customer.key(params.customerId!),
            ],
            payload: saved.toSyncPayload(editedAt: now),
          );
          return saved;
        });
      });

  @override
  Future<Result<void>> markLaundryReturned({
    required ActingContext actor,
    required String jobId,
  }) =>
      safeCall(() {
        final now = actor.nowIso();
        return _transactions.run(() async {
          final job = await _local.findLaundryJobById(
            orgId: actor.orgId,
            id: jobId,
          );
          if (job == null) {
            throw NotFoundError(entity: AppEntityType.laundryJob, id: jobId);
          }
          await _local.markLaundryReturned(
            jobId: jobId,
            actor: actor,
            now: now,
          );
          if (job.orderLineId != null) {
            final res = await _orders.recalculateLineBlockingInterval(
              job.orderLineId!,
            );
            if (res case Failure(:final error)) throw error;
          }
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.completeLaundryJob,
            writes: [SyncEntity.laundryJob.key(jobId)],
            payload: {
              SyncPayloadKeys.id: jobId,
              SyncPayloadKeys.returnDoneAt: now,
              SyncPayloadKeys.editedAt: now,
            },
          );
        });
      });
}
