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
    this.compactBack,
    this.scrollController,
    this.loading = false,
    this.loadingLayout = LoadingLayout.list,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;
  final BackButton? compactBack;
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
                    _CompactLogo(logo: brand.logo),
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
                  ?compactBack,
                ],
              ),
            ),
          ),
        Expanded(
          child: Container(
            margin: EdgeInsets.all(compact ? 8 : 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: panelRadius,
              boxShadow: const [AppColors.panelShadow],
            ),
            clipBehavior: Clip.antiAlias,
            child: SelectionArea(
              child: ListView(
                controller: scrollController,
                padding: EdgeInsets.all(compact ? 12 : 20),
                children: [
                  if (!compact || actions.isNotEmpty) ...[
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        if (!compact)
                          Text(
                            title,
                            style: Theme.of(context).textTheme.headlineMedium,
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
      ],
    );
  }
}

class _CompactLogo extends StatelessWidget {
  const _CompactLogo({required this.logo});

  final Widget logo;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1.0 : 0.0, end: 1.0),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      child: Container(
        width: 66,
        height: 44,
        padding: const EdgeInsets.fromLTRB(1, 1, 1, 2),
        decoration: const BoxDecoration(
          borderRadius: panelRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xfff4dfb4), AppColors.accent, AppColors.gold],
          ),
          boxShadow: [
            BoxShadow(color: Color(0xff594422), offset: Offset(0, 2)),
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 6,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          foregroundDecoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0x38ffffff),
                Colors.transparent,
                Color(0x18ffffff),
              ],
              stops: [0, 0.46, 1],
            ),
          ),
          child: logo,
        ),
      ),
      builder: (_, progress, child) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.002)
          ..rotateX((1 - progress) * -0.24)
          ..rotateY((1 - progress) * 0.28),
        child: child,
      ),
    );
  }
}
