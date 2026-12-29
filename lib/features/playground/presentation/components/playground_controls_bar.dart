import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/locale/cubit/locale_cubit.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/brand_config.dart';
import '../../../../shared/design_system/density/cubit/display_density_cubit.dart';
import '../../../../shared/design_system/density/display_density.dart';
import '../../../../shared/design_system/theme_extensions.dart';

class PlaygroundControlsBar extends StatelessWidget {
  const PlaygroundControlsBar({
    super.key,
    required this.useAlternateBrand,
    required this.onBrandChanged,
  });

  final bool useAlternateBrand;
  final ValueChanged<bool> onBrandChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final density = context.densityTokens;
    final locale = Localizations.localeOf(context);
    final selectedDensity = context.select<DisplayDensityCubit, DisplayDensity>(
      (cubit) => cubit.state,
    );
    return SelectionContainer.disabled(
      child: Container(
        padding: EdgeInsets.all(density.cardPadding),
        decoration: BoxDecoration(
          color: context.semanticColors.canvas,
          borderRadius: const BorderRadius.all(Radius.circular(11)),
          border: Border.all(color: context.semanticColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.playgroundBrand,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                ChoiceChip(
                  key: const ValueKey('brand-five-star'),
                  label: Text(BrandConfig.fiveStar.brandName),
                  selected: !useAlternateBrand,
                  onSelected: (active) {
                    if (active) onBrandChanged(false);
                  },
                ),
                ChoiceChip(
                  key: const ValueKey('brand-alternate'),
                  label: Text(BrandConfig.sampleAlternate.brandName),
                  selected: useAlternateBrand,
                  onSelected: (active) {
                    if (active) onBrandChanged(true);
                  },
                ),
              ],
            ),
            SizedBox(height: density.itemGap),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.displayDensity,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                for (final preset in DisplayDensity.values)
                  ChoiceChip(
                    key: ValueKey('pg-density-${preset.storageKey}'),
                    label: Text(_densityLabel(l10n, preset)),
                    selected: selectedDensity == preset,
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
            SizedBox(height: density.itemGap),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.language,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                for (final supported in AppLocalizations.supportedLocales)
                  ChoiceChip(
                    key: ValueKey('pg-locale-${supported.languageCode}'),
                    label: Text(
                      supported.languageCode == 'ar'
                          ? l10n.languageArabic
                          : l10n.languageEnglish,
                    ),
                    selected: locale.languageCode == supported.languageCode,
                    onSelected: (active) {
                      if (active) {
                        context.read<LocaleCubit>().selectLanguage(supported);
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _densityLabel(AppLocalizations l10n, DisplayDensity density) =>
      switch (density) {
        DisplayDensity.compact => l10n.densityCompact,
        DisplayDensity.comfortable => l10n.densityComfortable,
        DisplayDensity.spacious => l10n.densitySpacious,
      };
}
