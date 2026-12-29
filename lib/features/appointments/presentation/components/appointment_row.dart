import 'package:material_ui/material_ui.dart';

import '../../../../l10n/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/app_theme.dart';
import '../../demo_appointments.dart';

class AppointmentRow extends StatelessWidget {
  const AppointmentRow({super.key, required this.event});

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

class AppointmentRowList extends StatelessWidget {
  const AppointmentRowList({super.key, required this.events});

  final List<PreviewAppointment> events;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Text(l10n.noAppointments),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final event in events) AppointmentRow(event: event)],
    );
  }
}

