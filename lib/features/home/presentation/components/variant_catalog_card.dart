import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/app_theme.dart';
import '../../../../shared/design_system/loading_skeleton.dart';
import '../../../catalog/domain/entities/catalog_entities.dart';
import '../../../catalog/domain/services/default_variant_image_resolver.dart';

/// Compact variant card backed by Drift catalog data (`HOME-01`, `INV-01`).
///
/// Uses intrinsic content height inside a `Wrap` grid so cards stay tight
/// with no extra blank space beneath the price lines.
class VariantCatalogCard extends StatelessWidget {
  const VariantCatalogCard({
    super.key,
    required this.card,
    required this.onPressed,
  });

  final CatalogVariantCardEntity card;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final gold = theme.colorScheme.secondary;
    final rental = card.product.isRentable ? card.product.rentalPrice : null;
    final fallbackAsset = resolveDefaultVariantImageAsset(
      categoryCodePrefix: card.category.codePrefix,
      color: card.variant.color,
      productName: card.product.name,
    );
    final localPath = card.photoLocalPath;
    final hasFile = localPath != null && File(localPath).existsSync();

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: panelRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onPressed,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: ColoredBox(
                  color: AppColors.photoBackdrop,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (hasFile)
                        Image.file(File(localPath), fit: BoxFit.cover)
                      else
                        Image.asset(
                          fallbackAsset,
                          frameBuilder: shimmerFrame,
                          fit: BoxFit.cover,
                        ),
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            card.displayCode,
                            textDirection: TextDirection.ltr,
                            style: theme.textTheme.labelSmall,
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        bottom: 8,
                        end: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: card.isLowStock
                                ? theme.colorScheme.errorContainer
                                : Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n.catalogAvailableCount(card.availableCount),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: card.isLowStock
                                  ? theme.colorScheme.onErrorContainer
                                  : theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${card.variant.color} · ${card.variant.size}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.subdued,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${formatEgpFromPiasters(card.product.salePrice)} ${l10n.currency}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: gold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Visibility(
                      visible: rental != null,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: Text(
                        rental == null
                            ? ''
                            : '${l10n.rent}: ${formatEgpFromPiasters(rental)} ${l10n.currency}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.subdued,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
