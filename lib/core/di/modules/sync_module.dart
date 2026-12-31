import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../features/attachments/data/daos/attachment_dao.dart';
import '../../../features/attachments/domain/repositories/attachment_repository.dart';
import '../../database/app_database.dart';
import '../../storage/attachment_cache_policy.dart';
import '../../storage/attachment_metadata_lookup.dart';
import '../../storage/attachment_presign_service.dart';
import '../../storage/attachment_sync_service.dart';
import '../../storage/attachment_transfer_client.dart';
import '../../storage/drift_attachment_metadata_lookup_impl.dart';
import '../../storage/io_attachment_transfer_client_impl.dart';
import '../../storage/supabase_attachment_presign_service_impl.dart';
import '../../sync/drift_sync_local_store_impl.dart';
import '../../sync/flutter_secure_token_storage.dart';
import '../../sync/secure_token_storage.dart';
import '../../sync/supabase_sync_remote_datasource_impl.dart';
import '../../sync/sync_engine.dart';
import '../../sync/sync_local_store.dart';
import '../../sync/sync_remote_datasource.dart';

void registerSyncModule(
  GetIt container, {
  SupabaseClient? supabaseClient,
  SecureTokenStorage? tokenStorage,
}) {
  container.registerLazySingleton<SecureTokenStorage>(
    () => tokenStorage ?? const FlutterSecureTokenStorage(),
  );
  container.registerLazySingleton<SyncLocalStore>(
    () => DriftSyncLocalStoreImpl(container<AppDatabase>()),
  );
  container.registerLazySingleton<AttachmentCachePolicy>(
    AttachmentCachePolicy.new,
  );
  container.registerLazySingleton<AttachmentTransferClient>(
    IoAttachmentTransferClientImpl.new,
  );
  container.registerLazySingleton<AttachmentMetadataLookup>(
    () => DriftAttachmentMetadataLookupImpl(container<AttachmentDao>()),
  );
  if (supabaseClient != null) {
    container.registerLazySingleton<SyncRemoteDataSource>(
      () => SupabaseSyncRemoteDataSourceImpl(supabaseClient),
    );
    container.registerLazySingleton<SyncEngine>(
      () => SyncEngine(
        remote: container<SyncRemoteDataSource>(),
        local: container<SyncLocalStore>(),
      ),
    );
    container.registerLazySingleton<AttachmentPresignService>(
      () => SupabaseAttachmentPresignServiceImpl(supabaseClient),
    );
    container.registerLazySingleton<AttachmentSyncService>(
      () => AttachmentSyncService(
        repository: container<AttachmentRepository>(),
        metadataLookup: container<AttachmentMetadataLookup>(),
        presignService: container<AttachmentPresignService>(),
        transferClient: container<AttachmentTransferClient>(),
      ),
    );
  }
}
