import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/l10n/formatters.dart';
import 'package:suits_store/shared/design_system/components/app_money_field.dart';
import 'package:suits_store/shared/design_system/components/app_phone_field.dart';

void main() {
  group('normalizePhoneInput', () {
    test('normalizes Arabic-Indic digits and preserves leading zeroes', () {
      expect(normalizePhoneInput('٠١٠١٢٣٤٥٦٧٨'), '01012345678');
      expect(normalizePhoneInput('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
      expect(normalizePhoneInput('+٢٠ ٠١٠-١٢٣٤ ٥٦٧٨'), '+2001012345678');
    });

    test('drops extra plus signs and non-digit characters', () {
      expect(normalizePhoneInput('++010+abc123'), '+010123');
      expect(normalizePhoneInput('   '), '');
    });
  });

  group('isValidEgyptianMobile / validateEgyptianMobile', () {
    test('accepts 11-digit numbers starting with 01 (including Arabic digits)', () {
      expect(isValidEgyptianMobile('01097662212'), isTrue);
      expect(isValidEgyptianMobile('٠١١٢٣٤٥٦٧٨٩'), isTrue);
      expect(
        validateEgyptianMobile(
          '01234567890',
          requiredMessage: 'required',
          invalidMessage: 'invalid',
        ),
        isNull,
      );
    });

    test('rejects wrong prefix or length (including 10 and 12 digits)', () {
      expect(isValidEgyptianMobile('02123456789'), isFalse);
      expect(isValidEgyptianMobile('0109766221'), isFalse); // 10 digits
      expect(isValidEgyptianMobile('010976622123'), isFalse); // 12 digits
      expect(
        validateEgyptianMobile(
          '',
          requiredMessage: 'required',
          invalidMessage: 'invalid',
        ),
        'required',
      );
      expect(
        validateEgyptianMobile(
          '010976622123',
          requiredMessage: 'required',
          invalidMessage: 'invalid',
        ),
        'invalid',
      );
      expect(
        validateEgyptianMobile(
          '',
          invalidMessage: 'invalid',
        ),
        isNull,
      );
    });
  });

  group('parseMoneyToPiasters', () {
    test('parses integer and decimal amounts accurately without floats', () {
      expect(parseMoneyToPiasters('0'), 0);
      expect(parseMoneyToPiasters('1250'), 125000);
      expect(parseMoneyToPiasters('1,250.5'), 125050);
      expect(parseMoneyToPiasters('١٬٢٥٠.٧٥'.replaceAll('٬', ',')), 125075);
      expect(parseMoneyToPiasters('١٩٩.٩٩'), 19999);
      expect(parseMoneyToPiasters('19.99'), 1999);
      expect(parseMoneyToPiasters('100.'), 10000);
    });

    test('rejects empty, negative, malformed, or >2 decimal inputs', () {
      expect(parseMoneyToPiasters(''), isNull);
      expect(parseMoneyToPiasters('   '), isNull);
      expect(parseMoneyToPiasters('-50'), isNull);
      expect(parseMoneyToPiasters('12.345'), isNull);
      expect(parseMoneyToPiasters('12.3.4'), isNull);
      expect(parseMoneyToPiasters('abc'), isNull);
    });
  });

  group('formatPiastersInput', () {
    test('formats whole and fractional piasters cleanly', () {
      expect(formatPiastersInput(0), '0');
      expect(formatPiastersInput(125000), '1250');
      expect(formatPiastersInput(125005), '1250.05');
      expect(formatPiastersInput(125050), '1250.50');
      expect(formatPiastersInput(-750), '-7.50');
    });
  });

  group('formatEgpFromPiasters', () {
    test('shows whole pounds by default and piastres only when requested', () {
      expect(formatEgpFromPiasters(250000), '2,500');
      expect(formatEgpFromPiasters(250050), '2,500');
      expect(formatEgpFromPiasters(250000, showPiastres: true), '2,500');
      expect(formatEgpFromPiasters(250050, showPiastres: true), '2,500.50');
      expect(formatEgpFromPiasters(-15075, showPiastres: true), '-150.75');
    });
  });
}

