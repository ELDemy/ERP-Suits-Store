import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

enum AppDestination {
  home(LucideIcons.house),
  appointments(LucideIcons.calendarDays),
  cashier(LucideIcons.shoppingCart),
  more(LucideIcons.layoutGrid);

  const AppDestination(this.icon);
  final IconData icon;

  String label(AppLocalizations l10n) => switch (this) {
    home => l10n.home,
    appointments => l10n.appointments,
    cashier => l10n.cashier,
    more => l10n.more,
  };
}
