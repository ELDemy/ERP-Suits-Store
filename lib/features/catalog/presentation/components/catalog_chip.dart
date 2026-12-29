import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_theme.dart';

class CatalogChip extends StatelessWidget {
  const CatalogChip({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = theme.colorScheme.secondary;
    return FilterChip(
      avatar: Icon(
        selected ? LucideIcons.check : icon,
        size: 16,
        color: selected ? gold : AppColors.subdued,
      ),
      showCheckmark: false,
      label: Text(label),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? gold : theme.colorScheme.onSurface,
      ),
      selected: selected,
      onSelected: onSelected,
    );
  }
}

