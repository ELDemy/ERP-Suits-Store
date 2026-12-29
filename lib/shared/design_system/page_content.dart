import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'components/compact_logo.dart';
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
    this.compactBack,
    this.wideBack,
    this.scrollController,
    this.loading = false,
    this.loadingLayout = LoadingLayout.list,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;
  final BackButton? compactBack;
  final Widget? wideBack;
  final ScrollController? scrollController;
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
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
              child: Row(
                textDirection: TextDirection.ltr,
                children: [
                  if (brand != null) ...[
                    CompactLogo(logo: brand.logo),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.right,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  if (compactBack != null)
                    Directionality(
                      textDirection: Directionality.of(context),
                      child: compactBack!,
                    ),
                ],
              ),
            ),
          ),
        Expanded(
          child: Container(
            margin: EdgeInsets.all(compact ? 8 : 12),
            padding: EdgeInsets.symmetric(vertical: compact ? 12 : 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: panelRadius,
              boxShadow: const [AppColors.panelShadow],
            ),
            clipBehavior: Clip.antiAlias,
            child: ClipRect(
              child: SelectionArea(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 20,
                    vertical: 4,
                  ),
                children: [
                  if (!compact || actions.isNotEmpty) ...[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        if (!compact)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (wideBack != null) ...[
                                SelectionContainer.disabled(child: wideBack!),
                                const SizedBox(width: 4),
                              ],
                              Flexible(
                                child: Text(
                                  title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                              ),
                            ],
                          ),
                        ...actions,
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                    if (loading) LoadingSkeleton(loadingLayout) else ...children,
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
