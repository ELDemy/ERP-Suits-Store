import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/identifiers.dart';

void main() {
  group('formatInvoiceNumber', () {
    test('formats fixed-width {BB}{DDD}{SSSSSS} preserving leading zeroes', () {
      expect(
        formatInvoiceNumber(branchNum: 1, deviceNum: 2, sequence: 142),
        '01002000142',
      );
      expect(
        formatInvoiceNumber(branchNum: 12, deviceNum: 0, sequence: 1),
        '12000000001',
      );
    });

    test('throws RangeError for out-of-range segments', () {
      expect(
        () => formatInvoiceNumber(branchNum: 0, deviceNum: 1, sequence: 1),
        throwsRangeError,
      );
      expect(
        () => formatInvoiceNumber(branchNum: 100, deviceNum: 1, sequence: 1),
        throwsRangeError,
      );
      expect(
        () => formatInvoiceNumber(branchNum: 1, deviceNum: 1000, sequence: 1),
        throwsRangeError,
      );
      expect(
        () => formatInvoiceNumber(branchNum: 1, deviceNum: 1, sequence: 1000000),
        throwsRangeError,
      );
    });
  });

  group('formatAutoBarcode', () {
    test('formats fixed-width {CAT}-{VARIANT}{DD}{SSSSS} without collisions', () {
      expect(
        formatAutoBarcode(
          categoryPrefix: 'suit',
          variantCode: 'nv52',
          deviceNum: 2,
          sequence: 1,
        ),
        'SUIT-NV520200001',
      );
      expect(
        formatAutoBarcode(
          categoryPrefix: 'SUIT',
          variantCode: 'NV5',
          deviceNum: 22,
          sequence: 1,
        ),
        'SUIT-NV52200001',
      );
      expect(
        () => formatAutoBarcode(
          categoryPrefix: 'SUIT',
          variantCode: 'NV52',
          deviceNum: 100,
          sequence: 1,
        ),
        throwsRangeError,
      );
      expect(
        () => formatAutoBarcode(
          categoryPrefix: 'SUIT',
          variantCode: 'NV52',
          deviceNum: 1,
          sequence: 100000,
        ),
        throwsRangeError,
      );
    });
  });

  group('canonicalLinePair', () {
    test('orders IDs strictly ascending regardless of input order', () {
      expect(canonicalLinePair('b', 'a'), ('a', 'b'));
      expect(canonicalLinePair('a', 'b'), ('a', 'b'));
    });

    test('throws when both line IDs are identical', () {
      expect(() => canonicalLinePair('same', 'same'), throwsArgumentError);
    });
  });
}
