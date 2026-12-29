import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_theme.dart';

class SchedulePanel extends StatelessWidget {
  const SchedulePanel({super.key, required this.children});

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

