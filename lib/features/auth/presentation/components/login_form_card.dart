import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/components/app_button.dart';
import '../../../../shared/design_system/components/app_text_field.dart';
import '../../../../shared/design_system/theme_extensions.dart';

enum LoginIdentifierMode { username, email }

/// Password-only sign-in card defaulting to Username + password with an
/// Email + password toggle (works online and offline via local verifier hash).
class LoginFormCard extends StatefulWidget {
  const LoginFormCard({
    super.key,
    required this.brandName,
    required this.logoAsset,
    required this.isLoading,
    this.errorMessage,
    required this.onUsernameSubmit,
    required this.onEmailSubmit,
  });

  final String brandName;
  final String logoAsset;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function(String username, String password)
      onUsernameSubmit;
  final Future<void> Function(String email, String password) onEmailSubmit;

  @override
  State<LoginFormCard> createState() => _LoginFormCardState();
}

class _LoginFormCardState extends State<LoginFormCard> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  LoginIdentifierMode _identifierMode = LoginIdentifierMode.username;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.isLoading) return;
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;
    if (_identifierMode == LoginIdentifierMode.username) {
      await widget.onUsernameSubmit(identifier, password);
    } else {
      await widget.onEmailSubmit(identifier, password);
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
              style: textTheme.bodyMedium?.copyWith(color: semantic.subdued),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ChoiceChip(
                  label: Text(l10n.authTabUsername),
                  selected: _identifierMode == LoginIdentifierMode.username,
                  onSelected: (_) => setState(() {
                    _identifierMode = LoginIdentifierMode.username;
                  }),
                ),
                ChoiceChip(
                  label: Text(l10n.authTabEmail),
                  selected: _identifierMode == LoginIdentifierMode.email,
                  onSelected: (_) => setState(() {
                    _identifierMode = LoginIdentifierMode.email;
                  }),
                ),
              ],
            ),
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
              label: l10n.passwordLabel,
              controller: _passwordController,
              enabled: !widget.isLoading,
              obscureText: _obscurePassword,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              prefixIcon: const Icon(LucideIcons.lock, size: 18),
              suffixIcon: IconButton(
                tooltip:
                    _obscurePassword ? l10n.showPassword : l10n.hidePassword,
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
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
