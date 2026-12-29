import '../../features/attachments/data/daos/attachment_dao.dart';
import '../../features/attachments/data/mappers/attachment_mapper.dart';
import '../../features/attachments/domain/entities/attachment_entity.dart';
import 'attachment_metadata_lookup.dart';

/// Drift-backed [AttachmentMetadataLookup] reusing [AttachmentDao].
class DriftAttachmentMetadataLookupImpl implements AttachmentMetadataLookup {
  const DriftAttachmentMetadataLookupImpl(this._dao);

  final AttachmentDao _dao;

  @override
  Future<AttachmentEntity?> findById(String attachmentId) async {
    try {
      final row = await _dao.getMetadataById(attachmentId);
      return row.toEntity();
    } on StateError {
      return null;
    }
  }
}
