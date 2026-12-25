import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/design_system/app_theme.dart';
import '../../shared/design_system/content_motion.dart';
import '../../shared/design_system/loading_skeleton.dart';
import '../../shared/design_system/page_content.dart';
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= compactWidth;
        return Scaffold(
          bottomNavigationBar:
              wide || MediaQuery.viewInsetsOf(context).bottom > 0
              ? null
              : _CompactBar(active: active, onSelect: _go),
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
                      if (wide) ...[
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
                      ],
                      Expanded(
                        child: PageBrand(
                          logo: Image.asset(
                            widget.config.compactLogoAsset ??
                                widget.config.logoAsset,
                            frameBuilder: shimmerFrame,
                            semanticLabel: widget.config.brandName,
                            fit: BoxFit.contain,
                          ),
                          child: ContentFade(
                            revision: active,
                            duration: const Duration(milliseconds: 180),
                            child: widget.navigation,
                          ),
                        ),
                      ),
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

class _DestinationButton extends StatelessWidget {
  const _DestinationButton({
    required this.destination,
    required this.selected,
    required this.onSelect,
    this.collapsed = false,
    this.vertical = false,
  });

  final AppDestination destination;
  final bool selected;
  final ValueChanged<int> onSelect;
  final bool collapsed;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final label = destination.label(AppLocalizations.of(context)!);
    final icon = Icon(destination.icon, size: vertical ? 22 : 19);
    final text = Text(
      label,
      textAlign: vertical ? TextAlign.center : TextAlign.start,
    );
    return Semantics(
      selected: selected,
      label: collapsed ? label : null,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: TextButton(
          onPressed: () => onSelect(destination.index),
          style: TextButton.styleFrom(
            animationDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            minimumSize: Size(48, vertical ? 56 : 48),
            foregroundColor: selected ? AppColors.navigation : AppColors.canvas,
            backgroundColor: selected ? AppColors.accent : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: vertical ? BorderRadius.circular(22) : panelRadius,
            ),
            padding: vertical
                ? const EdgeInsets.symmetric(horizontal: 2, vertical: 4)
                : const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            textStyle: TextStyle(
              fontSize: vertical ? 12 : 15,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          child: vertical
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [icon, const SizedBox(height: 2), text],
                )
              : Row(
                  mainAxisAlignment: collapsed
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    icon,
                    if (!collapsed) ...[
                      const SizedBox(width: 10),
                      Expanded(child: text),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _CompactBar extends StatelessWidget {
  const _CompactBar({required this.active, required this.onSelect});

  final int active;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Material(
        color: AppColors.navigation,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
              final perRow = constraints.maxWidth < 240 * scale ? 2 : 4;
              // Give longer labels such as Appointments room before sharing
              // the spare width evenly. The gold fill spans the whole cell.
              return Table(
                defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
                defaultVerticalAlignment:
                    TableCellVerticalAlignment.intrinsicHeight,
                children: [
                  for (
                    var start = 0;
                    start < AppDestination.values.length;
                    start += perRow
                  )
                    TableRow(
                      children: [
                        for (final destination
                            in AppDestination.values.skip(start).take(perRow))
                          _DestinationButton(
                            destination: destination,
                            selected: active == destination.index,
                            onSelect: onSelect,
                            vertical: true,
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      ),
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
                    frameBuilder: shimmerFrame,
                    semanticLabel: config.brandName,
                  ),
          ),
          for (final destination in AppDestination.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _DestinationButton(
                destination: destination,
                selected: active == destination.index,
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
