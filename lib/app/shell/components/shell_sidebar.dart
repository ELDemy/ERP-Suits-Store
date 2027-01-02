import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../config/app_config.dart';
import '../../navigation/app_destinations.dart';
import '../../router/app_routes.dart';
import 'destination_button.dart';

class ShellSidebar extends StatelessWidget {
  const ShellSidebar({
    super.key,
    required this.config,
    required this.collapsed,
    required this.active,
    required this.onSelect,
  });

  final AppConfig config;
  final bool collapsed;
  final int active;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final onInventory = GoRouterState.of(context)
        .uri
        .path
        .startsWith(AppRoutes.inventory);
    return Material(
      color: AppColors.navigation,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(9, 24, 9, 12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 24),
            child: collapsed
                ? const Icon(LucideIcons.store, color: AppColors.accent)
                : Image.asset(
                    config.logoAsset,
                    frameBuilder: shimmerFrame,
                    semanticLabel: config.brandName,
                  ),
          ),
          for (final destination in AppDestination.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: DestinationButton(
                destination: destination,
                selected: !onInventory && active == destination.index,
                onSelect: onSelect,
                collapsed: collapsed,
              ),
            ),
          if (!collapsed) ...[
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                l10n.storeManagement,
                style: const TextStyle(color: AppColors.accent),
              ),
            ),
            for (final label in <String>[
              l10n.customers,
              l10n.inventory,
              l10n.preparation,
              l10n.purchasing,
              l10n.finance,
              l10n.administration,
              l10n.reports,
            ])
              if (label == l10n.inventory)
                _SidebarLinkItem(
                  label: label,
                  icon: LucideIcons.boxes,
                  selected: GoRouterState.of(context)
                      .uri
                      .path
                      .startsWith(AppRoutes.inventory),
                  onPressed: () => context.go(AppRoutes.inventory),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 8,
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(color: Color(0xffa39e95)),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _SidebarLinkItem extends StatelessWidget {
  const _SidebarLinkItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          backgroundColor: selected ? AppColors.accent : Colors.transparent,
          foregroundColor:
              selected ? AppColors.navigation : const Color(0xffe7e2d9),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        icon: Icon(icon, size: 17),
        label: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

