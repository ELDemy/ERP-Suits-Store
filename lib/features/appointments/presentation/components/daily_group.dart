import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../demo_appointments.dart';
import 'appointment_row.dart';
import 'schedule_header.dart';
import 'schedule_panel.dart';
import 'schedule_subsection.dart';

enum DailyGroup {
  fitting([AppointmentKind.fitting]),
  delivery([AppointmentKind.delivery]),
  customerReturn([AppointmentKind.customerReturn]),
  laundry([AppointmentKind.laundrySend, AppointmentKind.laundryReceive]),
  tailoring([AppointmentKind.tailoringSend, AppointmentKind.tailoringReceive]);

  const DailyGroup(this.kinds);
  final List<AppointmentKind> kinds;

  String label(AppLocalizations l10n) => switch (this) {
    laundry => l10n.laundry,
    tailoring => l10n.tailoring,
    _ => kinds.single.label(l10n),
  };
}

class DailyGroupSection extends StatelessWidget {
  const DailyGroupSection({
    super.key,
    required this.group,
    required this.dayEvents,
    required this.expanded,
    required this.collapsedSections,
    required this.onToggleGroup,
    required this.onToggleSection,
  });

  final DailyGroup group;
  final List<PreviewAppointment> dayEvents;
  final bool expanded;
  final Set<AppointmentKind> collapsedSections;
  final VoidCallback onToggleGroup;
  final ValueChanged<AppointmentKind> onToggleSection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final events = dayEvents
        .where((event) => group.kinds.contains(event.kind))
        .toList();
    return SchedulePanel(
      children: [
        ScheduleHeader(
          key: ValueKey('group-${group.name}'),
          title: group.label(l10n),
          count: events.length,
          expanded: expanded,
          onPressed: onToggleGroup,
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
              if (expanded && group.kinds.length == 1)
                AppointmentRowList(events: events),
              if (expanded && group.kinds.length > 1)
                for (final kind in group.kinds)
                  ScheduleSubsection(
                    parentTitle: group.label(l10n),
                    kind: kind,
                    events: events
                        .where((event) => event.kind == kind)
                        .toList(),
                    expanded: !collapsedSections.contains(kind),
                    onToggle: () => onToggleSection(kind),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

