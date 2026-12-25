import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/content_motion.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../../shared/design_system/page_content.dart';
import '../demo_appointments.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  static final _firstDate = DateTime(2026, 12);
  static final _lastDate = DateTime(2026, 12, 31);
  DateTime _selectedDate = DateTime(2026, 12, 23);
  final _collapsedGroups = <_DailyGroup>{};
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
          child: _BookingCalendar(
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
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              key: const ValueKey('previous-day'),
              tooltip: l10n.previousDay,
              onPressed: _selectedDate.isAfter(_firstDate)
                  ? () => _move(-1)
                  : null,
              icon: const Icon(LucideIcons.chevronLeftDir),
            ),
            Flexible(
              child: TextButton.icon(
                key: const ValueKey('appointment-date'),
                icon: const Icon(LucideIcons.calendarDays, size: 20),
                onPressed: _chooseDate,
                label: Text(
                  formatDate(_selectedDate, l10n.localeName),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('next-day'),
              tooltip: l10n.nextDay,
              onPressed: _selectedDate.isBefore(_lastDate)
                  ? () => _move(1)
                  : null,
              icon: const Icon(LucideIcons.chevronRightDir),
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final group in _DailyGroup.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ContentFade(
              revision: _selectedDate,
              child: _dailyGroup(group, day, l10n),
            ),
          ),
      ],
    );
  }

  Widget _dailyGroup(
    _DailyGroup group,
    List<PreviewAppointment> day,
    AppLocalizations l10n,
  ) {
    final events = day
        .where((event) => group.kinds.contains(event.kind))
        .toList();
    final expanded = !_collapsedGroups.contains(group);
    return _SchedulePanel(
      children: [
        _ScheduleHeader(
          key: ValueKey('group-${group.name}'),
          title: group.label(l10n),
          count: events.length,
          expanded: expanded,
          onPressed: () => setState(() {
            if (expanded) {
              _collapsedGroups.add(group);
            } else {
              _collapsedGroups.remove(group);
            }
          }),
        ),
        AnimatedSize(
          alignment: Alignment.topCenter,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (expanded && group.kinds.length == 1) ..._rows(events, l10n),
              if (expanded && group.kinds.length > 1)
                for (final kind in group.kinds)
                  _subsection(
                    group.label(l10n),
                    kind,
                    events.where((event) => event.kind == kind).toList(),
                    l10n,
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _subsection(
    String parentTitle,
    AppointmentKind kind,
    List<PreviewAppointment> events,
    AppLocalizations l10n,
  ) {
    final expanded = !_collapsedSections.contains(kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ScheduleHeader(
          key: ValueKey('section-${kind.name}'),
          title: kind.label(l10n),
          count: events.length,
          expanded: expanded,
          parentTitle: parentTitle,
          onPressed: () => setState(() {
            if (expanded) {
              _collapsedSections.add(kind);
            } else {
              _collapsedSections.remove(kind);
            }
          }),
        ),
        if (expanded) ..._rows(events, l10n),
      ],
    );
  }

  List<Widget> _rows(
    Iterable<PreviewAppointment> events,
    AppLocalizations l10n,
  ) => [
    if (events.isEmpty)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Text(l10n.noAppointments),
      ),
    for (final event in events) _AppointmentRow(event: event),
  ];
}

enum _DailyGroup {
  fitting([AppointmentKind.fitting]),
  delivery([AppointmentKind.delivery]),
  customerReturn([AppointmentKind.customerReturn]),
  laundry([AppointmentKind.laundrySend, AppointmentKind.laundryReceive]),
  tailoring([AppointmentKind.tailoringSend, AppointmentKind.tailoringReceive]);

  const _DailyGroup(this.kinds);
  final List<AppointmentKind> kinds;

  String label(AppLocalizations l10n) => switch (this) {
    laundry => l10n.laundry,
    tailoring => l10n.tailoring,
    _ => kinds.single.label(l10n),
  };
}

class _SchedulePanel extends StatelessWidget {
  const _SchedulePanel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    shape: const RoundedRectangleBorder(
      borderRadius: panelRadius,
      side: BorderSide(color: AppColors.border),
    ),
    clipBehavior: Clip.antiAlias,
    color: Theme.of(context).colorScheme.surface,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _ScheduleHeader extends StatelessWidget {
  const _ScheduleHeader({
    super.key,
    required this.title,
    required this.count,
    required this.expanded,
    required this.onPressed,
    this.parentTitle,
  });

  final String title;
  final int count;
  final bool expanded;
  final String? parentTitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subsection = parentTitle != null;
    return SelectionContainer.disabled(
      child: Semantics(
        button: true,
        expanded: expanded,
        child: Ink(
          color: subsection
              ? AppColors.scheduleSection
              : AppColors.scheduleHeader,
          child: InkWell(
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  subsection ? 24 : 12,
                  5,
                  12,
                  5,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        semanticsLabel: subsection
                            ? '$parentTitle, $title'
                            : title,
                        style: subsection
                            ? theme.textTheme.labelLarge
                            : theme.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('$count', style: theme.textTheme.bodySmall),
                    const SizedBox(width: 12),
                    AnimatedRotation(
                      duration: const Duration(milliseconds: 150),
                      turns: expanded ? 0 : -0.5,
                      child: Icon(
                        LucideIcons.chevronDown,
                        size: subsection ? 16 : 19,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({required this.event});

  final PreviewAppointment event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final detail = event.note(l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 14,
            runSpacing: 4,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 2,
                children: [
                  Text(formatTime(event.hour, event.minute, l10n.localeName)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title(l10n),
                        style: theme.textTheme.titleSmall,
                      ),
                      Wrap(
                        spacing: 6,
                        children: [
                          if (detail.isNotEmpty)
                            Text(detail, style: theme.textTheme.bodySmall),
                          Text(
                            event.reference,
                            textDirection: TextDirection.ltr,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppColors.scheduleStatus,
                  borderRadius: BorderRadius.all(Radius.circular(6)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    event.status.label(l10n),
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BookingCalendar extends StatelessWidget {
  const _BookingCalendar({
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
                    _day(context, row * 7 + column - leading + 1),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _day(BuildContext context, int number) {
    if (number < 1 || number > lastDate.day) return const SizedBox(height: 44);
    final day = DateTime(firstDate.year, firstDate.month, number);
    final bookings = count(day);
    final selected = DateUtils.isSameDay(date, day);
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
