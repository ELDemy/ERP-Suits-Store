import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../theme_extensions.dart';

/// Shared accessible icon button with visible focus outline and tooltip.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isDestructive = false,
    this.isSelected = false,
    this.minSize = 48,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isDestructive;
  final bool isSelected;
  final double minSize;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final foreground = isDestructive
        ? semantic.error
        : isSelected
        ? semantic.gold
        : Theme.of(context).colorScheme.onSurface;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        foregroundColor: foreground,
        backgroundColor: isSelected ? semantic.alertBackground : null,
        minimumSize: Size(minSize, minSize),
        shape: const RoundedRectangleBorder(borderRadius: panelRadius),
        side: WidgetStateBorderSide.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return BorderSide(color: semantic.gold, width: 2);
          }
          if (isSelected) return BorderSide(color: semantic.gold);
          return BorderSide.none;
        }),
      ),
    );
  }
}

