import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/components/app_button.dart';
import '../../../../shared/design_system/components/app_confirm_dialog.dart';
import '../../../../shared/design_system/components/app_overlay_sheet.dart';
import '../../../../shared/design_system/components/app_state_view.dart';
import '../../../../shared/design_system/theme_extensions.dart';

class PlaygroundOverlaysSection extends StatefulWidget {
  const PlaygroundOverlaysSection({super.key});

  @override
  State<PlaygroundOverlaysSection> createState() =>
      _PlaygroundOverlaysSectionState();
}

class _PlaygroundOverlaysSectionState extends State<PlaygroundOverlaysSection> {
  String _lastResult = '';

  Future<void> _openConfirm(BuildContext context, {required bool danger}) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: danger ? l10n.playgroundDestructive : l10n.playgroundConfirm,
      message: l10n.playgroundDialogMessage,
      confirmLabel: danger ? l10n.playgroundDestructive : l10n.applyFilters,
      cancelLabel: l10n.cancel,
      isDestructive: danger,
    );
    if (!mounted) return;
    setState(
      () => _lastResult = confirmed ? l10n.confirmed : l10n.cancel,
    );
  }

  Future<void> _openSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return showAppOverlaySheet<void>(
      context: context,
      title: l10n.playgroundOpenSheet,
      closeTooltip: l10n.close,
      builder: (_) => Text(l10n.playgroundSheetBody),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final density = context.densityTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.playgroundOverlays,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: density.itemGap),
        SelectionContainer.disabled(
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppButton(
                label: l10n.playgroundConfirm,
                variant: AppButtonVariant.secondary,
                onPressed: () => _openConfirm(context, danger: false),
              ),
              AppButton(
                label: l10n.playgroundDestructive,
                variant: AppButtonVariant.destructive,
                onPressed: () => _openConfirm(context, danger: true),
              ),
              AppButton(
                label: l10n.playgroundOpenSheet,
                onPressed: () => _openSheet(context),
              ),
              if (_lastResult.isNotEmpty)
                Text(
                  _lastResult,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.semanticColors.subdued,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: density.itemGap),
        AppStateView.empty(
          title: l10n.playgroundEmptyTitle,
          message: l10n.playgroundEmptyMessage,
        ),
        SizedBox(height: density.itemGap),
        AppStateView.error(
          title: l10n.playgroundErrorTitle,
          message: l10n.playgroundErrorMessage,
          actionLabel: l10n.retry,
          onAction: () => setState(() => _lastResult = l10n.retry),
        ),
      ],
    );
  }
}
