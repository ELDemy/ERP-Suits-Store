import 'package:material_ui/material_ui.dart';

import '../../../shared/design_system/app_theme.dart';
import '../../navigation/app_destinations.dart';
import 'destination_button.dart';

class CompactBar extends StatelessWidget {
  const CompactBar({super.key, required this.active, required this.onSelect});

  final int active;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Material(
        color: AppColors.navigation,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
              final perRow = constraints.maxWidth < 240 * scale ? 2 : 4;
              // Give longer labels such as Appointments room before sharing
              // the spare width evenly. The gold fill spans the whole cell.
              return Table(
                defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
                defaultVerticalAlignment:
                    TableCellVerticalAlignment.intrinsicHeight,
                children: [
                  for (
                    var start = 0;
                    start < AppDestination.values.length;
                    start += perRow
                  )
                    TableRow(
                      children: [
                        for (final destination
                            in AppDestination.values.skip(start).take(perRow))
                          DestinationButton(
                            destination: destination,
                            selected: active == destination.index,
                            onSelect: onSelect,
                            vertical: true,
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

