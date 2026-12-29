import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/arabic_text.dart';
import 'app_text_field.dart';

/// Parses Arabic or Western decimal money text into exact integer piasters.
/// Returns `null` when empty, negative, malformed, or >2 decimal places.
int? parseMoneyToPiasters(String raw) {
  final normalized = normalizeToWesternDigits(raw)
      .replaceAll(',', '')
      .replaceAll(' ', '')
      .trim();
  if (normalized.isEmpty || normalized.startsWith('-')) return null;
  if (!RegExp(r'^\d+(\.\d{0,2})?$').hasMatch(normalized)) return null;
  final parts = normalized.split('.');
  final pounds = int.tryParse(parts[0]);
  if (pounds == null) return null;
  final fractionText = parts.length == 2 ? parts[1].padRight(2, '0') : '00';
  final piasters = int.tryParse(fractionText);
  if (piasters == null) return null;
  return pounds * 100 + piasters;
}

/// Formats integer piasters as an editable Western decimal string.
String formatPiastersInput(int piasters) {
  final negative = piasters < 0;
  final abs = piasters.abs();
  final pounds = abs ~/ 100;
  final cents = abs % 100;
  final prefix = negative ? '-' : '';
  if (cents == 0) return '$prefix$pounds';
  return '$prefix$pounds.${cents.toString().padLeft(2, '0')}';
}

class _MoneyInputFormatter extends TextInputFormatter {
  static final _allowed = RegExp(r'^\d*(\.\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = normalizeToWesternDigits(newValue.text)
        .replaceAll(',', '')
        .replaceAll(' ', '');
    if (!_allowed.hasMatch(normalized)) return oldValue;
    return TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }
}

/// Money field that accepts Arabic or Western digits and emits integer piasters.
class AppMoneyField extends StatefulWidget {
  const AppMoneyField({
    super.key,
    required this.label,
    required this.currencyLabel,
    this.initialPiasters,
    this.controller,
    this.focusNode,
    this.hint,
    this.errorText,
    this.required = false,
    this.readOnly = false,
    this.enabled = true,
    this.textInputAction,
    this.onChangedPiasters,
    this.onFieldSubmitted,
  });

  final String label;
  final String currencyLabel;
  final int? initialPiasters;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? errorText;
  final bool required;
  final bool readOnly;
  final bool enabled;
  final TextInputAction? textInputAction;
  final ValueChanged<int?>? onChangedPiasters;
  final ValueChanged<int?>? onFieldSubmitted;

  @override
  State<AppMoneyField> createState() => _AppMoneyFieldState();
}

class _AppMoneyFieldState extends State<AppMoneyField> {
  late TextEditingController _controller;
  late bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ??
        TextEditingController(
          text: widget.initialPiasters == null
              ? ''
              : formatPiastersInput(widget.initialPiasters!),
        );
  }

  @override
  void dispose() {
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppTextField(
    label: widget.label,
    controller: _controller,
    focusNode: widget.focusNode,
    hint: widget.hint,
    errorText: widget.errorText,
    required: widget.required,
    readOnly: widget.readOnly,
    enabled: widget.enabled,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    textInputAction: widget.textInputAction,
    inputFormatters: [_MoneyInputFormatter()],
    prefixIcon: const Icon(LucideIcons.banknote, size: 18),
    suffixIcon: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.currencyLabel,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
    onChanged: (value) =>
        widget.onChangedPiasters?.call(parseMoneyToPiasters(value)),
    onFieldSubmitted: widget.onFieldSubmitted == null
        ? null
        : (value) => widget.onFieldSubmitted!(parseMoneyToPiasters(value)),
  );
}
