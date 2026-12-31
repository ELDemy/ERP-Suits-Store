import 'package:shared_preferences/shared_preferences.dart';

import 'secure_token_storage.dart';

/// Development-only [SecureTokenStorage] fallback for Linux debug/profile runs
/// where `flutter_secure_storage_linux` can abort natively with `LibsecretError`.
///
/// Never use on Windows, Android, or release builds — those always use
/// OS-backed [FlutterSecureTokenStorage].
final class LinuxDevTokenStorage implements SecureTokenStorage {
  LinuxDevTokenStorage(this._prefs);

  static const String keyPrefix = 'dev_linux_token.';

  final SharedPreferences _prefs;

  String _prefKey(String key) => '$keyPrefix$key';

  @override
  Future<String?> read(String key) async => _prefs.getString(_prefKey(key));

  @override
  Future<void> write({required String key, required String value}) =>
      _prefs.setString(_prefKey(key), value);

  @override
  Future<void> delete(String key) => _prefs.remove(_prefKey(key));

  @override
  Future<void> deleteAll() async {
    final matching =
        _prefs.getKeys().where((k) => k.startsWith(keyPrefix)).toList();
    for (final key in matching) {
      await _prefs.remove(key);
    }
  }
}

