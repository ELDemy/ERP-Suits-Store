import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/params/catalog_params.dart';

class InventoryCategoryDialog extends StatefulWidget {
  const InventoryCategoryDialog({super.key});

  static Future<CreateCategoryParams?> show(BuildContext context) =>
      showDialog<CreateCategoryParams>(
        context: context,
        builder: (_) => const InventoryCategoryDialog(),
      );

  @override
  State<InventoryCategoryDialog> createState() =>
      _InventoryCategoryDialogState();
}

class _InventoryCategoryDialogState extends State<InventoryCategoryDialog> {
  final _nameAr = TextEditingController();
  final _nameEn = TextEditingController();
  final _prefix = TextEditingController();

  @override
  void dispose() {
    _nameAr.dispose();
    _nameEn.dispose();
    _prefix.dispose();
    super.dispose();
  }

  void _submit() {
    final ar = _nameAr.text.trim();
    final en = _nameEn.text.trim();
    final prefix = _prefix.text.trim().toUpperCase();
    if (ar.isEmpty || en.isEmpty || prefix.isEmpty) return;
    Navigator.of(context).pop(
      CreateCategoryParams(nameAr: ar, nameEn: en, codePrefix: prefix),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.invAddCategory),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameAr,
              decoration: InputDecoration(labelText: l10n.invNameAr),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameEn,
              decoration: InputDecoration(labelText: l10n.invNameEn),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _prefix,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: l10n.invCodePrefix),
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

