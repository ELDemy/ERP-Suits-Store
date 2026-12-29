import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/arabic_text.dart';
import '../theme_extensions.dart';
import 'app_icon_button.dart';

class _QuantityFormatter extends TextInputFormatter {
  static final _digitsOnly = RegExp(r'^\d*$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = normalizeToWesternDigits(newValue.text);
    if (!_digitsOnly.hasMatch(normalized)) return oldValue;
    return TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }
}

/// Integer quantity stepper with direct Arabic/Western digit entry.
class AppQuantityField extends StatefulWidget {
  const AppQuantityField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.decrementTooltip,
    required this.incrementTooltip,
    this.min = 0,
    this.max = 9999,
    this.enabled = true,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final bool enabled;
  final String decrementTooltip;
  final String incrementTooltip;
  final ValueChanged<int> onChanged;

  @override
  State<AppQuantityField> createState() => _AppQuantityFieldState();
}

class _AppQuantityFieldState extends State<AppQuantityField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.value}');
  }

  @override
  void didUpdateWidget(AppQuantityField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      final expected = '${widget.value}';
      if (_controller.text != expected) {
        _controller.value = TextEditingValue(
          text: expected,
          selection: TextSelection.collapsed(offset: expected.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update(int next) {
    final clamped = next.clamp(widget.min, widget.max);
    final text = '$clamped';
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    if (clamped != widget.value) widget.onChanged(clamped);
  }

  @override
  Widget build(BuildContext context) {
    final density = context.densityTokens;
    final canDecrement = widget.enabled && widget.value > widget.min;
    final canIncrement = widget.enabled && widget.value < widget.max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.label, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIconButton(
              icon: LucideIcons.minus,
              tooltip: widget.decrementTooltip,
              onPressed: canDecrement ? () => _update(widget.value - 1) : null,
            ),
            SizedBox(width: density.itemGap / 2),
            SizedBox(
              width: 84,
              child: TextField(
                controller: _controller,
                enabled: widget.enabled,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [_QuantityFormatter()],
                onChanged: (raw) {
                  final parsed = int.tryParse(raw);
                  if (parsed != null) {
                    widget.onChanged(parsed.clamp(widget.min, widget.max));
                  }
                },
                onEditingComplete: () {
                  final parsed = int.tryParse(_controller.text) ?? widget.min;
                  _update(parsed);
                  FocusScope.of(context).unfocus();
                },
              ),
            ),
            SizedBox(width: density.itemGap / 2),
            AppIconButton(
              icon: LucideIcons.plus,
              tooltip: widget.incrementTooltip,
              onPressed: canIncrement ? () => _update(widget.value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}

