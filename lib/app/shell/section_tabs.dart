import 'package:material_ui/material_ui.dart';

class SectionTabs extends StatelessWidget {
  const SectionTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 12,
        children: [
          for (final (index, label) in labels.indexed)
            Semantics(
              selected: selectedIndex == index,
              child: SelectionContainer.disabled(
                child: TextButton(
                  key: ValueKey('section-tab-$index'),
                  style: TextButton.styleFrom(
                    shape: const RoundedRectangleBorder(),
                    foregroundColor: selectedIndex == index
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                  onPressed: () => onChanged(index),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: selectedIndex == index
                          ? FontWeight.w700
                          : FontWeight.w500,
                      decoration: selectedIndex == index
                          ? TextDecoration.underline
                          : null,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      const Divider(height: 1),
    ],
  );
}
