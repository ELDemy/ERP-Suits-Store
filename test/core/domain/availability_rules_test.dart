import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/availability_rules.dart';
import 'package:suits_store/core/domain/erp_enums.dart';

void main() {
  group('ISO date helpers', () {
    test('parses and formats YYYY-MM-DD', () {
      final d = parseIsoDate('2026-12-28');
      expect(d, DateTime.utc(2026, 12, 28));
      expect(formatIsoDate(d), '2026-12-28');
    });

    test('rejects invalid calendar dates', () {
      expect(() => parseIsoDate('2026-02-30'), throwsFormatException);
      expect(() => parseIsoDate('28-12-2026'), throwsFormatException);
    });
  });

  group('blocking window & overlap', () {
    test('blocked_from chooses earliest prep or handover date', () {
      expect(
        computeBlockedFrom(
          tailorSendDate: parseIsoDate('2026-12-10'),
          preWashSendDate: parseIsoDate('2026-12-09'),
          handoverDate: parseIsoDate('2026-12-12'),
        ),
        parseIsoDate('2026-12-09'),
      );
    });

    test('blocked_to defaults to returnDueDate + 2 days and prefers wash date', () {
      expect(
        computeBlockedTo(returnDueDate: parseIsoDate('2026-12-15')),
        parseIsoDate('2026-12-17'),
      );
      expect(
        computeBlockedTo(
          returnDueDate: parseIsoDate('2026-12-15'),
          postReturnWashReturnDate: parseIsoDate('2026-12-19'),
        ),
        parseIsoDate('2026-12-19'),
      );
    });

    test('overdue unreturned rental extends effective blocked_to to today + 2', () {
      expect(
        effectiveBlockedTo(
          storedBlockedTo: parseIsoDate('2026-12-17'),
          stage: OrderLineStage.handedOver,
          hasActualReturn: false,
          returnDueDate: parseIsoDate('2026-12-15'),
          today: parseIsoDate('2026-12-20'),
        ),
        parseIsoDate('2026-12-22'),
      );
    });

    test('disables same-day rental turnaround (inclusive <= overlap)', () {
      expect(
        intervalsOverlap(
          aFrom: parseIsoDate('2026-12-10'),
          aTo: parseIsoDate('2026-12-15'),
          bFrom: parseIsoDate('2026-12-15'),
          bTo: parseIsoDate('2026-12-20'),
        ),
        isTrue,
      );
      expect(
        intervalsOverlap(
          aFrom: parseIsoDate('2026-12-10'),
          aTo: parseIsoDate('2026-12-15'),
          bFrom: parseIsoDate('2026-12-16'),
          bTo: parseIsoDate('2026-12-20'),
        ),
        isFalse,
      );
    });
  });

  group('classifyUnitConflict', () {
    test('classifies rental/sale pairs and ignores service lines', () {
      expect(
        classifyUnitConflict(typeA: OrderType.rental, typeB: OrderType.rental),
        UnitConflictType.rentalOverlap,
      );
      expect(
        classifyUnitConflict(typeA: OrderType.sale, typeB: OrderType.sale),
        UnitConflictType.doubleSale,
      );
      expect(
        classifyUnitConflict(typeA: OrderType.rental, typeB: OrderType.sale),
        UnitConflictType.rentVsSale,
      );
      expect(
        classifyUnitConflict(typeA: OrderType.service, typeB: OrderType.rental),
        isNull,
      );
    });
  });
}
