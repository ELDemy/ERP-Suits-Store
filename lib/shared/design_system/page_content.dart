import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'loading_skeleton.dart';

/// The shell supplies the active organization's branding to its nested routes.
class PageBrand extends InheritedWidget {
  const PageBrand({super.key, required this.logo, required super.child});

  final Widget logo;

  @override
  bool updateShouldNotify(PageBrand oldWidget) => logo != oldWidget.logo;
}

class PageContent extends StatelessWidget {
  const PageContent({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
    this.compactAction,
    this.compactSubtitle,
    this.loading = false,
    this.loadingLayout = LoadingLayout.list,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;
  final Widget? compactAction;
  final String? compactSubtitle;
  final bool loading;
  final LoadingLayout loadingLayout;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < compactWidth;
    final brand = context.dependOnInheritedWidgetOfExactType<PageBrand>();
    return Column(
      children: [
        if (compact)
          Material(
            color: Theme.of(context).colorScheme.surface,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 8, 6),
              child: Row(
                children: [
                  if (brand != null) ...[
                    SizedBox(width: 54, height: 44, child: brand.logo),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(header: true, child: Text(title, maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium)),
                        if (compactSubtitle != null)
                          Text(compactSubtitle!, maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  if (compactAction != null) compactAction!,
                ],
              ),
            ),
          ),
        Expanded(child: Container(
      margin: EdgeInsets.all(compact ? 8 : 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: panelRadius,
        boxShadow: const [AppColors.panelShadow],
      ),
      clipBehavior: Clip.antiAlias,
      child: SelectionArea(
        child: ListView(
          padding: EdgeInsets.all(compact ? 12 : 20),
          children: [
            if (!compact || actions.isNotEmpty) ...[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                if (!compact) Text(title, style: Theme.of(context).textTheme.headlineMedium),
                ...actions,
              ],
            ),
            const SizedBox(height: 16),
            ],
            if (loading) LoadingSkeleton(loadingLayout) else ...children,
          ],
        ),
      ),
    )),
      ],
    );
  }
}
