import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/appointments/presentation/appointments_screen.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/cashier/presentation/cubit/cashier_cubit.dart';
import '../../features/cashier/presentation/cashier_screen.dart';
import '../../features/cashier/presentation/product_picker_screen.dart';
import '../../core/storage/media_capture_service.dart';
import '../../features/catalog/presentation/cubit/catalog_browser_cubit.dart';
import '../../features/catalog/presentation/cubit/inventory_cubit.dart';
import '../../features/catalog/presentation/cubit/product_details_cubit.dart';
import '../../features/catalog/presentation/inventory_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/product_details_screen.dart';
import '../../features/playground/presentation/playground_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import '../config/app_config.dart';
import '../shell/app_shell.dart';
import '../shell/more_screen.dart';
import 'app_routes.dart';

GoRouter createAppRouter(AppConfig config, GetIt container) => GoRouter(
  initialLocation: AppRoutes.home,
  errorBuilder: (_, _) => const _UnavailablePage(),
  routes: [
    GoRoute(
      name: AppRoutes.loginName,
      path: AppRoutes.login,
      builder: (_, _) => LoginScreen(
        config: config,
        returnOnSuccess: config.showDemo,
      ),
    ),
    ...(config.showDemo
      ? [
          GoRoute(
            path: AppRoutes.settingsRedirect,
            redirect: (_, _) => AppRoutes.settings,
          ),
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) =>
                AppShell(navigation: shell, config: config),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppRoutes.home,
                    builder: (_, _) => BlocProvider(
                      create: (_) => container<CatalogBrowserCubit>(),
                      child: const HomeScreen(),
                    ),
                    routes: [
                      GoRoute(
                        name: AppRoutes.productName,
                        path: AppRoutes.productSegment,
                        builder: (_, state) {
                          final variantId =
                              state.pathParameters[AppRoutes.productCodeParam];
                          if (variantId == null || variantId.isEmpty) {
                            return const _UnavailablePage();
                          }
                          return BlocProvider(
                            create: (_) => container<ProductDetailsCubit>(),
                            child: ProductDetailsScreen(variantId: variantId),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: AppRoutes.appointments,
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
                        path: AppRoutes.cashier,
                        builder: (_, _) => const CashierScreen(),
                        routes: [
                          GoRoute(
                            path: AppRoutes.cashierProductsSegment,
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
                    path: AppRoutes.more,
                    builder: (_, _) => const MoreScreen(),
                    routes: [
                      GoRoute(
                        name: AppRoutes.settingsName,
                        path: AppRoutes.settingsSegment,
                        builder: (_, _) => const SettingsScreen(),
                      ),
                      GoRoute(
                        name: AppRoutes.inventoryName,
                        path: AppRoutes.inventorySegment,
                        builder: (_, _) => BlocProvider(
                          create: (_) => container<InventoryCubit>(),
                          child: InventoryScreen(
                            mediaCaptureService:
                                container<MediaCaptureService>(),
                          ),
                        ),
                      ),
                      if (kDebugMode)
                        GoRoute(
                          name: AppRoutes.playgroundName,
                          path: AppRoutes.playgroundSegment,
                          builder: (_, _) => const PlaygroundScreen(),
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
            path: AppRoutes.home,
            builder: (_, _) => _ReleaseLanding(config: config),
          ),
        ]),
  ],
);

class _ReleaseLanding extends StatelessWidget {
  const _ReleaseLanding({required this.config});
  final AppConfig config;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) {
      if (state is AuthAuthenticatedState) {
        return Scaffold(body: Center(child: Text(config.brandName)));
      }
      return LoginScreen(config: config);
    },
  );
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
              onPressed: () => context.go(AppRoutes.home),
              child: Text(l10n.backHome),
            ),
          ],
        ),
      ),
    );
  }
}
