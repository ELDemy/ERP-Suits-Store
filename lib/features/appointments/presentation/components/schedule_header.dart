import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_theme.dart';

class ScheduleHeader extends StatelessWidget {
  const ScheduleHeader({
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

