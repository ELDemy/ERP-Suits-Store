import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/locale/cubit/locale_cubit.dart';
import '../../../app/router/app_routes.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/components/app_button.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../../shared/design_system/page_content.dart';
import 'components/account_sync_section.dart';
import 'components/density_selector.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = Localizations.localeOf(context);
    return PageContent(
      title: l10n.settings,
      compactBack: const BackButton(),
      wideBack: const BackButton(),
      loadingLayout: LoadingLayout.preferences,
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
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 24),
        const DensitySelector(),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 24),
        const AccountSyncSection(),
        if (kDebugMode) ...[
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          SelectionContainer.disabled(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: l10n.componentPlayground,
                icon: LucideIcons.palette,
                variant: AppButtonVariant.secondary,
                onPressed: () => context.push(AppRoutes.playground),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
