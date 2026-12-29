/// Abstraction over OS-backed encrypted storage for cloud refresh tokens
/// (kept separate from local offline PIN hashes in `local_auth_pins`).
abstract interface class SecureTokenStorage {
  Future<String?> read(String key);
  Future<void> write({required String key, required String value});
  Future<void> delete(String key);
  Future<void> deleteAll();
}
