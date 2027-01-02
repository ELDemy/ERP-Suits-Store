import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/erp_enums.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/sync/sync_metadata.dart';
import '../../../../l10n/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/catalog_entities.dart';
import '../cubit/inventory_cubit.dart';
import '../errors/catalog_error_mapper.dart';

/// Sheet for managing physical barcoded units of one variant in the active branch.
class InventoryUnitsSheet extends StatefulWidget {
  const InventoryUnitsSheet({
    super.key,
    required this.cubit,
    required this.actor,
    required this.card,
  });

  final InventoryCubit cubit;
  final ActingContext actor;
  final CatalogVariantCardEntity card;

  static Future<void> show(
    BuildContext context, {
    required InventoryCubit cubit,
    required ActingContext actor,
    required CatalogVariantCardEntity card,
  }) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => FractionallySizedBox(
          heightFactor: 0.85,
          child: InventoryUnitsSheet(
            cubit: cubit,
            actor: actor,
            card: card,
          ),
        ),
      );

  @override
  State<InventoryUnitsSheet> createState() => _InventoryUnitsSheetState();
}

class _InventoryUnitsSheetState extends State<InventoryUnitsSheet> {
  final _autoCount = TextEditingController(text: '1');
  final _manualBarcode = TextEditingController();
  List<PhysicalUnitEntity> _units = const [];
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  @override
  void dispose() {
    _autoCount.dispose();
    _manualBarcode.dispose();
    super.dispose();
  }

  Future<void> _loadUnits() async {
    setState(() => _loading = true);
    final res = await widget.cubit.loadVariantDetails(
      orgId: widget.actor.orgId,
      branchId: widget.actor.branchId,
      variantId: widget.card.variant.id,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res is Success<CatalogVariantDetailsEntity?> && res.data != null) {
        _units = res.data!.units;
      }
    });
  }

  Future<void> _addUnits() async {
    final l10n = AppLocalizations.of(context)!;
    final manual = _manualBarcode.text.trim();
    final count = manual.isNotEmpty
        ? 0
        : (int.tryParse(westernDigits(_autoCount.text.trim())) ?? 0);
    if (manual.isEmpty && count <= 0) return;

    setState(() => _saving = true);
    final variantCode =
        '${widget.card.variant.size.replaceAll(RegExp(r'[^A-Za-z0-9]'), '')}'
        '${widget.card.variant.id.substring(0, 2).toUpperCase()}';
    final res = await widget.cubit.addUnitsBatch(
      actor: widget.actor,
      variantId: widget.card.variant.id,
      categoryPrefix: widget.card.category.codePrefix,
      variantCode: variantCode,
      autoCount: count,
      manualBarcodes: manual.isNotEmpty ? [manual] : const [],
    );
    if (!mounted) return;
    setState(() => _saving = false);

    switch (res) {
      case Success(:final data):
        _manualBarcode.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.invUnitsAddedMessage(data))),
        );
        await _loadUnits();
      case Failure(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toCatalogMessage(l10n))),
        );
    }
  }

  Future<void> _changeStatus(
    PhysicalUnitEntity unit,
    PhysicalUnitStatus newStatus,
  ) async {
    final reason = switch (newStatus) {
      PhysicalUnitStatus.retired => StockMovementReason.retired,
      PhysicalUnitStatus.lost => StockMovementReason.lost,
      PhysicalUnitStatus.damagedOutOfService =>
        StockMovementReason.damageWriteoff,
      _ => StockMovementReason.adjustment,
    };
    final res = await widget.cubit.changeUnitStatus(
      widget.actor,
      physicalUnitId: unit.id,
      newStatus: newStatus,
      reason: reason,
    );
    if (!mounted) return;
    if (res is Failure) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res.error.toCatalogMessage(AppLocalizations.of(context)!),
          ),
        ),
      );
      return;
    }
    await _loadUnits();
  }

  Future<void> _showHistory(PhysicalUnitEntity unit) async {
    final l10n = AppLocalizations.of(context)!;
    final res = await widget.cubit.getUnitMovements(
      orgId: widget.actor.orgId,
      unitId: unit.id,
    );
    if (!mounted) return;
    final movements =
        res is Success<List<StockMovementEntity>> ? res.data : const [];
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('${l10n.invHistoryTitle} · ${unit.barcode}'),
        content: SizedBox(
          width: 380,
          child: movements.isEmpty
              ? Text(l10n.invNoMovements)
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: movements.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final m = movements[i];
                    return ListTile(
                      dense: true,
                      title: Text(m.reason.dbValue),
                      subtitle: Text(
                        formatIsoDateTime(m.createdAt, l10n.localeName),
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, PhysicalUnitStatus status) =>
      switch (status) {
        PhysicalUnitStatus.available => l10n.catalogUnitAvailable,
        PhysicalUnitStatus.sold => l10n.catalogUnitSold,
        PhysicalUnitStatus.retired => l10n.catalogUnitRetired,
        PhysicalUnitStatus.lost => l10n.catalogUnitLost,
        PhysicalUnitStatus.damagedOutOfService => l10n.catalogUnitDamaged,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${widget.card.product.name} · ${widget.card.variant.color} · ${widget.card.variant.size}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 110,
                child: TextField(
                  controller: _autoCount,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.invAutoCountLabel,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _manualBarcode,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l10n.invManualBarcodeLabel,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              FilledButton.icon(
                onPressed: _saving ? null : _addUnits,
                icon: const Icon(LucideIcons.plus, size: 16),
                label: Text(l10n.invAddUnitsAction),
              ),
            ],
          ),
          const Divider(height: 24),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _units.isEmpty
                    ? Center(child: Text(l10n.catalogNoUnits))
                    : ListView.separated(
                        itemCount: _units.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final unit = _units[i];
                          return ListTile(
                            title: Text(
                              unit.barcode,
                              textDirection: TextDirection.ltr,
                            ),
                            subtitle: Text(_statusLabel(l10n, unit.status)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: l10n.invHistoryTitle,
                                  icon: const Icon(LucideIcons.history, size: 18),
                                  onPressed: () => _showHistory(unit),
                                ),
                                PopupMenuButton<PhysicalUnitStatus>(
                                  tooltip: l10n.invChangeStatus,
                                  onSelected: (s) => _changeStatus(unit, s),
                                  itemBuilder: (_) => [
                                    for (final s in [
                                      PhysicalUnitStatus.available,
                                      PhysicalUnitStatus.retired,
                                      PhysicalUnitStatus.lost,
                                      PhysicalUnitStatus.damagedOutOfService,
                                    ])
                                      PopupMenuItem(
                                        value: s,
                                        child: Text(_statusLabel(l10n, s)),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
