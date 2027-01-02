import 'package:flutter_test/flutter_test.dart';
import 'package:suits_store/features/catalog/domain/services/default_variant_image_resolver.dart';

void main() {
  group('resolveDefaultVariantImageAsset', () {
    test('maps suits by Arabic, English, and short color codes', () {
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SUIT',
          color: 'أسود',
        ),
        'assets/demo/products/tuxedo.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SUIT',
          color: 'black',
        ),
        'assets/demo/products/tuxedo.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SUIT',
          color: 'كحلي',
        ),
        'assets/demo/products/navy_suit.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SUIT',
          color: 'CH',
        ),
        'assets/demo/products/charcoal_suit.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SUIT',
          color: 'بني',
        ),
        'assets/demo/products/brown_suit.jpg',
      );
    });

    test('maps shirts, shoes, and accessories accurately', () {
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SHRT',
          color: 'أبيض',
        ),
        'assets/demo/products/shirt.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SHRT',
          color: 'blue',
        ),
        'assets/demo/products/blue_shirt.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SHRT',
          color: 'وردي',
        ),
        'assets/demo/products/blush_shirt.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SHOE',
          color: 'بني',
        ),
        'assets/demo/products/brown_oxford.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'SHOE',
          color: 'أسود',
        ),
        'assets/demo/products/oxford.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'ACC',
          color: 'بني',
          productName: 'حزام جلد بني',
        ),
        'assets/demo/products/brown_belt.jpg',
      );
      expect(
        resolveDefaultVariantImageAsset(
          categoryCodePrefix: 'ACC',
          color: 'أزرق',
          productName: 'ربطة عنق حرير',
        ),
        'assets/demo/products/tie.jpg',
      );
    });
  });
}

