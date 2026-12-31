import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suits_store/core/sync/linux_dev_token_storage.dart';

void main() {
  test('read, write, delete, and scoped deleteAll isolate token keys', () async {
    SharedPreferences.setMockInitialValues({'other.pref': 'keep'});
    final prefs = await SharedPreferences.getInstance();
    final storage = LinuxDevTokenStorage(prefs);

    expect(await storage.read('session'), isNull);

    await storage.write(key: 'session', value: 'token-123');
    await storage.write(key: 'extra', value: 'value-456');
    expect(await storage.read('session'), 'token-123');
    expect(await storage.read('extra'), 'value-456');

    await storage.delete('session');
    expect(await storage.read('session'), isNull);
    expect(await storage.read('extra'), 'value-456');

    await storage.deleteAll();
    expect(await storage.read('extra'), isNull);
    expect(prefs.getString('other.pref'), 'keep');
  });
}

