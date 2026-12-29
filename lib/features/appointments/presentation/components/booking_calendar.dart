import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_theme.dart';

class BookingCalendar extends StatelessWidget {
  const BookingCalendar({
    super.key,
    required this.date,
    required this.firstDate,
    required this.lastDate,
    required this.count,
    required this.onSelect,
  });

  final DateTime date;
  final DateTime firstDate;
  final DateTime lastDate;
  final int Function(DateTime) count;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final start = material.firstDayOfWeekIndex;
    final leading = (firstDate.weekday % 7 - start + 7) % 7;
    final cells = leading + lastDate.day;
    final rows = (cells / 7).ceil();
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Table(
          children: [
            TableRow(
              children: [
                for (var column = 0; column < 7; column++)
                  Center(
                    child: Text(material.narrowWeekdays[(column + start) % 7]),
                  ),
              ],
            ),
            for (var row = 0; row < rows; row++)
              TableRow(
                children: [
                  for (var column = 0; column < 7; column++)
                    _CalendarDayCell(
                      number: row * 7 + column - leading + 1,
                      selectedDate: date,
                      firstDate: firstDate,
                      lastDate: lastDate,
                      count: count,
                      onSelect: onSelect,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.number,
    required this.selectedDate,
    required this.firstDate,
    required this.lastDate,
    required this.count,
    required this.onSelect,
  });

  final int number;
  final DateTime selectedDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final int Function(DateTime) count;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    if (number < 1 || number > lastDate.day) return const SizedBox(height: 44);
    final day = DateTime(firstDate.year, firstDate.month, number);
    final bookings = count(day);
    final selected = DateUtils.isSameDay(selectedDate, day);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Semantics(
        selected: selected,
        child: SelectionContainer.disabled(
          child: TextButton(
            key: ValueKey('calendar-day-$number'),
            onPressed: () => onSelect(day),
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 48),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(vertical: 6),
              backgroundColor: selected ? AppColors.scheduleHeader : null,
              shape: const RoundedRectangleBorder(borderRadius: panelRadius),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$number',
                    style: selected
                        ? const TextStyle(
                            fontWeight: FontWeight.w700,
                            decoration: TextDecoration.underline,
                          )
                        : null,
                  ),
                ),
                if (bookings > 0)
                  Text(
                    '$bookings',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

