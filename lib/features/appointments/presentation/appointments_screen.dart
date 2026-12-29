import 'package:material_ui/material_ui.dart';

import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/content_motion.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../../shared/design_system/page_content.dart';
import '../demo_appointments.dart';
import 'components/booking_calendar.dart';
import 'components/daily_group.dart';
import 'components/date_navigator.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  static final _firstDate = DateTime(2026, 12);
  static final _lastDate = DateTime(2026, 12, 31);
  DateTime _selectedDate = DateTime(2026, 12, 23);
  final _collapsedGroups = <DailyGroup>{};
  final _collapsedSections = <AppointmentKind>{};

  List<PreviewAppointment> _onDate(DateTime date) =>
      demoAppointments
          .where((event) => DateUtils.isSameDay(event.date, date))
          .toList()
        ..sort(
          (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
        );

  void _move(int by) => setState(
    () => _selectedDate = DateUtils.addDaysToDate(_selectedDate, by),
  );

  void _toggleGroup(DailyGroup group) => setState(() {
    if (!_collapsedGroups.add(group)) _collapsedGroups.remove(group);
  });

  void _toggleSection(AppointmentKind kind) => setState(() {
    if (!_collapsedSections.add(kind)) _collapsedSections.remove(kind);
  });

  Future<void> _chooseDate() async {
    final l10n = AppLocalizations.of(context)!;
    final counts = <int, int>{};
    for (final event in demoAppointments) {
      if (event.kind.isBooking &&
          DateUtils.isSameMonth(event.date, _selectedDate)) {
        counts.update(event.date.day, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final picked = await showDialog<DateTime>(
      context: context,
      builder: (dialog) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
        scrollable: true,
        title: Text(
          westernDigits(
            MaterialLocalizations.of(dialog).formatMonthYear(_selectedDate),
          ),
        ),
        semanticLabel: l10n.bookingCalendar,
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        content: SizedBox(
          width: 420,
          child: BookingCalendar(
            date: _selectedDate,
            firstDate: _firstDate,
            lastDate: _lastDate,
            count: (date) => counts[date.day] ?? 0,
            onSelect: (day) => Navigator.of(dialog).pop(day),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
    if (mounted && picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final day = _onDate(_selectedDate);
    return PageContent(
      title: l10n.appointments,
      loadingLayout: LoadingLayout.schedule,
      children: [
        DateNavigator(
          selectedDate: _selectedDate,
          firstDate: _firstDate,
          lastDate: _lastDate,
          onMove: _move,
          onChooseDate: _chooseDate,
        ),
        const SizedBox(height: 12),
        for (final group in DailyGroup.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ContentFade(
              revision: _selectedDate,
              child: DailyGroupSection(
                group: group,
                dayEvents: day,
                expanded: !_collapsedGroups.contains(group),
                collapsedSections: _collapsedSections,
                onToggleGroup: () => _toggleGroup(group),
                onToggleSection: _toggleSection,
              ),
            ),
          ),
      ],
    );
  }
}
