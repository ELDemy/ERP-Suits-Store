import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/formatters.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/components/app_button.dart';
import '../../../../shared/design_system/components/app_money_field.dart';
import '../../../../shared/design_system/components/app_phone_field.dart';
import '../../../../shared/design_system/components/app_quantity_field.dart';
import '../../../../shared/design_system/components/app_text_field.dart';
import '../../../../shared/design_system/theme_extensions.dart';

class PlaygroundFieldsSection extends StatefulWidget {
  const PlaygroundFieldsSection({super.key});

  @override
  State<PlaygroundFieldsSection> createState() =>
      _PlaygroundFieldsSectionState();
}

class _PlaygroundFieldsSectionState extends State<PlaygroundFieldsSection> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int? _piasters = 250000;
  int _quantity = 1;
  String? _lastSubmit;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _lastSubmit = formatEgpFromPiasters(_piasters ?? 0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final density = context.densityTokens;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.playgroundFields,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: density.itemGap),
          AppTextField(
            label: l10n.playgroundCustomerName,
            controller: _nameController,
            required: true,
            prefixIcon: const Icon(LucideIcons.user, size: 18),
            textInputAction: TextInputAction.next,
            validator: (value) => (value == null || value.trim().isEmpty)
                ? l10n.fieldRequired
                : null,
          ),
          SizedBox(height: density.itemGap),
          AppPhoneField(
            label: l10n.playgroundPhone,
            initialValue: '01012345678',
            required: true,
            textInputAction: TextInputAction.next,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (value) => validateEgyptianMobile(
              value,
              requiredMessage: l10n.fieldRequired,
              invalidMessage: l10n.invalidPhoneNumber,
            ),
          ),
          SizedBox(height: density.itemGap),
          AppMoneyField(
            label: l10n.playgroundAmount,
            currencyLabel: l10n.currency,
            initialPiasters: _piasters,
            textInputAction: TextInputAction.done,
            onChangedPiasters: (value) => setState(() => _piasters = value),
            onFieldSubmitted: (_) => _submit(),
          ),
          SizedBox(height: density.itemGap),
          SelectionContainer.disabled(
            child: AppQuantityField(
              label: l10n.playgroundQuantity,
              value: _quantity,
              min: 1,
              max: 25,
              decrementTooltip: l10n.decreaseQuantity,
              incrementTooltip: l10n.increaseQuantity,
              onChanged: (value) => setState(() => _quantity = value),
            ),
          ),
          SizedBox(height: density.itemGap),
          SelectionContainer.disabled(
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppButton(label: l10n.playgroundSubmit, onPressed: _submit),
                if (_lastSubmit != null)
                  Text(
                    l10n.playgroundSubmitted('$_lastSubmit ${l10n.currency}'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: context.semanticColors.success,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
