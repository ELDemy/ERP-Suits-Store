import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/density/cubit/display_density_cubit.dart';
import '../../../../shared/design_system/density/display_density.dart';

class DensitySelector extends StatelessWidget {
  const DensitySelector({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<DisplayDensityCubit, DisplayDensity>(
      builder: (context, selected) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.slidersHorizontal, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.displayDensity,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SelectionContainer.disabled(
              child: Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  for (final preset in DisplayDensity.values)
                    ChoiceChip(
                      key: ValueKey('density-${preset.storageKey}'),
                      label: Text(_label(l10n, preset)),
                      selected: selected == preset,
                      onSelected: (active) {
                        if (active) {
                          context
                              .read<DisplayDensityCubit>()
                              .selectDensity(preset);
                        }
                      },
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _label(AppLocalizations l10n, DisplayDensity density) =>
      switch (density) {
        DisplayDensity.compact => l10n.densityCompact,
        DisplayDensity.comfortable => l10n.densityComfortable,
        DisplayDensity.spacious => l10n.densitySpacious,
      };
}

