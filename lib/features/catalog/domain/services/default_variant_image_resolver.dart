import '../../../../core/domain/arabic_text.dart';

/// Pure-Dart fallback resolver mapping category + color (Arabic, English, or
/// short code) to the bundled product images under `assets/demo/products/`.
///
/// Used whenever a variant has no uploaded `product_photo` attachment.
String resolveDefaultVariantImageAsset({
  required String categoryCodePrefix,
  required String color,
  String? productName,
}) {
  final prefix = categoryCodePrefix.trim().toUpperCase();
  final c = normalizeArabicSearch(color);
  final name = normalizeArabicSearch(productName ?? '');

  bool hasAny(String target, List<String> tokens) =>
      tokens.any((t) => target.contains(t));

  final isBlack = hasAny(c, ['اسود', 'أسود', 'black', 'blk', 'bk', 'توكسيدو']);
  final isNavy = hasAny(c, ['كحلي', 'ازرق داكن', 'navy', 'nv', 'dark blue']);
  final isBlue = hasAny(c, ['ازرق', 'أزرق', 'سماوي', 'blue', 'bl']);
  final isCharcoal = hasAny(c, ['رمادي', 'رصاصي', 'فحمي', 'charcoal', 'gray', 'grey', 'gr', 'ch']);
  final isBrown = hasAny(c, ['بني', 'هافان', 'جملي', 'brown', 'br', 'tan', 'camel']);
  final isBlush = hasAny(c, ['وردي', 'بصلي', 'روز', 'pink', 'blush', 'rose', 'pk']);
  final isWhite = hasAny(c, ['ابيض', 'أبيض', 'اوف وايت', 'white', 'wh']);

  switch (prefix) {
    case 'SUIT':
    case 'SUT':
      if (isNavy) return 'assets/demo/products/navy_suit.jpg';
      if (isCharcoal) return 'assets/demo/products/charcoal_suit.jpg';
      if (isBrown) return 'assets/demo/products/brown_suit.jpg';
      if (isBlack) return 'assets/demo/products/tuxedo.jpg';
      return 'assets/demo/products/tuxedo.jpg';
    case 'SHRT':
    case 'SHIR':
    case 'SH':
      if (isBlush) return 'assets/demo/products/blush_shirt.jpg';
      if (isBlue || isNavy) return 'assets/demo/products/blue_shirt.jpg';
      if (isWhite) return 'assets/demo/products/shirt.jpg';
      return 'assets/demo/products/shirt.jpg';
    case 'SHOE':
    case 'SHO':
      if (isBrown) return 'assets/demo/products/brown_oxford.jpg';
      return 'assets/demo/products/oxford.jpg';
    case 'BELT':
    case 'BLT':
      if (isBrown) return 'assets/demo/products/brown_belt.jpg';
      return 'assets/demo/products/black_belt.jpg';
    case 'TIE':
      return 'assets/demo/products/tie.jpg';
    case 'ACC':
    case 'ACCS':
      if (hasAny(name, ['حزام', 'belt'])) {
        return isBrown
            ? 'assets/demo/products/brown_belt.jpg'
            : 'assets/demo/products/black_belt.jpg';
      }
      if (hasAny(name, ['ربط', 'كرافت', 'tie'])) {
        return 'assets/demo/products/tie.jpg';
      }
      if (isBrown) return 'assets/demo/products/brown_belt.jpg';
      return 'assets/demo/products/tie.jpg';
    default:
      if (isNavy) return 'assets/demo/products/navy_suit.jpg';
      if (isCharcoal) return 'assets/demo/products/charcoal_suit.jpg';
      if (isBrown) return 'assets/demo/products/brown_suit.jpg';
      if (isBlue) return 'assets/demo/products/blue_shirt.jpg';
      if (isBlush) return 'assets/demo/products/blush_shirt.jpg';
      if (isWhite) return 'assets/demo/products/shirt.jpg';
      return 'assets/demo/products/tuxedo.jpg';
  }
}

