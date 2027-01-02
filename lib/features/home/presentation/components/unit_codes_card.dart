import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_error.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/app_theme.dart';
import '../../../catalog/domain/entities/catalog_entities.dart';
import '../../../catalog/presentation/errors/catalog_error_mapper.dart';

/// Displays only available physical units for the active branch (flagging
/// currently rented pieces separately) plus a button to check available counts
/// across other branches (`HOME-01`, `INV-03`).
class UnitCodesCard extends StatelessWidget {
  const UnitCodesCard({
    super.key,
    required this.units,
    required this.rentedUnitIds,
    required this.onCheckOtherBranches,
    this.otherBranchCounts,
    this.isCheckingOtherBranches = false,
    this.otherBranchesError,
  });

  final List<PhysicalUnitEntity> units;
  final Set<String> rentedUnitIds;
  final VoidCallback onCheckOtherBranches;
  final List<BranchUnitCountEntity>? otherBranchCounts;
  final bool isCheckingOtherBranches;
  final AppError? otherBranchesError;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final counts = otherBranchCounts;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: panelRadius,
        side: const BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.catalogUnitCodesTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                OutlinedButton.icon(
                  onPressed:
                      isCheckingOtherBranches ? null : onCheckOtherBranches,
                  icon: isCheckingOtherBranches
                      ? const SizedBox.square(
                          dimension: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(LucideIcons.store, size: 16),
                  label: Text(
                    isCheckingOtherBranches
                        ? l10n.catalogCheckingOtherBranches
                        : l10n.catalogCheckOtherBranches,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (units.isEmpty)
              Text(l10n.catalogNoUnits, style: theme.textTheme.bodyMedium)
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final unit in units)
                    _UnitBarcodeChip(
                      unit: unit,
                      isRented: rentedUnitIds.contains(unit.id),
                      l10n: l10n,
                    ),
                ],
              ),
            if (otherBranchesError != null) ...[
              const SizedBox(height: 12),
              Text(
                otherBranchesError!.toCatalogMessage(l10n),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ] else if (counts != null) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              if (counts.isEmpty)
                Text(
                  l10n.catalogNoOtherBranches,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.subdued,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final branch in counts)
                      Chip(
                        avatar: const Icon(LucideIcons.mapPin, size: 14),
                        label: Text(
                          '${branch.branchName}: ${branch.availableCount}',
                        ),
                      ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UnitBarcodeChip extends StatelessWidget {
  const _UnitBarcodeChip({
    required this.unit,
    required this.isRented,
    required this.l10n,
  });

  final PhysicalUnitEntity unit;
  final bool isRented;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isRented
            ? theme.colorScheme.surfaceContainerHighest
            : theme.colorScheme.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isRented ? theme.colorScheme.secondary : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            unit.barcode,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            isRented ? l10n.catalogUnitRented : l10n.catalogUnitAvailable,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: isRented ? FontWeight.w700 : null,
            ),
          ),
        ],
      ),
    );
  }
}
