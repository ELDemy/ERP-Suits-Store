import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';

class DateNavigator extends StatelessWidget {
  const DateNavigator({
    super.key,
    required this.selectedDate,
    required this.firstDate,
    required this.lastDate,
    required this.onMove,
    required this.onChooseDate,
  });

  final DateTime selectedDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<int> onMove;
  final VoidCallback onChooseDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          key: const ValueKey('previous-day'),
          tooltip: l10n.previousDay,
          onPressed: selectedDate.isAfter(firstDate) ? () => onMove(-1) : null,
          icon: const Icon(LucideIcons.chevronLeftDir),
        ),
        Flexible(
          child: TextButton.icon(
            key: const ValueKey('appointment-date'),
            icon: const Icon(LucideIcons.calendarDays, size: 20),
            onPressed: onChooseDate,
            label: Text(
              formatDate(selectedDate, l10n.localeName),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('next-day'),
          tooltip: l10n.nextDay,
          onPressed: selectedDate.isBefore(lastDate) ? () => onMove(1) : null,
          icon: const Icon(LucideIcons.chevronRightDir),
        ),
      ],
    );
  }
}

