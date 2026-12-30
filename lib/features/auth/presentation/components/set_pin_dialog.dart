import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/components/app_button.dart';
import '../../../../shared/design_system/components/app_text_field.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

/// Optional prompt shown after cloud sign-in or launched from Settings to save
/// a device-bound offline PIN (4–6 numeric digits).
class SetPinDialog extends StatefulWidget {
  const SetPinDialog({super.key});

  static Future<bool?> show(BuildContext context) => showDialog<bool>(
        context: context,
        builder: (_) => BlocProvider.value(
          value: context.read<AuthCubit>(),
          child: const SetPinDialog(),
        ),
      );

  @override
  State<SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<SetPinDialog> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  String? _validationError;
  bool _saving = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      setState(() => _validationError = l10n.pinInvalidLength);
      return;
    }
    if (pin != confirm) {
      setState(() => _validationError = l10n.pinMismatch);
      return;
    }
    setState(() {
      _validationError = null;
      _saving = true;
    });
    final ok = await context.read<AuthCubit>().setPin(pin);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      final state = context.read<AuthCubit>().state;
      setState(() {
        _saving = false;
        if (state is AuthAuthenticatedState && state.error != null) {
          _validationError = l10n.pinInvalidLength;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.setPinTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.setPinSubtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: l10n.pinLabel,
              controller: _pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              prefixIcon: const Icon(LucideIcons.keyRound, size: 18),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: l10n.confirmPinLabel,
              controller: _confirmController,
              obscureText: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              prefixIcon: const Icon(LucideIcons.shieldCheck, size: 18),
              errorText: _validationError,
              onFieldSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.skipForNow),
        ),
        AppButton(
          label: l10n.savePin,
          isLoading: _saving,
          onPressed: _save,
        ),
      ],
    );
  }
}

