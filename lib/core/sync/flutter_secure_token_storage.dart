import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'secure_token_storage.dart';

/// [SecureTokenStorage] implementation backed by OS keystore/credential vault.
class FlutterSecureTokenStorage implements SecureTokenStorage {
  const FlutterSecureTokenStorage([
    FlutterSecureStorage? storage,
  ]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);

  @override
  Future<void> deleteAll() => _storage.deleteAll();
}
