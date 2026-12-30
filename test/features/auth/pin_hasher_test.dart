import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/features/auth/domain/services/pin_hasher.dart';

void main() {
  const hasher = PinHasher(iterations: 1000);

  test('validates 4 to 6 numeric digit PINs', () {
    expect(PinHasher.isValidPin('1234'), isTrue);
    expect(PinHasher.isValidPin('123456'), isTrue);
    expect(PinHasher.isValidPin('123'), isFalse);
    expect(PinHasher.isValidPin('1234567'), isFalse);
    expect(PinHasher.isValidPin('12ab'), isFalse);
  });

  test('hashes and verifies PIN bound to org and employee across devices', () {
    final salt = hasher.generateSaltHex();
    final hash = hasher.hashPin(
      pin: '2468',
      orgId: 'org-1',
      employeeId: 'emp-1',
      saltHex: salt,
    );

    expect(
      hasher.verifyPin(
        pin: '2468',
        orgId: 'org-1',
        employeeId: 'emp-1',
        saltHex: salt,
        storedHash: hash,
      ),
      isTrue,
    );
    expect(
      hasher.verifyPin(
        pin: '2469',
        orgId: 'org-1',
        employeeId: 'emp-1',
        saltHex: salt,
        storedHash: hash,
      ),
      isFalse,
    );
    expect(
      hasher.verifyPin(
        pin: '2468',
        orgId: 'org-2',
        employeeId: 'emp-1',
        saltHex: salt,
        storedHash: hash,
      ),
      isFalse,
    );
    expect(
      hasher.verifyPin(
        pin: '2468',
        orgId: 'org-1',
        employeeId: 'emp-2',
        saltHex: salt,
        storedHash: hash,
      ),
      isFalse,
    );
  });
}
