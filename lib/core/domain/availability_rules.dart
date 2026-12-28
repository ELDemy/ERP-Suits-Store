/// Pure Dart date-only scheduling, availability blocking, and conflict rules.
///
/// All dates are normalized to UTC midnight (`YYYY-MM-DD`).
/// Confirmed owner decision: same-day rental turnaround is disabled
/// (inclusive `<=` overlap check between `blocked_from` and `blocked_to`).
library;

import 'erp_enums.dart';

/// Default days after rental return reserved for post-return laundry.
const int kDefaultPostReturnWashDays = 2;

final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// Normalizes a [DateTime] to a UTC midnight date-only value.
DateTime toDateOnly(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day);

/// Parses a `YYYY-MM-DD` string into a UTC midnight [DateTime].
DateTime parseIsoDate(String raw) {
  final match = _isoDatePattern.firstMatch(raw.trim());
  if (match == null) {
    throw FormatException('Expected ISO date YYYY-MM-DD', raw);
  }
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  final parsed = DateTime.utc(year, month, day);
  if (parsed.year != year || parsed.month != month || parsed.day != day) {
    throw FormatException('Invalid calendar date', raw);
  }
  return parsed;
}

/// Formats a [DateTime] as `YYYY-MM-DD` using its calendar components.
String formatIsoDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Adds calendar [days] safely in UTC (avoids DST off-by-one shifts).
DateTime addCalendarDays(DateTime date, int days) {
  final base = toDateOnly(date);
  return DateTime.utc(base.year, base.month, base.day + days);
}

/// Computes `order_lines.blocked_from`: earliest non-null date among
/// `tailorSendDate`, `preWashSendDate`, and `handoverDate`.
DateTime? computeBlockedFrom({
  DateTime? tailorSendDate,
  DateTime? preWashSendDate,
  DateTime? handoverDate,
}) {
  DateTime? earliest;
  for (final candidate in [tailorSendDate, preWashSendDate, handoverDate]) {
    if (candidate == null) continue;
    final normalized = toDateOnly(candidate);
    if (earliest == null || normalized.isBefore(earliest)) {
      earliest = normalized;
    }
  }
  return earliest;
}

/// Computes `order_lines.blocked_to`:
/// - Uses `postReturnWashReturnDate` when known (actual or planned).
/// - Otherwise adds [defaultTurnaroundDays] (default `2`) to `actualReturnDate`
///   or `returnDueDate`.
/// - Returns `null` when no return/wash date applies (e.g., sale lines).
DateTime? computeBlockedTo({
  DateTime? postReturnWashReturnDate,
  DateTime? actualReturnDate,
  DateTime? returnDueDate,
  int defaultTurnaroundDays = kDefaultPostReturnWashDays,
}) {
  if (postReturnWashReturnDate != null) {
    return toDateOnly(postReturnWashReturnDate);
  }
  final returnBase = actualReturnDate ?? returnDueDate;
  if (returnBase == null) return null;
  return addCalendarDays(returnBase, defaultTurnaroundDays);
}

/// Applies the query-time overdue extension without mutating stored columns:
/// if `stage == handedOver && !hasActualReturn && today > returnDueDate`,
/// effective `blocked_to` is at least `today + defaultTurnaroundDays`.
DateTime? effectiveBlockedTo({
  required DateTime? storedBlockedTo,
  required OrderLineStage stage,
  required bool hasActualReturn,
  required DateTime? returnDueDate,
  required DateTime today,
  int defaultTurnaroundDays = kDefaultPostReturnWashDays,
}) {
  final normalizedStored =
      storedBlockedTo != null ? toDateOnly(storedBlockedTo) : null;
  if (stage != OrderLineStage.handedOver ||
      hasActualReturn ||
      returnDueDate == null) {
    return normalizedStored;
  }
  final normalizedToday = toDateOnly(today);
  final normalizedDue = toDateOnly(returnDueDate);
  if (!normalizedToday.isAfter(normalizedDue)) {
    return normalizedStored;
  }
  final overdueUntil = addCalendarDays(normalizedToday, defaultTurnaroundDays);
  if (normalizedStored == null || overdueUntil.isAfter(normalizedStored)) {
    return overdueUntil;
  }
  return normalizedStored;
}

/// Inclusive overlap check (no same-day rental turnaround):
/// `aFrom <= bTo && bFrom <= aTo`.
bool intervalsOverlap({
  required DateTime aFrom,
  required DateTime aTo,
  required DateTime bFrom,
  required DateTime bTo,
}) {
  final af = toDateOnly(aFrom);
  final at = toDateOnly(aTo);
  final bf = toDateOnly(bFrom);
  final bt = toDateOnly(bTo);
  return !af.isAfter(bt) && !bf.isAfter(at);
}

/// Classifies a collision between two non-cancelled order lines referencing
/// the same physical unit. Returns `null` if either line is a `'service'` line.
UnitConflictType? classifyUnitConflict({
  required OrderType typeA,
  required OrderType typeB,
}) {
  if (typeA == OrderType.service || typeB == OrderType.service) return null;
  if (typeA == OrderType.sale && typeB == OrderType.sale) {
    return UnitConflictType.doubleSale;
  }
  if (typeA == OrderType.rental && typeB == OrderType.rental) {
    return UnitConflictType.rentalOverlap;
  }
  return UnitConflictType.rentVsSale;
}
