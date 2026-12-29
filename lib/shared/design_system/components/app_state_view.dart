import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../theme_extensions.dart';
import 'app_button.dart';

/// Shared empty and error state panel with optional action or retry button.
class AppStateView extends StatelessWidget {
  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  const AppStateView.empty({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = LucideIcons.inbox,
  }) : isError = false;

  const AppStateView.error({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.icon = LucideIcons.circleAlert,
  }) : isError = true;

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final density = context.densityTokens;
    final iconColor = isError ? semantic.error : semantic.subdued;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(density.cardPadding + 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: panelRadius,
        border: Border.all(
          color: isError
              ? semantic.error.withValues(alpha: 0.35)
              : semantic.border,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: iconColor),
          SizedBox(height: density.itemGap),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: isError ? semantic.error : null,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: semantic.subdued,
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: density.itemGap + 4),
            AppButton(
              label: actionLabel!,
              icon: isError ? LucideIcons.rotateCw : null,
              variant: isError
                  ? AppButtonVariant.secondary
                  : AppButtonVariant.primary,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

