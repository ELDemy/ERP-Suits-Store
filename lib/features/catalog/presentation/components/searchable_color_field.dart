import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/arabic_text.dart';
import '../../../../core/errors/result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/catalog_entities.dart';
import '../errors/catalog_error_mapper.dart';

/// Searchable color catalog selector with inline "Add new color" support.
class SearchableColorField extends StatefulWidget {
  const SearchableColorField({
    super.key,
    required this.colors,
    required this.initialColor,
    required this.onChanged,
    required this.onCreateColor,
  });

  final List<ProductColorEntity> colors;
  final String initialColor;
  final ValueChanged<String> onChanged;
  final Future<Result<ProductColorEntity>> Function(String name, String? code)
      onCreateColor;

  @override
  State<SearchableColorField> createState() => _SearchableColorFieldState();
}

class _SearchableColorFieldState extends State<SearchableColorField> {
  late final _controller = TextEditingController(text: widget.initialColor);
  final _codeController = TextEditingController();
  late List<ProductColorEntity> _colors = [...widget.colors];
  bool _adding = false;

  @override
  void dispose() {
    _controller.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _addColor(String name) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _adding = true);
    final res = await widget.onCreateColor(
      name.trim(),
      _codeController.text.trim().isEmpty ? null : _codeController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _adding = false);

    switch (res) {
      case Success(:final data):
        setState(() {
          _colors = [..._colors, data];
          _controller.text = data.name;
          _codeController.clear();
        });
        widget.onChanged(data.name);
      case Failure(:final error):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toCatalogMessage(l10n))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = normalizeArabicSearch(_controller.text);
    final matches = query.isEmpty
        ? _colors
        : _colors.where((c) => c.nameSearch.contains(query)).toList();
    final exactMatch = _colors.any((c) => c.nameSearch == query);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            labelText: l10n.color,
            hintText: l10n.invSearchOrAddColor,
            prefixIcon: const Icon(LucideIcons.palette, size: 18),
          ),
          onChanged: (value) {
            setState(() {});
            widget.onChanged(value.trim());
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final color in matches)
              ChoiceChip(
                label: Text(
                  color.code == null
                      ? color.name
                      : '${color.name} (${color.code})',
                ),
                selected: normalizeArabicSearch(_controller.text) ==
                    color.nameSearch,
                onSelected: (_) {
                  setState(() => _controller.text = color.name);
                  widget.onChanged(color.name);
                },
              ),
          ],
        ),
        if (query.isNotEmpty && !exactMatch) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _codeController,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(
                    labelText: l10n.invColorCodeOptional,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: _adding ? null : () => _addColor(_controller.text),
                icon: const Icon(LucideIcons.plus, size: 16),
                label: Text(l10n.invAddNewColor(_controller.text.trim())),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

