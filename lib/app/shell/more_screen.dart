import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/design_system/app_theme.dart';
import '../../shared/design_system/page_content.dart';
import '../router/app_routes.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PageContent(
      title: l10n.more,
      children: [
        SelectionContainer.disabled(
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(LucideIcons.boxes, color: AppColors.gold),
                  title: Text(l10n.inventory),
                  trailing: const Icon(LucideIcons.chevronRightDir, size: 18),
                  onTap: () => context.goNamed(AppRoutes.inventoryName),
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(LucideIcons.settings, color: AppColors.gold),
                  title: Text(l10n.settings),
                  trailing: const Icon(LucideIcons.chevronRightDir, size: 18),
                  onTap: () => context.goNamed(AppRoutes.settingsName),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
