import 'package:supabase_flutter/supabase_flutter.dart';

import 'secure_token_storage.dart';

/// Bridges Supabase's [LocalStorage] hook to [SecureTokenStorage] so cloud
/// refresh tokens stay in OS-encrypted storage (never plain SharedPreferences).
class SupabaseSecureLocalStorage extends LocalStorage {
  SupabaseSecureLocalStorage(this._storage);

  final SecureTokenStorage _storage;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async =>
      (await _storage.read(supabasePersistSessionKey)) != null;

  @override
  Future<String?> accessToken() => _storage.read(supabasePersistSessionKey);

  @override
  Future<void> persistSession(String persistSessionString) => _storage.write(
        key: supabasePersistSessionKey,
        value: persistSessionString,
      );

  @override
  Future<void> removePersistedSession() =>
      _storage.delete(supabasePersistSessionKey);
}
