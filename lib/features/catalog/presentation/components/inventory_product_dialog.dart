import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/result.dart';
import '../../../../l10n/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/catalog_entities.dart';
import 'searchable_color_field.dart';

final class InventoryProductFormResult {
  const InventoryProductFormResult({
    required this.categoryId,
    required this.name,
    required this.salePrice,
    required this.purchasePrice,
    this.wholesalePrice,
    required this.isRentable,
    this.rentalPrice,
    this.defaultDeposit,
    this.brand,
    this.initialColor,
    this.initialSize,
    this.initialSku,
    this.lowStockThreshold,
  });

  final String categoryId;
  final String name;
  final int salePrice;
  final int purchasePrice;
  final int? wholesalePrice;
  final bool isRentable;
  final int? rentalPrice;
  final int? defaultDeposit;
  final String? brand;
  final String? initialColor;
  final String? initialSize;
  final String? initialSku;
  final int? lowStockThreshold;
}

class InventoryProductDialog extends StatefulWidget {
  const InventoryProductDialog({
    super.key,
    required this.categories,
    required this.colors,
    required this.onCreateColor,
    this.editing,
  });

  final List<ProductCategoryEntity> categories;
  final List<ProductColorEntity> colors;
  final Future<Result<ProductColorEntity>> Function(String name, String? code)
      onCreateColor;
  final ProductEntity? editing;

  static Future<InventoryProductFormResult?> show(
    BuildContext context, {
    required List<ProductCategoryEntity> categories,
    required List<ProductColorEntity> colors,
    required Future<Result<ProductColorEntity>> Function(
      String name,
      String? code,
    ) onCreateColor,
    ProductEntity? editing,
  }) =>
      showDialog<InventoryProductFormResult>(
        context: context,
        builder: (_) => InventoryProductDialog(
          categories: categories,
          colors: colors,
          onCreateColor: onCreateColor,
          editing: editing,
        ),
      );

  @override
  State<InventoryProductDialog> createState() => _InventoryProductDialogState();
}

class _InventoryProductDialogState extends State<InventoryProductDialog> {
  late String _categoryId =
      widget.editing?.categoryId ?? widget.categories.first.id;
  late final _name = TextEditingController(text: widget.editing?.name ?? '');
  late final _brand = TextEditingController(text: widget.editing?.brand ?? '');
  late final _sale = TextEditingController(
    text: widget.editing == null
        ? ''
        : (widget.editing!.salePrice ~/ 100).toString(),
  );
  late final _purchase = TextEditingController(
    text: widget.editing == null
        ? ''
        : (widget.editing!.purchasePrice ~/ 100).toString(),
  );
  late final _wholesale = TextEditingController(
    text: widget.editing?.wholesalePrice == null
        ? ''
        : (widget.editing!.wholesalePrice! ~/ 100).toString(),
  );
  late final _rental = TextEditingController(
    text: widget.editing?.rentalPrice == null
        ? ''
        : (widget.editing!.rentalPrice! ~/ 100).toString(),
  );
  late final _deposit = TextEditingController(
    text: widget.editing?.defaultDeposit == null
        ? ''
        : (widget.editing!.defaultDeposit! ~/ 100).toString(),
  );
  late bool _isRentable = widget.editing?.isRentable ?? false;

  String _color = '';
  final _size = TextEditingController();
  final _sku = TextEditingController();
  final _threshold = TextEditingController(text: '1');

  int? _parsePiasters(String raw) {
    final normalized = westernDigits(raw.trim()).replaceAll(',', '');
    if (normalized.isEmpty) return null;
    final val = double.tryParse(normalized);
    if (val == null || val < 0) return null;
    return (val * 100).round();
  }

  @override
  void dispose() {
    _name.dispose();
    _brand.dispose();
    _sale.dispose();
    _purchase.dispose();
    _wholesale.dispose();
    _rental.dispose();
    _deposit.dispose();
    _size.dispose();
    _sku.dispose();
    _threshold.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final salePrice = _parsePiasters(_sale.text);
    final isCreate = widget.editing == null;
    if (name.isEmpty || salePrice == null) return;
    if (isCreate && (_color.trim().isEmpty || _size.text.trim().isEmpty)) {
      return;
    }

    Navigator.of(context).pop(
      InventoryProductFormResult(
        categoryId: _categoryId,
        name: name,
        brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(),
        salePrice: salePrice,
        purchasePrice: _parsePiasters(_purchase.text) ?? 0,
        wholesalePrice: _parsePiasters(_wholesale.text),
        isRentable: _isRentable,
        rentalPrice: _isRentable ? _parsePiasters(_rental.text) : null,
        defaultDeposit: _isRentable ? _parsePiasters(_deposit.text) : null,
        initialColor: isCreate ? _color.trim() : null,
        initialSize: isCreate ? _size.text.trim() : null,
        initialSku:
            isCreate && _sku.text.trim().isNotEmpty ? _sku.text.trim() : null,
        lowStockThreshold: int.tryParse(westernDigits(_threshold.text.trim())),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = l10n.localeName == 'ar';
    final isCreate = widget.editing == null;

    return AlertDialog(
      scrollable: true,
      title: Text(isCreate ? l10n.invAddProduct : l10n.invEditProduct),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: InputDecoration(labelText: l10n.category),
              items: [
                for (final c in widget.categories)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(isArabic ? c.nameAr : c.nameEn),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _categoryId = v);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _name,
              decoration: InputDecoration(labelText: l10n.invProductName),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _brand,
              decoration: InputDecoration(labelText: l10n.invBrand),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _sale,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: l10n.invSalePrice),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _purchase,
                    keyboardType: TextInputType.number,
                    decoration:
                        InputDecoration(labelText: l10n.invPurchasePrice),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _wholesale,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.invWholesalePrice),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.invIsRentable),
              value: _isRentable,
              onChanged: (v) => setState(() => _isRentable = v),
            ),
            if (_isRentable)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _rental,
                      keyboardType: TextInputType.number,
                      decoration:
                          InputDecoration(labelText: l10n.invRentalPrice),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _deposit,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: l10n.invDeposit),
                    ),
                  ),
                ],
              ),
            if (isCreate) ...[
              const Divider(height: 24),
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

