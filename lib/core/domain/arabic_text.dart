/// Arabic and mixed-script normalization helpers for local search columns.
library;

final RegExp _arabicDiacriticsAndTatweel = RegExp(
  r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0640]',
);

final RegExp _multiWhitespace = RegExp(r'\s+');

/// Converts Arabic-Indic (`٠-٩`) and Extended Arabic-Indic (`۰-۹`) digits to
/// Western digits (`0-9`).
String normalizeToWesternDigits(String input) {
  if (input.isEmpty) return input;
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + (rune - 0x0660));
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + (rune - 0x06F0));
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// Normalizes Arabic and Latin text for the indexed `name_search` column:
/// - `أ إ آ ٱ` → `ا`
/// - `ة` → `ه`
/// - `ى` → `ي`
/// - removes tashkeel (diacritics) and tatweel
/// - converts digits to Western `0-9`
/// - trims, collapses repeated whitespace, and lowercases Latin text.
String normalizeArabicSearch(String input) {
  final stripped = normalizeToWesternDigits(input)
      .replaceAll(_arabicDiacriticsAndTatweel, '')
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ٱ', 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .toLowerCase()
      .replaceAll(_multiWhitespace, ' ')
      .trim();
  return stripped;
}
