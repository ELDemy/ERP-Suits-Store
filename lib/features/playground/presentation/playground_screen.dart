import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/brand_config.dart';
import '../../../shared/design_system/density/cubit/display_density_cubit.dart';
import '../../../shared/design_system/density/display_density.dart';
import '../../../shared/design_system/page_content.dart';
import 'components/playground_actions_section.dart';
import 'components/playground_controls_bar.dart';
import 'components/playground_fields_section.dart';
import 'components/playground_overlays_section.dart';
import 'components/playground_reference_list.dart';

/// Development-only component catalog screen guarded by `kDebugMode` in router.
class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  bool _useAlternateBrand = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final density = context.select<DisplayDensityCubit, DisplayDensity>(
      (cubit) => cubit.state,
    );
    final brand = _useAlternateBrand
        ? BrandConfig.sampleAlternate
        : BrandConfig.fiveStar;
    return Theme(
      data: buildAppTheme(brand: brand, density: density),
      child: PageContent(
        title: l10n.componentPlayground,
        compactBack: const BackButton(),
        wideBack: const BackButton(),
        children: [
          PlaygroundControlsBar(
            useAlternateBrand: _useAlternateBrand,
            onBrandChanged: (value) =>
                setState(() => _useAlternateBrand = value),
          ),
          SizedBox(height: density.sectionGap),
          const PlaygroundReferenceList(),
          SizedBox(height: density.sectionGap),
          const PlaygroundActionsSection(),
          SizedBox(height: density.sectionGap),
          const PlaygroundFieldsSection(),
          SizedBox(height: density.sectionGap),
          const PlaygroundOverlaysSection(),
        ],
      ),
    );
  }
}

