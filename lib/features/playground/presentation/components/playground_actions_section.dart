import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/components/app_button.dart';
import '../../../../shared/design_system/components/app_icon_button.dart';
import '../../../../shared/design_system/components/app_status_badge.dart';
import '../../../../shared/design_system/theme_extensions.dart';

class PlaygroundActionsSection extends StatefulWidget {
  const PlaygroundActionsSection({super.key});

  @override
  State<PlaygroundActionsSection> createState() =>
      _PlaygroundActionsSectionState();
}

class _PlaygroundActionsSectionState extends State<PlaygroundActionsSection> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final density = context.densityTokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.playgroundActions,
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
                label: l10n.playgroundPrimary,
                icon: LucideIcons.check,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.playgroundSecondary,
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.playgroundDestructive,
                variant: AppButtonVariant.destructive,
                icon: LucideIcons.trash2,
                onPressed: () {},
              ),
              AppButton(
                label: l10n.playgroundLoading,
                isLoading: _isLoading,
                onPressed: () => setState(() => _isLoading = !_isLoading),
              ),
              AppButton(
                label: l10n.playgroundDisabled,
                onPressed: null,
              ),
              AppIconButton(
                icon: LucideIcons.bookmark,
                tooltip: l10n.playgroundSecondary,
                isSelected: true,
                onPressed: () {},
              ),
              AppIconButton(
                icon: LucideIcons.trash2,
                tooltip: l10n.playgroundDestructive,
                isDestructive: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
        SizedBox(height: density.itemGap),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AppStatusBadge(label: l10n.confirmed, tone: AppStatusTone.success),
            AppStatusBadge(
              label: l10n.awaitingReceipt,
              tone: AppStatusTone.warning,
            ),
            AppStatusBadge(label: l10n.statusError, tone: AppStatusTone.error),
            AppStatusBadge(label: l10n.inProgress, tone: AppStatusTone.info),
            AppStatusBadge(label: l10n.scheduled, tone: AppStatusTone.neutral),
            AppStatusBadge(label: l10n.rent, tone: AppStatusTone.accent),
          ],
        ),
      ],
    );
  }
}
