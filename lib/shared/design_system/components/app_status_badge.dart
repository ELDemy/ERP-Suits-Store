import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme_extensions.dart';

enum AppStatusTone { neutral, success, warning, error, info, accent }

/// Semantic status chip that always pairs an icon with readable text.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    this.tone = AppStatusTone.neutral,
    this.icon,
  });

  final String label;
  final AppStatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final (foreground, background, defaultIcon) = switch (tone) {
      AppStatusTone.neutral => (
        semantic.subdued,
        semantic.canvas,
        LucideIcons.circleDot,
      ),
      AppStatusTone.success => (
        semantic.success,
        semantic.success.withValues(alpha: 0.12),
        LucideIcons.circleCheck,
      ),
      AppStatusTone.warning => (
        semantic.warning,
        semantic.warning.withValues(alpha: 0.12),
        LucideIcons.triangleAlert,
      ),
      AppStatusTone.error => (
        semantic.error,
        semantic.error.withValues(alpha: 0.12),
        LucideIcons.circleAlert,
      ),
      AppStatusTone.info => (
        semantic.info,
        semantic.info.withValues(alpha: 0.12),
        LucideIcons.info,
      ),
      AppStatusTone.accent => (
        semantic.alertText,
        semantic.alertBackground,
        LucideIcons.sparkles,
      ),
    };

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: const BorderRadius.all(Radius.circular(6)),
          border: Border.all(color: foreground.withValues(alpha: 0.24)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon ?? defaultIcon, size: 15, color: foreground),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

