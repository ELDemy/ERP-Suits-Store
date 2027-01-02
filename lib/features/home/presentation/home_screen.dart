import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/domain/arabic_text.dart';
import '../../../core/sync/sync_metadata.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/components/app_state_view.dart';
import '../../../shared/design_system/content_motion.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../../shared/design_system/page_content.dart';
import '../../auth/domain/entities/auth_entities.dart';
import '../../auth/presentation/cubit/auth_cubit.dart';
import '../../auth/presentation/cubit/auth_state.dart';
import '../../catalog/domain/entities/catalog_entities.dart';
import '../../catalog/presentation/cubit/catalog_browser_cubit.dart';
import '../../catalog/presentation/cubit/catalog_browser_state.dart';
import '../../catalog/presentation/errors/catalog_error_mapper.dart';
import 'components/live_catalog_filter_bar.dart';
import 'components/live_catalog_filter_dialog.dart';
import 'components/variant_catalog_card.dart';

/// Drift-backed Home product grid (`HOME-01`).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  LiveCatalogFilters _filters = const LiveCatalogFilters();
  String? _loadedKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadForCurrentAuth());
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _loadForCurrentAuth() {
    if (!mounted) return;
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticatedState) {
      final emp = authState.session.employee;
      final key = '${emp.orgId}:${emp.branchId}';
      if (_loadedKey != key) {
        _loadedKey = key;
        context.read<CatalogBrowserCubit>().load(
              orgId: emp.orgId,
              branchId: emp.branchId,
            );
      }
    }
  }

  ActingContext _actorFrom(AuthSessionEntity session) => ActingContext(
        orgId: session.employee.orgId,
        branchId: session.employee.branchId,
        employeeId: session.employee.id,
        deviceId: session.deviceId,
      );

  int _categoryRank(String codePrefix) =>
      switch (codePrefix.trim().toUpperCase()) {
        'SUIT' || 'SUT' => 0,
        'SHRT' || 'SHIR' || 'SH' => 1,
        'SHOE' || 'SHO' => 2,
        'ACC' || 'ACCS' || 'BELT' || 'TIE' => 3,
        _ => 99,
      };

  List<ProductCategoryEntity> _sortCategories(
    List<ProductCategoryEntity> categories,
  ) =>
      [...categories]..sort((a, b) {
          final rank = _categoryRank(a.codePrefix)
              .compareTo(_categoryRank(b.codePrefix));
          if (rank != 0) return rank;
          return a.nameAr.compareTo(b.nameAr);
        });

  List<CatalogVariantCardEntity> _filter(List<CatalogVariantCardEntity> cards) {
    final query = normalizeArabicSearch(_search.text);
    final filtered = cards.where((card) {
      if (!_filters.matches(card)) return false;
      if (query.isEmpty) return true;
      final haystack = normalizeArabicSearch(
        '${card.product.name} ${card.variant.color} ${card.variant.size} '
        '${card.displayCode} ${card.category.nameAr} ${card.category.nameEn}',
      );
      return haystack.contains(query);
    }).toList();
    filtered.sort((a, b) {
      final rank = _categoryRank(a.category.codePrefix)
          .compareTo(_categoryRank(b.category.codePrefix));
      if (rank != 0) return rank;
      final nameCmp = a.product.name.compareTo(b.product.name);
      if (nameCmp != 0) return nameCmp;
      return a.variant.size.compareTo(b.variant.size);
    });
    return filtered;
  }

  Future<void> _editFilters(
    CatalogBrowserLoadedState loaded,
    List<ProductCategoryEntity> sortedCategories,
  ) async {
    final sizes = loaded.cards.map((c) => c.variant.size).toSet().toList()
      ..sort();
    final colors = loaded.cards.map((c) => c.variant.color).toSet().toList()
      ..sort();
    final updated = await showDialog<LiveCatalogFilters>(
      context: context,
      builder: (_) => LiveCatalogFilterDialog(
        applied: _filters,
        categories: sortedCategories,
        sizes: sizes,
        colors: colors,
      ),
    );
    if (mounted && updated != null) {
      setState(() => _filters = updated);
    }
  }

  void _reset() => setState(() {
        _search.clear();
        _filters = const LiveCatalogFilters();
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact = MediaQuery.sizeOf(context).width < compactWidth;

    return MultiBlocListener(
      listeners: [
        BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is AuthAuthenticatedState) {
              _loadForCurrentAuth();
            } else if (state is AuthUnauthenticatedState) {
              _loadedKey = null;
            }
          },
        ),
        BlocListener<CatalogBrowserCubit, CatalogBrowserState>(
          listener: (context, state) {
            if (state is CatalogBrowserLoadedState) {
              final seeded = state.seededUnitsCount;
              if (seeded != null && seeded > 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.catalogSeededMessage(seeded))),
                );
              } else if (state.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.error!.toCatalogMessage(l10n))),
                );
              }
            }
          },
        ),
      ],
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          if (authState is! AuthAuthenticatedState) {
            return PageContent(
              title: compact ? l10n.branch : l10n.products,
              loadingLayout: LoadingLayout.catalog,
              children: [
                AppStateView.empty(
                  title: l10n.catalogSignInTitle,
                  message: l10n.catalogSignInMessage,
                  actionLabel: l10n.signIn,
                  onAction: () => context.pushNamed(AppRoutes.loginName),
                ),
              ],
            );
          }

          final session = authState.session;
          return BlocBuilder<CatalogBrowserCubit, CatalogBrowserState>(
            builder: (context, state) {
              final isLoading = state is CatalogBrowserLoadingState;
              final errorState =
                  state is CatalogBrowserErrorState ? state : null;
              final loaded =
                  state is CatalogBrowserLoadedState ? state : null;
              final sortedCategories = loaded == null
                  ? const <ProductCategoryEntity>[]
                  : _sortCategories(loaded.categories);
              final allCards = loaded?.cards ?? const [];
              final matches = _filter(allCards);
              final isFiltered = _search.text.isNotEmpty || _filters.count > 0;

              return PageContent(
                title: compact ? l10n.branch : l10n.products,
                loading: isLoading,
                loadingLayout: LoadingLayout.catalog,
                actions: [
                  if (loaded != null) ...[
                    Text(
                      l10n.productCount(matches.length.toString()),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    IconButton(
                      tooltip: l10n.catalogRetry,
                      icon: const Icon(LucideIcons.rotateCw, size: 18),
                      onPressed: () =>
                          context.read<CatalogBrowserCubit>().refresh(),
                    ),
                  ],
                ],
                children: [
                  if (errorState != null)
                    AppStateView.error(
                      title: errorState.error.toCatalogMessage(l10n),
                      actionLabel: l10n.catalogRetry,
                      onAction: () => context.read<CatalogBrowserCubit>().load(
                            orgId: session.employee.orgId,
                            branchId: session.employee.branchId,
                          ),
                    )
                  else if (loaded != null && loaded.cards.isEmpty)
                    AppStateView.empty(
                      title: l10n.catalogEmptyTitle,
                      message: l10n.catalogEmptyMessage,
                      actionLabel: loaded.isSeeding
                          ? null
                          : l10n.catalogSeedStarterAction,
                      onAction: loaded.isSeeding
                          ? null
                          : () => context
                              .read<CatalogBrowserCubit>()
                              .seedStarterCatalog(_actorFrom(session)),
                    )
                  else if (loaded != null) ...[
                    LiveCatalogFilterBar(
                      searchController: _search,
                      searchFocus: _searchFocus,
                      categories: sortedCategories,
                      filterCount: _filters.count,
                      rentOnly: _filters.rentOnly,
                      selectedCategoryIds: _filters.categoryIds,
                      showClear: isFiltered,
                      onSearchChanged: (_) => setState(() {}),
                      onClearSearch: () => setState(_search.clear),
                      onEditFilters: () =>
                          _editFilters(loaded, sortedCategories),
                      onRentToggled: (v) => setState(
                        () => _filters = _filters.copyWith(rentOnly: v),
                      ),
                      onCategoryToggled: (id, selected) => setState(
                        () => _filters = _filters.withCategory(id, selected),
                      ),
                      onReset: _reset,
                    ),
                    const SizedBox(height: 16),
                    ContentFade(
                      revision: Object.hashAll(
                        matches.map((card) => card.variant.id),
                      ),
                      child: matches.isEmpty
                          ? AppStateView.empty(
                              title: l10n.noProducts,
                              actionLabel:
                                  isFiltered ? l10n.clearFilters : null,
                              onAction: isFiltered ? _reset : null,
                            )
                          : LayoutBuilder(
                              builder: (context, constraints) {
                                const gap = 14.0;
                                final maxWidth = constraints.maxWidth;
                                final textScale =
                                    MediaQuery.textScalerOf(context).scale(16) /
                                        16;
                                final effective =
                                    maxWidth / textScale.clamp(1.0, 2.0);
                                final columns = switch (effective) {
                                  < 285 => 1,
                                  < 560 => 2,
                                  < 780 => 3,
                                  < 980 => 4,
                                  _ => 5,
                                };
                                final cardWidth =
                                    (maxWidth - (columns - 1) * gap) / columns;

                                return Wrap(
                                  spacing: gap,
                                  runSpacing: gap,
                                  children: [
                                    for (final card in matches)
                                      SizedBox(
                                        width: cardWidth,
                                        child: VariantCatalogCard(
                                          key: ValueKey(card.variant.id),
                                          card: card,
                                          onPressed: () => context.pushNamed(
                                            AppRoutes.productName,
                                            pathParameters: {
                                              AppRoutes.productCodeParam:
                                                  card.variant.id,
                                            },
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
