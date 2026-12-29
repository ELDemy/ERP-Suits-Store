import '../../../../core/database/transaction_runner.dart';
import '../../../../core/errors/errors.dart';
import '../../../../core/sync/outbox_writer.dart';
import '../../../../core/sync/sync_constants.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../domain/entities/attachment_entity.dart';
import '../../domain/params/attachment_params.dart';
import '../../domain/repositories/attachment_repository.dart';
import '../datasources/attachment_local_datasource.dart';
import '../mappers/attachment_mapper.dart';

class AttachmentRepositoryImpl implements AttachmentRepository {
  const AttachmentRepositoryImpl(
    this._transactions,
    this._local,
    this._outbox,
  );

  final TransactionRunner _transactions;
  final AttachmentLocalDataSource _local;
  final OutboxWriter _outbox;

  @override
  Future<Result<AttachmentEntity>> recordAttachment(
    ActingContext actor,
    RecordAttachmentParams params,
  ) =>
      safeCall(() {
        final now = actor.nowIso();
        final attachmentId = params.id ?? ActingContext.newId();
        final metadata = params.toMetadataEntity(
          id: attachmentId,
          actor: actor,
          now: now,
        );
        final localFile = params.toLocalFileEntity(
          attachmentId: attachmentId,
          now: now,
        );

        return _transactions.run(() async {
          final saved = await _local.insert(
            metadata: metadata,
            localFile: localFile,
            actor: actor,
          );
          await _outbox.enqueue(
            actor: actor,
            rpcName: SyncRpcNames.upsertAttachmentMetadata,
            includeBranch: params.branchScoped,
            writes: [SyncEntity.attachment.key(saved.id)],
            needs: ['${params.ownerType}:${params.ownerId}'],
            payload: saved.toSyncPayload(),
          );
          return saved;
        });
      });

  @override
  Future<Result<List<LocalAttachmentFileEntity>>> getPendingUploads() =>
      safeCall(_local.getPendingUploads);

  @override
  Future<Result<void>> updateUploadStatus(
    UpdateAttachmentUploadStatusParams params,
  ) =>
      safeCall(() => _transactions.run(() => _local.updateUploadStatus(params)));
}
