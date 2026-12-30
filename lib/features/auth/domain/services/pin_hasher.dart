import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Salted PBKDF2-HMAC-SHA256 hasher for cross-device synced employee PINs.
///
/// Bound to `(orgId, employeeId, saltHex)` — NOT `deviceId` — so the same
/// salted hash syncs safely across all authenticated org devices.
/// Format: `pbkdf2_sha256$<iterations>$<hex-derived-key>`.
final class PinHasher {
  const PinHasher({this.iterations = defaultIterations});

  static const int defaultIterations = 100000;
  static const int saltByteLength = 16;
  static const int derivedKeyLength = 32;
  static const String _algorithmPrefix = 'pbkdf2_sha256';
  static final RegExp _pinPattern = RegExp(r'^\d{4,6}$');

  final int iterations;

  static bool isValidPin(String pin) => _pinPattern.hasMatch(pin.trim());

  /// Generates a cryptographically secure random hex salt.
  String generateSaltHex([Random? random]) {
    final rng = random ?? Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(saltByteLength, (_) => rng.nextInt(256)),
    );
    return _bytesToHex(bytes);
  }

  /// Hashes [pin] bound to [orgId], [employeeId], and [saltHex].
  String hashPin({
    required String pin,
    required String orgId,
    required String employeeId,
    required String saltHex,
  }) {
    final saltBytes = _hexToBytes(saltHex);
    final secretBytes = utf8.encode('$orgId|$employeeId|${pin.trim()}');
    final derived = _pbkdf2HmacSha256(
      secretBytes,
      saltBytes,
      iterations: iterations,
      keyLength: derivedKeyLength,
    );
    return '$_algorithmPrefix\$$iterations\$${_bytesToHex(derived)}';
  }

  /// Constant-time verification against a stored hash produced by [hashPin].
  bool verifyPin({
    required String pin,
    required String orgId,
    required String employeeId,
    required String saltHex,
    required String storedHash,
  }) {
    final parts = storedHash.split(r'$');
    if (parts.length != 3 || parts[0] != _algorithmPrefix) return false;
    final parsedIterations = int.tryParse(parts[1]);
    if (parsedIterations == null || parsedIterations <= 0) return false;
    final expectedBytes = _hexToBytes(parts[2]);
    final saltBytes = _hexToBytes(saltHex);
    final secretBytes = utf8.encode('$orgId|$employeeId|${pin.trim()}');
    final actualBytes = _pbkdf2HmacSha256(
      secretBytes,
      saltBytes,
      iterations: parsedIterations,
      keyLength: expectedBytes.length,
    );
    return _constantTimeEquals(actualBytes, expectedBytes);
  }

  Uint8List _pbkdf2HmacSha256(
    List<int> password,
    List<int> salt, {
    required int iterations,
    required int keyLength,
  }) {
    final hmac = Hmac(sha256, password);
    const hashLen = 32;
    final blocks = (keyLength / hashLen).ceil();
    final output = Uint8List(blocks * hashLen);

    for (var blockIndex = 1; blockIndex <= blocks; blockIndex++) {
      final blockSalt = Uint8List(salt.length + 4)
        ..setRange(0, salt.length, salt)
        ..[salt.length] = (blockIndex >> 24) & 0xff
        ..[salt.length + 1] = (blockIndex >> 16) & 0xff
        ..[salt.length + 2] = (blockIndex >> 8) & 0xff
        ..[salt.length + 3] = blockIndex & 0xff;

      var u = Uint8List.fromList(hmac.convert(blockSalt).bytes);
      final t = Uint8List.fromList(u);

      for (var i = 1; i < iterations; i++) {
        u = Uint8List.fromList(hmac.convert(u).bytes);
        for (var j = 0; j < hashLen; j++) {
          t[j] ^= u[j];
        }
      }
      output.setRange((blockIndex - 1) * hashLen, blockIndex * hashLen, t);
    }

    return Uint8List.sublistView(output, 0, keyLength);
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  String _bytesToHex(List<int> bytes) {
    final buffer = StringBuffer();
    for (final byte in bytes) {
      buffer.write(byte.toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }

  Uint8List _hexToBytes(String hex) {
    final clean = hex.trim();
    if (clean.length.isOdd) {
      throw const FormatException('Invalid hex string length');
    }
    final result = Uint8List(clean.length ~/ 2);
    for (var i = 0; i < result.length; i++) {
      result[i] = int.parse(clean.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return result;
  }
}
