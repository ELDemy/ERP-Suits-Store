import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';

class ShellTopBar extends StatelessWidget {
  const ShellTopBar({super.key, required this.onToggleSidebar});

  final VoidCallback onToggleSidebar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 6),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.toggleSidebar,
                  onPressed: onToggleSidebar,
                  icon: const Icon(LucideIcons.panelTop),
                ),
                Expanded(
                  child: SelectionArea(
                    child: Text(
                      l10n.branch,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.alertBackground,
                    borderRadius: panelRadius,
                  ),
                  child: SelectionArea(
                    child: Text(
                      l10n.demo,
                      style: const TextStyle(color: AppColors.alertText),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}

