import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/errors/errors.dart';
import 'package:suits_store/l10n/generated/app_localizations_ar.dart';
import 'package:suits_store/l10n/generated/app_localizations_en.dart';
import 'package:suits_store/shared/errors/error_mapper.dart';

void main() {
  test('maps technical exceptions into typed AppError values', () {
    expect(
      mapExceptionToAppError(const SocketException('offline')),
      isA<NoInternetError>(),
    );
    expect(
      mapExceptionToAppError(TimeoutException('slow')),
      isA<RequestTimeoutError>(),
    );
    expect(
      mapExceptionToAppError(const FormatException('bad json')),
      isA<SerializationError>(),
    );
    expect(
      mapExceptionToAppError(
        SqliteException(extendedResultCode: 19, message: 'constraint failed'),
      ),
      LocalError.databaseConstraint,
    );
    expect(
      mapExceptionToAppError(StateError('local_sync_state missing')),
      LocalError.syncNotProvisioned,
    );
    expect(
      mapExceptionToAppError(RangeError('negative')),
      ValidationError.invalidAmount,
    );
  });

  test('safeCall returns Success and Failure without leaking throws', () async {
    final ok = await safeCall(() async => 42);
    expect(ok.dataOrNull, 42);
    expect(ok.isSuccess, isTrue);

    final fail = await safeCall<int>(
      () async => throw const DuplicateBarcodeError(
        barcode: 'SUIT-001',
        existingUnitId: 'u-1',
      ),
    );
    expect(fail.isFailure, isTrue);
    expect(fail.errorOrNull, isA<DuplicateBarcodeError>());
  });

  test('toMessage maps errors to localized AR and EN strings with whole EGP', () {
    final ar = AppLocalizationsAr();
    final en = AppLocalizationsEn();

    final barcodeError = const DuplicateBarcodeError(
      barcode: 'SUIT-001',
      existingUnitId: 'u-1',
    );
    expect(barcodeError.toMessage(ar), contains('SUIT-001'));
    expect(barcodeError.toMessage(en), contains('SUIT-001'));

    final handoverError = const HandoverGateError(
      orderId: 'o-1',
      orderLineId: 'l-1',
      orderBalance: 150000,
      securityDeposit: 50000,
      depositHeld: 0,
    );
    expect(handoverError.toMessage(ar), contains('1,500'));
    expect(handoverError.toMessage(en), contains('1,500'));
    expect(handoverError.toMessage(en), isNot(contains('.00')));
  });
}

