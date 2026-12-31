import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/features/auth/domain/services/secret_hasher.dart';

void main() {
  test('hashes and verifies arbitrary passwords bound to org and employee', () {
    const hasher = SecretHasher(iterations: 1000);
    final salt = hasher.generateSaltHex(Random(42));
    final hash = hasher.hashSecret(
      secret: 'CorrectHorseBatteryStaple!2026',
      orgId: 'org-1',
      employeeId: 'emp-1',
      saltHex: salt,
    );

    expect(hash, startsWith(r'pbkdf2_sha256$1000$'));
    expect(
      hasher.verifySecret(
        secret: 'CorrectHorseBatteryStaple!2026',
        orgId: 'org-1',
        employeeId: 'emp-1',
        saltHex: salt,
        storedHash: hash,
      ),
      isTrue,
    );
    expect(
      hasher.verifySecret(
        secret: 'wrong-password',
        orgId: 'org-1',
        employeeId: 'emp-1',
        saltHex: salt,
        storedHash: hash,
      ),
      isFalse,
    );
    expect(
      hasher.verifySecret(
        secret: 'CorrectHorseBatteryStaple!2026',
        orgId: 'org-2',
        employeeId: 'emp-1',
        saltHex: salt,
        storedHash: hash,
      ),
      isFalse,
    );
    expect(
      hasher.verifySecret(
        secret: 'CorrectHorseBatteryStaple!2026',
        orgId: 'org-1',
        employeeId: 'emp-2',
        saltHex: salt,
        storedHash: hash,
      ),
      isFalse,
    );
  });
}

