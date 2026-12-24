import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';

class PageContent extends StatelessWidget {
  const PageContent({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < compactWidth;
    return Container(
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
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
                ...actions,
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}
