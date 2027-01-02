import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/domain/arabic_text.dart';
import '../../../core/errors/result.dart';
import '../../../core/storage/media_capture_models.dart';
import '../../../core/storage/media_capture_service.dart';
import '../../../core/storage/storage_constants.dart';
import '../../../core/sync/sync_metadata.dart';
import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/components/app_confirm_dialog.dart';
import '../../../shared/design_system/components/app_state_view.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../../shared/design_system/page_content.dart';
import '../../../shared/media/media_capture_flow.dart';
import '../../auth/domain/entities/auth_entities.dart';
import '../../auth/presentation/cubit/auth_cubit.dart';
import '../../auth/presentation/cubit/auth_state.dart';
import '../domain/entities/catalog_entities.dart';
import '../domain/params/catalog_params.dart';
import '../domain/services/default_variant_image_resolver.dart';
import 'components/inventory_category_dialog.dart';
import 'components/inventory_product_dialog.dart';
import 'components/inventory_units_sheet.dart';
import 'components/inventory_variant_dialog.dart';
import 'cubit/inventory_cubit.dart';
import 'cubit/inventory_state.dart';
import 'errors/catalog_error_mapper.dart';

/// Inventory & catalog management screen (`INV-01`–`INV-03`).
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({
    super.key,
    required this.mediaCaptureService,
  });

  final MediaCaptureService mediaCaptureService;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _search = TextEditingController();
  String? _loadedKey;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadForAuth());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _loadForAuth() {
    if (!mounted) return;
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticatedState) {
      final emp = auth.session.employee;
      final key = '${emp.orgId}:${emp.branchId}';
      if (_loadedKey != key) {
        _loadedKey = key;
        context.read<InventoryCubit>().load(
              orgId: emp.orgId,
              branchId: emp.branchId,
            );
      }
    }
  }

  ActingContext _actor(AuthSessionEntity session) => ActingContext(
        orgId: session.employee.orgId,
        branchId: session.employee.branchId,
        employeeId: session.employee.id,
        deviceId: session.deviceId,
      );

  Future<void> _pickPhoto(
    ActingContext actor,
    CatalogVariantCardEntity card,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await pickCropAndSaveMedia(
      context,
      service: widget.mediaCaptureService,
      preset: MediaPreset.productPhoto,
      actor: actor,
      ownerType: AttachmentOwnerTypes.productVariant,
      ownerId: card.variant.id,
      purpose: AttachmentPurposes.productPhoto,
      branchScoped: false,
    );
    if (!mounted || saved == null) return;
    await context.read<InventoryCubit>().refresh();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.invPhotoSaved)),
    );
  }

  int _categoryRank(String codePrefix) =>
      switch (codePrefix.trim().toUpperCase()) {
        'SUIT' || 'SUT' => 0,
        'SHRT' || 'SHIR' || 'SH' => 1,
        'SHOE' || 'SHO' => 2,
        'ACC' || 'ACCS' || 'BELT' || 'TIE' => 3,
        _ => 99,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<AuthCubit, AuthState>(
      listener: (_, state) {
        if (state is AuthAuthenticatedState) _loadForAuth();
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          if (authState is! AuthAuthenticatedState) {
            return PageContent(
              title: l10n.inventory,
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

          final actor = _actor(authState.session);
          final cubit = context.read<InventoryCubit>();
          return BlocBuilder<InventoryCubit, InventoryState>(
            builder: (context, state) {
              final loaded = state is InventoryLoadedState ? state : null;
              final query = normalizeArabicSearch(_search.text);
              final cards = (loaded?.cards ?? const [])
                  .where((card) {
                    if (query.isEmpty) return true;
                    return normalizeArabicSearch(
                      '${card.product.name} ${card.variant.color} '
                      '${card.variant.size} ${card.displayCode}',
                    ).contains(query);
                  })
                  .toList()
                ..sort((a, b) {
                  final rank = _categoryRank(a.category.codePrefix)
                      .compareTo(_categoryRank(b.category.codePrefix));
                  if (rank != 0) return rank;
                  final nameCmp = a.product.name.compareTo(b.product.name);
                  if (nameCmp != 0) return nameCmp;
                  return a.variant.size.compareTo(b.variant.size);
                });

              return PageContent(
                title: l10n.inventory,
                loading: state is InventoryLoadingState,
                loadingLayout: LoadingLayout.catalog,
                actions: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () async {
                          final params =
                              await InventoryCategoryDialog.show(context);
                          if (!mounted || params == null) return;
                          await cubit.createCategory(actor, params);
                        },
                        icon: const Icon(LucideIcons.folderPlus, size: 16),
                        label: Text(l10n.invAddCategory),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: loaded == null || loaded.categories.isEmpty
                            ? null
                            : () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final result =
                                    await InventoryProductDialog.show(
                                  context,
                                  categories: loaded.categories,
                                  colors: loaded.colors,
                                  onCreateColor: (name, code) =>
                                      cubit.createColor(
                                    actor,
                                    CreateColorParams(name: name, code: code),
                                  ),
                                );
                                if (!mounted || result == null) return;
                                final res = await cubit.createProductWithVariant(
                                  actor: actor,
                                  productParams: CreateProductParams(
                                    categoryId: result.categoryId,
                                    name: result.name,
                                    brand: result.brand,
                                    salePrice: result.salePrice,
                                    purchasePrice: result.purchasePrice,
                                    wholesalePrice: result.wholesalePrice,
                                    isRentable: result.isRentable,
                                    rentalPrice: result.rentalPrice,
                                    defaultDeposit: result.defaultDeposit,
                                  ),
                                  color: result.initialColor!,
                                  size: result.initialSize!,
                                  sku: result.initialSku,
                                  lowStockThreshold: result.lowStockThreshold,
                                );
                                if (res is Failure) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        (res as Failure)
                                            .error
                                            .toCatalogMessage(l10n),
                                      ),
                                    ),
                                  );
                                }
                              },
                        icon: const Icon(LucideIcons.plus, size: 16),
                        label: Text(l10n.invAddProduct),
                      ),
                    ],
                  ),
                ],
                children: [
                  if (state is InventoryErrorState)
                    AppStateView.error(
                      title: state.error.toCatalogMessage(l10n),
                      actionLabel: l10n.catalogRetry,
                      onAction: cubit.refresh,
                    )
                  else if (loaded != null) ...[
                    TextField(
                      controller: _search,
                      decoration: InputDecoration(
                        hintText: l10n.searchProducts,
                        prefixIcon: const Icon(LucideIcons.search, size: 18),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 14),
                    if (cards.isEmpty)
                      AppStateView.empty(title: l10n.catalogEmptyTitle)
                    else
                      Card(
                        elevation: 0,
                        margin: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: panelRadius,
                          side: const BorderSide(color: AppColors.border),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: cards.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, index) {
                            final card = cards[index];
                            final localPath = card.photoLocalPath;
                            final hasFile = localPath != null &&
                                File(localPath).existsSync();
                            final fallback = resolveDefaultVariantImageAsset(
                              categoryCodePrefix: card.category.codePrefix,
                              color: card.variant.color,
                              productName: card.product.name,
                            );

                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: SizedBox.square(
                                  dimension: 48,
                                  child: hasFile
                                      ? Image.file(
                                          File(localPath),
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          fallback,
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              title: Text(
                                '${card.product.name} · ${card.variant.color} · ${card.variant.size}',
                              ),
                              subtitle: Text(
                                '${formatEgpFromPiasters(card.product.salePrice)} ${l10n.currency} · '
                                '${l10n.catalogAvailableCount(card.availableCount)}',
                              ),
                              trailing: Wrap(
                                spacing: 4,
                                children: [
                                  IconButton(
                                    tooltip: l10n.invPhotoButton,
                                    icon: const Icon(LucideIcons.camera, size: 18),
                                    onPressed: () => _pickPhoto(actor, card),
                                  ),
                                  IconButton(
                                    tooltip: l10n.invUnitsButton,
                                    icon: const Icon(LucideIcons.barcode, size: 18),
                                    onPressed: () => InventoryUnitsSheet.show(
                                      context,
                                      cubit: cubit,
                                      actor: actor,
                                      card: card,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l10n.invAddVariant,
                                    icon: const Icon(LucideIcons.copyPlus, size: 18),
                                    onPressed: () async {
                                      final res =
                                          await InventoryVariantDialog.show(
                                        context,
                                        colors: loaded.colors,
                                        onCreateColor: (name, code) =>
                                            cubit.createColor(
                                          actor,
                                          CreateColorParams(
                                            name: name,
                                            code: code,
                                          ),
                                        ),
                                      );
                                      if (!mounted || res == null) return;
                                      await cubit.createVariant(
                                        actor,
                                        CreateVariantParams(
                                          productId: card.product.id,
                                          color: res.color,
                                          size: res.size,
                                          sku: res.sku,
                                          lowStockThreshold:
                                              res.lowStockThreshold,
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    tooltip: l10n.invEdit,
                                    icon: const Icon(LucideIcons.pencil, size: 18),
                                    onPressed: () async {
                                      final res =
                                          await InventoryProductDialog.show(
                                        context,
                                        categories: loaded.categories,
                                        colors: loaded.colors,
                                        editing: card.product,
                                        onCreateColor: (name, code) =>
                                            cubit.createColor(
                                          actor,
                                          CreateColorParams(
                                            name: name,
                                            code: code,
                                          ),
                                        ),
                                      );
                                      if (!mounted || res == null) return;
                                      await cubit.updateProduct(
                                        actor,
                                        UpdateProductParams(
                                          id: card.product.id,
                                          categoryId: res.categoryId,
                                          name: res.name,
                                          brand: res.brand,
                                          salePrice: res.salePrice,
                                          purchasePrice: res.purchasePrice,
                                          wholesalePrice: res.wholesalePrice,
                                          isRentable: res.isRentable,
                                          rentalPrice: res.rentalPrice,
                                          defaultDeposit: res.defaultDeposit,
                                        ),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    tooltip: l10n.invArchive,
                                    icon: const Icon(LucideIcons.archive, size: 18),
                                    onPressed: () async {
                                      final ok = await showAppConfirmDialog(
                                        context: context,
                                        title: l10n.invArchiveConfirmTitle,
                                        message: l10n.invArchiveConfirmMessage,
                                        confirmLabel: l10n.invArchive,
                                        cancelLabel: l10n.cancel,
                                        isDestructive: true,
                                      );
                                      if (!mounted || !ok) return;
                                      await cubit.archiveVariant(
                                        actor,
                                        card.variant.id,
                                      );
                                    },
                                  ),
                                ],
                              ),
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
