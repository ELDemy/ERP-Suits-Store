import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/appointments/presentation/appointments_screen.dart';
import '../../features/cashier/cashier_cubit.dart';
import '../../features/cashier/presentation/cashier_screen.dart';
import '../../features/cashier/presentation/product_picker_screen.dart';
import '../../features/catalog/demo_catalog.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/product_details_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import '../config/app_config.dart';
import '../shell/app_shell.dart';
import '../shell/more_screen.dart';

GoRouter createAppRouter(AppConfig config, GetIt container) => GoRouter(
  initialLocation: '/',
  errorBuilder: (_, _) => const _UnavailablePage(),
  routes: config.showDemo
      ? [
          GoRoute(path: '/settings', redirect: (_, _) => '/more/settings'),
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) =>
                AppShell(navigation: shell, config: config),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (_, _) => const HomeScreen(),
                    routes: [
                      GoRoute(
                        name: 'product',
                        path: 'products/:code',
                        builder: (_, state) {
                          final match = demoCatalog
                              .where(
                                (p) => p.code == state.pathParameters['code'],
                              )
                              .firstOrNull;
                          return match == null
                              ? const _UnavailablePage()
                              : ProductDetailsScreen(product: match);
                        },
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/appointments',
                    builder: (_, _) => const AppointmentsScreen(),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  ShellRoute(
                    builder: (_, _, child) => BlocProvider(
                      create: (_) => container<CashierCubit>(),
                      child: child,
                    ),
                    routes: [
                      GoRoute(
                        path: '/cashier',
                        builder: (_, _) => const CashierScreen(),
                        routes: [
                          GoRoute(
                            path: 'products',
                            builder: (_, _) => const ProductPickerScreen(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/more',
                    builder: (_, _) => const MoreScreen(),
                    routes: [
                      GoRoute(
                        name: 'settings',
                        path: 'settings',
                        builder: (_, _) => const SettingsScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ]
      : [
          GoRoute(
            path: '/',
            builder: (_, _) => _ReleaseLanding(config: config),
          ),
        ],
);

class _ReleaseLanding extends StatelessWidget {
  const _ReleaseLanding({required this.config});
  final AppConfig config;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text(config.brandName)));
}

class _UnavailablePage extends StatelessWidget {
  const _UnavailablePage();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.missingPage),
            TextButton(
              onPressed: () => context.go('/'),
              child: Text(l10n.backHome),
            ),
          ],
        ),
      ),
    );
  }
}
