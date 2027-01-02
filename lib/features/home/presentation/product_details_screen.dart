import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/app_routes.dart';
import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/components/app_state_view.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../../../shared/design_system/page_content.dart';
import '../../auth/presentation/cubit/auth_cubit.dart';
import '../../auth/presentation/cubit/auth_state.dart';
import '../../catalog/domain/services/default_variant_image_resolver.dart';
import '../../catalog/presentation/cubit/product_details_cubit.dart';
import '../../catalog/presentation/cubit/product_details_state.dart';
import '../../catalog/presentation/errors/catalog_error_mapper.dart';
import 'components/unit_codes_card.dart';

/// Drift-backed product variant details screen (`HOME-01`, `INV-03`).
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.variantId});

  final String variantId;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (!mounted) return;
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticatedState) {
      context.read<ProductDetailsCubit>().load(
            orgId: authState.session.employee.orgId,
            branchId: authState.session.employee.branchId,
            variantId: widget.variantId,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = l10n.localeName == 'ar';
    void back() =>
        context.canPop() ? context.pop() : context.go(AppRoutes.home);

    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) {
        if (state is ProductDetailsLoadingState) {
          return PageContent(
            title: l10n.productDetails,
            loading: true,
            loadingLayout: LoadingLayout.details,
            compactBack: BackButton(onPressed: back),
            children: const [],
          );
        }

        if (state is ProductDetailsErrorState) {
          return PageContent(
            title: l10n.productDetails,
            loadingLayout: LoadingLayout.details,
            compactBack: BackButton(onPressed: back),
            children: [
              AppStateView.error(
                title: state.error.toCatalogMessage(l10n),
                actionLabel: l10n.catalogRetry,
                onAction: _load,
              ),
            ],
          );
        }

        if (state is! ProductDetailsLoadedState) {
          return PageContent(
            title: l10n.productDetails,
            loadingLayout: LoadingLayout.details,
            compactBack: BackButton(onPressed: back),
            children: [
              AppStateView.empty(
                title: l10n.catalogErrorNotFound,
                actionLabel: l10n.backToProducts,
                onAction: back,
              ),
            ],
          );
        }

        final details = state.details;
        final card = details.card;
        final rental = card.product.isRentable ? card.product.rentalPrice : null;
        final fallbackAsset = resolveDefaultVariantImageAsset(
          categoryCodePrefix: card.category.codePrefix,
          color: card.variant.color,
          productName: card.product.name,
        );
        final localPath = card.photoLocalPath;
        final hasFile = localPath != null && File(localPath).existsSync();

        final rows = <String, String>{
          l10n.code: card.displayCode,
          l10n.category: isArabic ? card.category.nameAr : card.category.nameEn,
          l10n.size: card.variant.size,
          l10n.color: card.variant.color,
          l10n.salePrice:
              '${formatEgpFromPiasters(card.product.salePrice)} ${l10n.currency}',
          if (rental != null)
            l10n.rentalPrice:
                '${formatEgpFromPiasters(rental)} ${l10n.currency}',
          l10n.catalogAvailableCount(card.availableCount):
              '${card.availableCount} / ${card.totalUnitCount}',
        };

        final image = ClipRRect(
          borderRadius: panelRadius,
          child: hasFile
              ? Image.file(File(localPath), fit: BoxFit.contain)
              : Image.asset(
                  fallbackAsset,
                  frameBuilder: shimmerFrame,
                  fit: BoxFit.contain,
                  semanticLabel: card.product.name,
                ),
        );

        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.productDetails,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            for (final row in rows.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(child: Text(row.key)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        row.value,
                        textDirection:
                            row.key == l10n.code ? TextDirection.ltr : null,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );

        return PageContent(
          title: card.product.name,
          loadingLayout: LoadingLayout.details,
          compactBack: BackButton(onPressed: back),
          actions: [
            if (MediaQuery.sizeOf(context).width >= compactWidth)
              OutlinedButton(
                onPressed: back,
                child: SelectionContainer.disabled(
                  child: Text(l10n.backToProducts),
                ),
              ),
          ],
          children: [
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: LayoutBuilder(
                  builder: (context, constraints) => constraints.maxWidth < 550
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [image, const SizedBox(height: 14), info],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: image),
                            const SizedBox(width: 20),
                            Expanded(child: info),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            UnitCodesCard(
              units: details.displayableUnits,
              rentedUnitIds: details.rentedUnitIds,
              otherBranchCounts: state.otherBranchCounts,
              isCheckingOtherBranches: state.isCheckingOtherBranches,
              otherBranchesError: state.otherBranchesError,
              onCheckOtherBranches: () =>
                  context.read<ProductDetailsCubit>().checkOtherBranches(),
            ),
          ],
        );
      },
    );
  }
}
