import 'package:intl/intl.dart';

String westernDigits(String value) =>
    value.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
      final digit = match.group(0)!.codeUnitAt(0);
      return (digit - (digit >= 0x06f0 ? 0x06f0 : 0x0660)).toString();
    });

String formatAmount(int amount) =>
    NumberFormat.decimalPattern('en').format(amount);

/// Formats integer piasters (`EGP x 100`) for customer-facing display.
///
/// Whole pounds are shown by default (piasters are not used in everyday
/// Egyptian pricing). Fractional piasters are displayed only when
/// [showPiastres] is `true` (e.g., discounted totals) and `piasters % 100 != 0`.
String formatEgpFromPiasters(int piasters, {bool showPiastres = false}) {
  final isNegative = piasters < 0;
  final abs = piasters.abs();
  final prefix = isNegative ? '-' : '';
  final pounds = abs ~/ 100;
  final remainder = abs % 100;
  if (showPiastres && remainder != 0) {
    final cents = remainder.toString().padLeft(2, '0');
    return '$prefix${formatAmount(pounds)}.$cents';
  }
  return '$prefix${formatAmount(pounds)}';
}

String formatDate(DateTime date, String language) =>
    westernDigits(DateFormat.yMMMMd(language).format(date));

String formatTime(int hour, int minute, String language) => westernDigits(
  DateFormat.jm(language).format(DateTime(2026, 12, 23, hour, minute)),
);

String formatDateTime(DateTime dateTime, String language) {
  final local = dateTime.toLocal();
  final datePart = DateFormat.yMMMd(language).format(local);
  final timePart = DateFormat.jm(language).format(local);
  return westernDigits('$datePart · $timePart');
}

String formatIsoDateTime(String iso, String language) {
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return iso;
  return formatDateTime(parsed, language);
}
