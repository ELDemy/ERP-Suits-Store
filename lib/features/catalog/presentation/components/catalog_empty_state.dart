import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_theme.dart';

class CatalogEmptyState extends StatelessWidget {
  const CatalogEmptyState({
    super.key,
    required this.message,
    required this.actionLabel,
    required this.onReset,
  });

  final String message;
  final String actionLabel;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 56),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.alertBackground,
              child: Icon(LucideIcons.searchX, size: 28),
            ),
            const SizedBox(height: 16),
            Text(message, style: Theme.of(context).textTheme.titleMedium),
            if (onReset != null) ...[
              const SizedBox(height: 12),
              SelectionContainer.disabled(
                child: OutlinedButton.icon(
                  onPressed: onReset,
                  icon: const Icon(LucideIcons.rotateCcw, size: 16),
                  label: Text(actionLabel),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

