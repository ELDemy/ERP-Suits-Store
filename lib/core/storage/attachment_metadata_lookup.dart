import '../../features/attachments/domain/entities/attachment_entity.dart';

/// Narrow lookup contract so `AttachmentSyncService` can read attachment
/// metadata without depending directly on Drift or DAOs.
abstract interface class AttachmentMetadataLookup {
  Future<AttachmentEntity?> findById(String attachmentId);
}
