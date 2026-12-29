import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/arabic_text.dart';
import 'app_text_field.dart';

/// Normalizes Arabic-Indic digits to Western digits and keeps only digits and
/// an optional leading `+`, preserving leading zeroes (e.g. `01012345678`).
String normalizePhoneInput(String raw) {
  final western = normalizeToWesternDigits(raw.trim());
  final buffer = StringBuffer();
  for (var i = 0; i < western.length; i++) {
    final unit = western.codeUnitAt(i);
    if (unit >= 0x30 && unit <= 0x39) {
      buffer.writeCharCode(unit);
    } else if (unit == 0x2b && buffer.isEmpty) {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}

/// Matches an 11-digit Egyptian mobile number starting with `01`
/// (e.g., `01097662212`).
final _egyptianMobilePattern = RegExp(r'^01\d{9}$');

/// Returns `true` when [raw] normalizes to an 11-digit number starting with `01`.
bool isValidEgyptianMobile(String raw) =>
    _egyptianMobilePattern.hasMatch(normalizePhoneInput(raw));

/// Reusable validator for Egyptian mobile numbers (`01` + 9 digits = 11 total).
String? validateEgyptianMobile(
  String? raw, {
  required String invalidMessage,
  String? requiredMessage,
}) {
  final normalized = normalizePhoneInput(raw ?? '');
  if (normalized.isEmpty) return requiredMessage;
  if (!_egyptianMobilePattern.hasMatch(normalized)) return invalidMessage;
  return null;
}

class _PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = normalizePhoneInput(newValue.text);
    return TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
  }
}

/// Phone input following app directionality (starts right in RTL), normalizing
/// Arabic digits and keeping leading zeroes.
class AppPhoneField extends StatelessWidget {
  const AppPhoneField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.hint,
    this.errorText,
    this.required = false,
    this.readOnly = false,
    this.enabled = true,
    this.textInputAction,
    this.validator,
    this.autovalidateMode,
    this.onChanged,
    this.onFieldSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final String? hint;
  final String? errorText;
  final bool required;
  final bool readOnly;
  final bool enabled;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode? autovalidateMode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) => AppTextField(
    label: label,
    controller: controller,
    initialValue: initialValue == null
        ? null
        : normalizePhoneInput(initialValue!),
    focusNode: focusNode,
    hint: hint,
    errorText: errorText,
    required: required,
    readOnly: readOnly,
    enabled: enabled,
    keyboardType: TextInputType.phone,
    textInputAction: textInputAction,
    inputFormatters: [_PhoneInputFormatter()],
    prefixIcon: const Icon(LucideIcons.phone, size: 18),
    validator: validator,
    autovalidateMode: autovalidateMode,
    onChanged: (value) => onChanged?.call(normalizePhoneInput(value)),
    onFieldSubmitted: onFieldSubmitted == null
        ? null
        : (value) => onFieldSubmitted!(normalizePhoneInput(value)),
  );
}

