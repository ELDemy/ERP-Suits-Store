import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/core/domain/arabic_text.dart';

void main() {
  group('normalizeArabicSearch', () {
    test('normalizes alef forms, taa marbuta, and alef maqsura', () {
      expect(normalizeArabicSearch('أحمد إسلام آسر ٱبن'), 'احمد اسلام اسر ابن');
      expect(normalizeArabicSearch('بدلة كحلي سهرة'), 'بدله كحلي سهره');
      expect(normalizeArabicSearch('مصطفى على'), 'مصطفي علي');
    });

    test('strips tashkeel and tatweel and collapses whitespace', () {
      expect(
        normalizeArabicSearch('  بَـدْلَـــةٌ   كُحْلِيّ  '),
        'بدله كحلي',
      );
    });

    test('normalizes Arabic-Indic digits to Western digits and lowercases Latin', () {
      expect(
        normalizeArabicSearch('Slim Fit ٠١٢٣٤٥٦٧٨٩ / ۴۸'),
        'slim fit 0123456789 / 48',
      );
    });
  });

  group('normalizeToWesternDigits', () {
    test('preserves leading zeroes and non-digit characters', () {
      expect(normalizeToWesternDigits('٠١٠٢٣٤٥٦٧٨٩'), '01023456789');
      expect(normalizeToWesternDigits('010-123'), '010-123');
    });
  });
}
