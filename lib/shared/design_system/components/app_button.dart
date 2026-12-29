import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../theme_extensions.dart';

enum AppButtonVariant { primary, secondary, destructive }

/// Shared action button supporting primary, secondary, destructive, loading,
/// and disabled states with a visible focus ring.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final colors = Theme.of(context).colorScheme;
    final effectivePressed = isLoading ? null : onPressed;
    final spinnerColor = variant == AppButtonVariant.secondary
        ? colors.onSurface
        : Colors.white;
    final content = _AppButtonContent(
      label: label,
      icon: icon,
      isLoading: isLoading,
      spinnerColor: spinnerColor,
    );
    final side = WidgetStateBorderSide.resolveWith((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: semantic.gold, width: 2);
      }
      if (variant == AppButtonVariant.secondary) {
        return BorderSide(
          color: states.contains(WidgetState.disabled)
              ? semantic.border
              : semantic.controlBorder,
        );
      }
      return BorderSide.none;
    });

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: effectivePressed,
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          shape: const RoundedRectangleBorder(borderRadius: panelRadius),
          side: side,
        ),
        child: content,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: effectivePressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.onSurface,
          shape: const RoundedRectangleBorder(borderRadius: panelRadius),
          side: side,
        ),
        child: content,
      ),
      AppButtonVariant.destructive => FilledButton(
        onPressed: effectivePressed,
        style: FilledButton.styleFrom(
          backgroundColor: semantic.error,
          foregroundColor: Colors.white,
          shape: const RoundedRectangleBorder(borderRadius: panelRadius),
          side: side,
        ),
        child: content,
      ),
    };

    return expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

class _AppButtonContent extends StatelessWidget {
  const _AppButtonContent({
    required this.label,
    required this.icon,
    required this.isLoading,
    required this.spinnerColor,
  });

  final String label;
  final IconData? icon;
  final bool isLoading;
  final Color spinnerColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (isLoading) ...[
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2, color: spinnerColor),
        ),
        const SizedBox(width: 8),
      ] else if (icon != null) ...[
        Icon(icon, size: 18),
        const SizedBox(width: 8),
      ],
      Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
    ],
  );
}

