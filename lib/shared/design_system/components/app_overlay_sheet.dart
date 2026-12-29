import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';
import '../theme_extensions.dart';
import 'app_icon_button.dart';

/// Opens a modal bottom sheet below [compactWidth] (`720.0`) or a directional
/// side panel at [compactWidth] and wider. Escape dismisses both variants.
Future<T?> showAppOverlaySheet<T>({
  required BuildContext context,
  required String title,
  required String closeTooltip,
  required WidgetBuilder builder,
  double sidePanelWidth = 420,
}) {
  final isCompact = MediaQuery.sizeOf(context).width < compactWidth;
  if (isCompact) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => _SheetFrame(
        title: title,
        closeTooltip: closeTooltip,
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: builder(sheetContext),
      ),
    );
  }

  final reduced = MediaQuery.disableAnimationsOf(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: closeTooltip,
    barrierColor: Colors.black38,
    transitionDuration: reduced
        ? Duration.zero
        : const Duration(milliseconds: 180),
    pageBuilder: (dialogContext, _, _) => Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Material(
        color: Theme.of(dialogContext).colorScheme.surface,
        elevation: 8,
        child: SizedBox(
          width: sidePanelWidth.clamp(280.0, 560.0),
          height: double.infinity,
          child: SafeArea(
            child: _SheetFrame(
              title: title,
              closeTooltip: closeTooltip,
              isSidePanel: true,
              child: builder(dialogContext),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (dialogContext, animation, _, child) {
      if (reduced) return child;
      final isRtl = Directionality.of(dialogContext) == TextDirection.rtl;
      final offset = Tween<Offset>(
        begin: Offset(isRtl ? -1 : 1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic));
      return SlideTransition(position: offset, child: child);
    },
  );
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.closeTooltip,
    required this.child,
    this.isSidePanel = false,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String closeTooltip;
  final Widget child;
  final bool isSidePanel;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final density = context.densityTokens;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: isSidePanel ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  density.cardPadding,
                  density.itemGap,
                  density.itemGap,
                  density.itemGap,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    AppIconButton(
                      icon: LucideIcons.x,
                      tooltip: closeTooltip,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: semantic.border),
              Flexible(
                fit: isSidePanel ? FlexFit.tight : FlexFit.loose,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(density.cardPadding),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

