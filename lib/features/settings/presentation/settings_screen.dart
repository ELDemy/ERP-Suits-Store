import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/locale/cubit/locale_cubit.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/page_content.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../../shared/design_system/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = Localizations.localeOf(context);
    return PageContent(
      title: l10n.settings,
      compactBack: const BackButton(),
      loadingLayout: LoadingLayout.preferences,
      actions: [
        if (MediaQuery.sizeOf(context).width >= compactWidth)
          const SelectionContainer.disabled(child: BackButton()),
      ],
      children: [
        Row(
          children: [
            const Icon(LucideIcons.languages, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.language,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SelectionContainer.disabled(
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              for (final locale in AppLocalizations.supportedLocales)
                ChoiceChip(
                  label: Text(
                    locale.languageCode == 'ar'
                        ? l10n.languageArabic
                        : l10n.languageEnglish,
                  ),
                  selected: selected.languageCode == locale.languageCode,
                  onSelected: (active) {
                    if (active) {
                      context.read<LocaleCubit>().selectLanguage(locale);
                    }
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
