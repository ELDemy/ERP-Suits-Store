import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/design_system/app_theme.dart';
import '../config/app_config.dart';
import '../navigation/app_destinations.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigation, required this.config});

  final StatefulNavigationShell navigation;
  final AppConfig config;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  bool _collapsed = false;

  void _go(int index) => widget.navigation.goBranch(
    index,
    initialLocation: index == widget.navigation.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = widget.navigation.currentIndex;
    final destinations = AppDestination.values;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= compactWidth;
        return Scaffold(
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  labelBehavior:
                      NavigationDestinationLabelBehavior.onlyShowSelected,
                  selectedIndex: active,
                  onDestinationSelected: _go,
                  destinations: [
                    for (final destination in destinations)
                      NavigationDestination(
                        icon: Icon(destination.icon),
                        label: destination.label(l10n),
                      ),
                  ],
                ),
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: !wide ? 0 : (_collapsed ? 70 : 190),
                  child: wide
                      ? _Sidebar(
                          config: widget.config,
                          collapsed: _collapsed,
                          active: active,
                          onSelect: _go,
                        )
                      : null,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Material(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            12,
                            6,
                            12,
                            6,
                          ),
                          child: Row(
                            children: [
                              if (wide)
                                IconButton(
                                  tooltip: l10n.toggleSidebar,
                                  onPressed: () =>
                                      setState(() => _collapsed = !_collapsed),
                                  icon: const Icon(LucideIcons.panelTop),
                                ),
                              Expanded(
                                child: SelectionArea(
                                  child: Text(
                                    l10n.branch,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              if (wide)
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
                                      style: const TextStyle(
                                        color: AppColors.alertText,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      if (!wide)
                        Container(
                          width: double.infinity,
                          alignment: AlignmentDirectional.centerStart,
                          color: AppColors.alertBackground,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          child: SelectionArea(
                            child: Text(
                              l10n.demo,
                              style: const TextStyle(
                                color: AppColors.alertText,
                              ),
                            ),
                          ),
                        ),
                      Expanded(child: widget.navigation),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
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
                    semanticLabel: config.brandName,
                  ),
          ),
          for (final (index, destination) in AppDestination.values.indexed)
            Tooltip(
              message: destination.label(l10n),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: TextButton(
                  onPressed: () => onSelect(index),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: Colors.white,
                    backgroundColor: active == index
                        ? const Color(0xff2e2a24)
                        : null,
                    shape: const RoundedRectangleBorder(
                      borderRadius: panelRadius,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                  ),
                  child: Row(
                    mainAxisAlignment: collapsed
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    children: [
                      Icon(destination.icon, color: AppColors.accent, size: 19),
                      if (!collapsed) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            destination.label(l10n),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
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
