import 'package:intl/intl.dart';

String westernDigits(String value) =>
    value.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
      final digit = match.group(0)!.codeUnitAt(0);
      return (digit - (digit >= 0x06f0 ? 0x06f0 : 0x0660)).toString();
    });

String formatAmount(int amount) =>
    NumberFormat.decimalPattern('en').format(amount);

String formatDate(DateTime date, String language) =>
    westernDigits(DateFormat.yMMMMd(language).format(date));

String formatTime(int hour, int minute, String language) => westernDigits(
  DateFormat.jm(language).format(DateTime(2026, 12, 23, hour, minute)),
);
