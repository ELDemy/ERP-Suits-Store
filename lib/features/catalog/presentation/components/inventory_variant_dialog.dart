import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/result.dart';
import '../../../../l10n/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/catalog_entities.dart';
import 'searchable_color_field.dart';

final class InventoryVariantFormResult {
  const InventoryVariantFormResult({
    required this.color,
    required this.size,
    this.sku,
    this.lowStockThreshold,
  });

  final String color;
  final String size;
  final String? sku;
  final int? lowStockThreshold;
}

class InventoryVariantDialog extends StatefulWidget {
  const InventoryVariantDialog({
    super.key,
    required this.colors,
    required this.onCreateColor,
    this.editing,
  });

  final List<ProductColorEntity> colors;
  final Future<Result<ProductColorEntity>> Function(String name, String? code)
      onCreateColor;
  final ProductVariantEntity? editing;

  static Future<InventoryVariantFormResult?> show(
    BuildContext context, {
    required List<ProductColorEntity> colors,
    required Future<Result<ProductColorEntity>> Function(
      String name,
      String? code,
    ) onCreateColor,
    ProductVariantEntity? editing,
  }) =>
      showDialog<InventoryVariantFormResult>(
        context: context,
        builder: (_) => InventoryVariantDialog(
          colors: colors,
          onCreateColor: onCreateColor,
          editing: editing,
        ),
      );

  @override
  State<InventoryVariantDialog> createState() => _InventoryVariantDialogState();
}

class _InventoryVariantDialogState extends State<InventoryVariantDialog> {
  late String _color = widget.editing?.color ?? '';
  late final _size = TextEditingController(text: widget.editing?.size ?? '');
  late final _sku = TextEditingController(text: widget.editing?.sku ?? '');
  late final _threshold = TextEditingController(
    text: (widget.editing?.lowStockThreshold ?? 1).toString(),
  );

  @override
  void dispose() {
    _size.dispose();
    _sku.dispose();
    _threshold.dispose();
    super.dispose();
  }

  void _submit() {
    if (_color.trim().isEmpty || _size.text.trim().isEmpty) return;
    Navigator.of(context).pop(
      InventoryVariantFormResult(
        color: _color.trim(),
        size: _size.text.trim(),
        sku: _sku.text.trim().isEmpty ? null : _sku.text.trim(),
        lowStockThreshold: int.tryParse(westernDigits(_threshold.text.trim())),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      title: Text(widget.editing == null ? l10n.invAddVariant : l10n.invEdit),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchableColorField(
              colors: widget.colors,
              initialColor: _color,
              onChanged: (v) => _color = v,
              onCreateColor: widget.onCreateColor,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _size,
                    decoration: InputDecoration(labelText: l10n.size),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _sku,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(labelText: l10n.invSku),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _threshold,
              keyboardType: TextInputType.number,
              decoration:
                  InputDecoration(labelText: l10n.invLowStockThreshold),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.invSave)),
      ],
    );
  }
}

