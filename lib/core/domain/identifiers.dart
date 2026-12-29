/// Offline-safe identifier and code formatting helpers.
///
/// Follows docs/product/BUSINESS_RULES.md:
/// - Invoice number: `{BB}{DDD}{SSSSSS}` (2-digit branch + 3-digit org-wide
///   device + 6-digit per-device sequence). Stored as TEXT.
/// - Auto barcode: `{CAT}-{VARIANT}{DD}{SSSSS}` (2-digit padded org-wide
///   device number + 5-digit padded per-device sequence).
library;

/// Formats a compact fixed-width numeric invoice number `{BB}{DDD}{SSSSSS}`.
///
/// Throws [RangeError] if any segment exceeds its fixed width.
String formatInvoiceNumber({
  required int branchNum,
  required int deviceNum,
  required int sequence,
}) {
  if (branchNum < 1 || branchNum > 99) {
    throw RangeError.range(branchNum, 1, 99, 'branchNum');
  }
  if (deviceNum < 0 || deviceNum > 999) {
    throw RangeError.range(deviceNum, 0, 999, 'deviceNum');
  }
  if (sequence < 1 || sequence > 999999) {
    throw RangeError.range(sequence, 1, 999999, 'sequence');
  }
  final bb = branchNum.toString().padLeft(2, '0');
  final ddd = deviceNum.toString().padLeft(3, '0');
  final ssssss = sequence.toString().padLeft(6, '0');
  return '$bb$ddd$ssssss';
}

/// Formats an auto-generated physical unit barcode:
/// `{CAT}-{VARIANT}{DD}{SSSSS}` (e.g., `SUIT-NV520200001`).
///
/// Because both `DD` (2 digits, `00..99`) and `SSSSS` (5 digits,
/// `00001..99999`) are fixed-width, parsing from the right is unambiguous and
/// auto-generated codes are guaranteed collision-free across devices.
String formatAutoBarcode({
  required String categoryPrefix,
  required String variantCode,
  required int deviceNum,
  required int sequence,
}) {
  final cat = categoryPrefix.trim().toUpperCase();
  final variant = variantCode.trim().toUpperCase();
  if (cat.isEmpty) {
    throw ArgumentError.value(
      categoryPrefix,
      'categoryPrefix',
      'Must not be empty',
    );
  }
  if (variant.isEmpty) {
    throw ArgumentError.value(variantCode, 'variantCode', 'Must not be empty');
  }
  if (deviceNum < 0 || deviceNum > 99) {
    throw RangeError.range(deviceNum, 0, 99, 'deviceNum');
  }
  if (sequence < 1 || sequence > 99999) {
    throw RangeError.range(sequence, 1, 99999, 'sequence');
  }
  final dd = deviceNum.toString().padLeft(2, '0');
  final sssss = sequence.toString().padLeft(5, '0');
  return '$cat-$variant$dd$sssss';
}

/// Returns `(orderLineAId, orderLineBId)` ordered strictly ascending so
/// `unit_conflicts` never stores swapped duplicate pairs.
(String, String) canonicalLinePair(String firstLineId, String secondLineId) {
  final cmp = firstLineId.compareTo(secondLineId);
  if (cmp == 0) {
    throw ArgumentError('A conflict pair requires two distinct order line IDs.');
  }
  return cmp < 0 ? (firstLineId, secondLineId) : (secondLineId, firstLineId);
}
