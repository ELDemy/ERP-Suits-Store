/// Offline-safe identifier and code formatting helpers.
///
/// Follows docs/product/BUSINESS_RULES.md:
/// - Invoice number: `{BB}{DDD}{SSSSSS}` (2-digit branch + 3-digit org-wide
///   device + 6-digit per-device sequence). Stored as TEXT.
/// - Auto barcode: `{CAT}-{VARIANT}-{BRANCH}{DEVICE}-{SEQ}` with unpadded
///   branch number and org-wide device number concatenated without a separator.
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
/// `{CAT}-{VARIANT}-{BRANCH}{DEVICE}-{SEQ}`.
///
/// `branchNum` and `deviceNum` are intentionally unpadded and concatenated
/// directly without a separator (e.g., branch `1` + device `2` -> `12`).
String formatAutoBarcode({
  required String categoryPrefix,
  required String variantCode,
  required int branchNum,
  required int deviceNum,
  required int sequence,
  int minSequenceWidth = 4,
}) {
  final cat = categoryPrefix.trim().toUpperCase();
  final variant = variantCode.trim().toUpperCase();
  if (cat.isEmpty) {
    throw ArgumentError.value(categoryPrefix, 'categoryPrefix', 'Must not be empty');
  }
  if (variant.isEmpty) {
    throw ArgumentError.value(variantCode, 'variantCode', 'Must not be empty');
  }
  if (branchNum < 1) {
    throw RangeError.value(branchNum, 'branchNum', 'Must be >= 1');
  }
  if (deviceNum < 0) {
    throw RangeError.value(deviceNum, 'deviceNum', 'Must be >= 0');
  }
  if (sequence < 1) {
    throw RangeError.value(sequence, 'sequence', 'Must be >= 1');
  }
  final seq = minSequenceWidth > 0
      ? sequence.toString().padLeft(minSequenceWidth, '0')
      : sequence.toString();
  return '$cat-$variant-$branchNum$deviceNum-$seq';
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
