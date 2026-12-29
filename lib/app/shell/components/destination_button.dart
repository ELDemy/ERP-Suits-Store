import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../navigation/app_destinations.dart';

class DestinationButton extends StatelessWidget {
  const DestinationButton({
    super.key,
    required this.destination,
    required this.selected,
    required this.onSelect,
    this.collapsed = false,
    this.vertical = false,
  });

  final AppDestination destination;
  final bool selected;
  final ValueChanged<int> onSelect;
  final bool collapsed;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final label = destination.label(AppLocalizations.of(context)!);
    final icon = Icon(destination.icon, size: vertical ? 22 : 19);
    final text = Text(
      label,
      textAlign: vertical ? TextAlign.center : TextAlign.start,
    );
    return Semantics(
      selected: selected,
      label: collapsed ? label : null,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: TextButton(
          onPressed: () => onSelect(destination.index),
          style: TextButton.styleFrom(
            animationDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            minimumSize: Size(48, vertical ? 56 : 48),
            foregroundColor: selected ? AppColors.navigation : AppColors.canvas,
            backgroundColor: selected ? AppColors.accent : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: vertical ? BorderRadius.circular(22) : panelRadius,
            ),
            padding: vertical
                ? const EdgeInsets.symmetric(horizontal: 2, vertical: 4)
                : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            textStyle: TextStyle(
              fontSize: vertical ? 12 : 15,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          child: vertical
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [icon, const SizedBox(height: 2), text],
                )
              : Row(
                  mainAxisAlignment: collapsed
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    icon,
                    if (!collapsed) ...[
                      const SizedBox(width: 10),
                      Expanded(child: text),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

