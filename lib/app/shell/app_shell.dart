import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/design_system/app_theme.dart';
import '../../shared/design_system/content_motion.dart';
import '../../shared/design_system/loading_skeleton.dart';
import '../../shared/design_system/page_content.dart';
import '../config/app_config.dart';
import 'components/compact_bar.dart';
import 'components/shell_sidebar.dart';
import 'components/shell_top_bar.dart';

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
    final active = widget.navigation.currentIndex;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= compactWidth;
        return Scaffold(
          bottomNavigationBar:
              wide || MediaQuery.viewInsetsOf(context).bottom > 0
              ? null
              : CompactBar(active: active, onSelect: _go),
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: !wide ? 0 : (_collapsed ? 70 : 190),
                  child: wide
                      ? ShellSidebar(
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
                      if (wide)
                        ShellTopBar(
                          onToggleSidebar: () =>
                              setState(() => _collapsed = !_collapsed),
                        ),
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
