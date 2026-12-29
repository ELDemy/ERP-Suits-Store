import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../demo_appointments.dart';
import 'appointment_row.dart';
import 'schedule_header.dart';

class ScheduleSubsection extends StatelessWidget {
  const ScheduleSubsection({
    super.key,
    required this.parentTitle,
    required this.kind,
    required this.events,
    required this.expanded,
    required this.onToggle,
  });

  final String parentTitle;
  final AppointmentKind kind;
  final List<PreviewAppointment> events;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScheduleHeader(
          key: ValueKey('section-${kind.name}'),
          title: kind.label(l10n),
          count: events.length,
          expanded: expanded,
          parentTitle: parentTitle,
          onPressed: onToggle,
        ),
        if (expanded) AppointmentRowList(events: events),
      ],
    );
  }
}

