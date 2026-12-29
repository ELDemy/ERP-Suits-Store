import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/content_motion.dart';
import '../../../shared/design_system/page_content.dart';
import 'cubit/cashier_cubit.dart';
import 'cubit/cashier_state.dart';

class CashierScreen extends StatelessWidget {
  const CashierScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<CashierCubit, CashierState>(
      builder: (context, state) {
        final isLoading =
            state is CashierInitialState || state is CashierLoadingState;
        return PageContent(
          title: l10n.cashier,
          loading: isLoading,
          actions: [
            FilledButton.icon(
              onPressed: () => context.push(AppRoutes.cashierProducts),
              icon: const Icon(LucideIcons.plus, size: 18),
              label: SelectionContainer.disabled(
                child: Text(l10n.pickProducts),
              ),
            ),
          ],
          children: [
            switch (state) {
              CashierErrorState(:final message) => Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                child: ListTile(title: Text(message)),
              ),
              CashierLoadedState(:final products, :final total) => ContentFade(
                revision: products,
                child: Card(
                  elevation: 0,
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      if (products.isEmpty)
                        ListTile(title: Text(l10n.emptyCart)),
                      for (final p in products)
                        ListTile(
                          title: Text(p.name(l10n)),
                          subtitle: Text(
                            '${formatAmount(p.salePrice)} ${l10n.currency}',
                          ),
                          trailing: TextButton(
                            onPressed: () => context
                                .read<CashierCubit>()
                                .removeProduct(p.code),
                            child: SelectionContainer.disabled(
                              child: Text(l10n.remove),
                            ),
                          ),
                        ),
                      if (products.isNotEmpty)
                        ListTile(
                          title: Text(l10n.total),
                          subtitle: Text(
                            '${formatAmount(total)} ${l10n.currency}',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              _ => const SizedBox.shrink(),
            },
          ],
        );
      },
    );
  }
}
