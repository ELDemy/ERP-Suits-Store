import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/components/app_button.dart';
import '../../../../shared/design_system/components/app_text_field.dart';
import '../../../../shared/design_system/theme_extensions.dart';

enum LoginIdentifierMode { email, username }

enum UsernameSecretMode { password, pin }

/// Reusable sign-in form supporting Email + password and Username + password/PIN.
class LoginFormCard extends StatefulWidget {
  const LoginFormCard({
    super.key,
    required this.brandName,
    required this.logoAsset,
    required this.isLoading,
    this.errorMessage,
    required this.onEmailSubmit,
    required this.onUsernamePasswordSubmit,
    required this.onUsernamePinSubmit,
  });

  final String brandName;
  final String logoAsset;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function(String email, String password) onEmailSubmit;
  final Future<void> Function(String username, String password)
      onUsernamePasswordSubmit;
  final Future<void> Function(String username, String pin) onUsernamePinSubmit;

  @override
  State<LoginFormCard> createState() => _LoginFormCardState();
}

class _LoginFormCardState extends State<LoginFormCard> {
  final _identifierController = TextEditingController();
  final _secretController = TextEditingController();
  LoginIdentifierMode _identifierMode = LoginIdentifierMode.email;
  UsernameSecretMode _secretMode = UsernameSecretMode.password;
  bool _obscureSecret = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _secretController.dispose();
    super.dispose();
  }

  bool get _isPinMode =>
      _identifierMode == LoginIdentifierMode.username &&
      _secretMode == UsernameSecretMode.pin;

  Future<void> _submit() async {
    if (widget.isLoading) return;
    final identifier = _identifierController.text.trim();
    final secret = _secretController.text;
    if (_identifierMode == LoginIdentifierMode.email) {
      await widget.onEmailSubmit(identifier, secret);
    } else if (_secretMode == UsernameSecretMode.password) {
      await widget.onUsernamePasswordSubmit(identifier, secret);
    } else {
      await widget.onUsernamePinSubmit(identifier, secret);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final semantic = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  widget.logoAsset,
                  height: 64,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.brandName,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.signInSubtitle,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: semantic.subdued,
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ChoiceChip(
                  label: Text(l10n.authTabEmail),
                  selected: _identifierMode == LoginIdentifierMode.email,
                  onSelected: (_) => setState(() {
                    _identifierMode = LoginIdentifierMode.email;
                    _secretController.clear();
                  }),
                ),
                ChoiceChip(
                  label: Text(l10n.authTabUsername),
                  selected: _identifierMode == LoginIdentifierMode.username,
                  onSelected: (_) => setState(() {
                    _identifierMode = LoginIdentifierMode.username;
                    _secretController.clear();
                  }),
                ),
              ],
            ),
            if (_identifierMode == LoginIdentifierMode.username) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ChoiceChip(
                    label: Text(l10n.authMethodPassword),
                    selected: _secretMode == UsernameSecretMode.password,
                    onSelected: (_) => setState(() {
                      _secretMode = UsernameSecretMode.password;
                      _secretController.clear();
                    }),
                  ),
                  ChoiceChip(
                    label: Text(l10n.authMethodPin),
                    selected: _secretMode == UsernameSecretMode.pin,
                    onSelected: (_) => setState(() {
                      _secretMode = UsernameSecretMode.pin;
                      _secretController.clear();
                    }),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            AppTextField(
              label: _identifierMode == LoginIdentifierMode.email
                  ? l10n.emailLabel
                  : l10n.usernameLabel,
              controller: _identifierController,
              enabled: !widget.isLoading,
              keyboardType: _identifierMode == LoginIdentifierMode.email
                  ? TextInputType.emailAddress
                  : TextInputType.text,
              textInputAction: TextInputAction.next,
              prefixIcon: Icon(
                _identifierMode == LoginIdentifierMode.email
                    ? LucideIcons.mail
                    : LucideIcons.user,
                size: 18,
              ),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: _isPinMode ? l10n.pinLabel : l10n.passwordLabel,
              controller: _secretController,
              enabled: !widget.isLoading,
              obscureText: _obscureSecret,
              keyboardType:
                  _isPinMode ? TextInputType.number : TextInputType.text,
              textInputAction: TextInputAction.done,
              inputFormatters: _isPinMode
                  ? [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ]
                  : null,
              prefixIcon: Icon(
                _isPinMode ? LucideIcons.keyRound : LucideIcons.lock,
                size: 18,
              ),
              suffixIcon: IconButton(
                tooltip: _obscureSecret
                    ? l10n.showPassword
                    : l10n.hidePassword,
                onPressed: () =>
                    setState(() => _obscureSecret = !_obscureSecret),
                icon: Icon(
                  _obscureSecret ? LucideIcons.eye : LucideIcons.eyeOff,
                  size: 18,
                ),
              ),
              onFieldSubmitted: (_) => _submit(),
            ),
            if (widget.errorMessage != null) ...[
              const SizedBox(height: 14),
              Text(
                widget.errorMessage!,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: semantic.error),
              ),
            ],
            const SizedBox(height: 20),
            AppButton(
              label: l10n.signIn,
              icon: LucideIcons.logIn,
              isLoading: widget.isLoading,
              expand: true,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
