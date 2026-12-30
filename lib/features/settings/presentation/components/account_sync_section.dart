import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/domain/erp_enums.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/components/app_button.dart';
import '../../../../shared/design_system/components/app_status_badge.dart';
import '../../../../shared/design_system/components/app_text_field.dart';
import '../../../../shared/design_system/theme_extensions.dart';
import '../../../../shared/errors/error_mapper.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/components/set_pin_dialog.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../sync/presentation/cubit/sync_status_cubit.dart';
import '../../../sync/presentation/cubit/sync_status_state.dart';

/// Account session, device registration, PIN, and full manual sync controls.
class AccountSyncSection extends StatefulWidget {
  const AccountSyncSection({super.key});

  @override
  State<AccountSyncSection> createState() => _AccountSyncSectionState();
}

class _AccountSyncSectionState extends State<AccountSyncSection> {
  final _deviceNameController = TextEditingController();
  String? _loadedOrgId;

  @override
  void initState() {
    super.initState();
    _deviceNameController.text = _defaultDeviceName();
  }

  @override
  void dispose() {
    _deviceNameController.dispose();
    super.dispose();
  }

  String _defaultDeviceName() {
    try {
      final host = Platform.localHostname.trim();
      if (host.isNotEmpty) return host;
    } catch (_) {
      // Fallback below when hostname is unavailable.
    }
    return Platform.isAndroid ? 'Android Device' : 'Desktop Device';
  }

  DevicePlatform _currentPlatform() =>
      Platform.isAndroid ? DevicePlatform.android : DevicePlatform.windows;

  void _ensureSyncLoaded(String orgId) {
    if (_loadedOrgId == orgId) return;
    _loadedOrgId = orgId;
    context.read<SyncStatusCubit>().load(orgId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(LucideIcons.cloud, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(l10n.accountAndSync, style: textTheme.titleLarge),
            ),
          ],
        ),
        const SizedBox(height: 16),
        BlocConsumer<AuthCubit, AuthState>(
          listener: (context, authState) {
            if (authState is AuthAuthenticatedState) {
              _ensureSyncLoaded(authState.session.employee.orgId);
              if (authState.pinUpdated) {
                context.read<AuthCubit>().acknowledgePostSignInPrompt();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.pinSaved)),
                );
              }
            } else if (authState is AuthUnauthenticatedState) {
              _loadedOrgId = null;
              context.read<SyncStatusCubit>().reset();
            }
          },
          builder: (context, authState) {
            if (authState is AuthLoadingState && authState.session == null) {
              return const LinearProgressIndicator();
            }
            final session = switch (authState) {
              AuthAuthenticatedState(:final session) => session,
              AuthLoadingState(:final session) => session,
              _ => null,
            };
            if (session == null) {
              return _SignedOutCard(
                onSignIn: () => context.push(AppRoutes.login),
              );
            }
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                _ensureSyncLoaded(session.employee.orgId);
              }
            });
            return _SignedInPanel(
              session: session,
              deviceNameController: _deviceNameController,
              onRegisterDevice: () => context
                  .read<SyncStatusCubit>()
                  .registerDevice(
                    orgId: session.employee.orgId,
                    deviceId: session.deviceId,
                    name: _deviceNameController.text,
                    platform: _currentPlatform(),
                  ),
              onSyncNow: () => context.read<SyncStatusCubit>().syncNow(
                    orgId: session.employee.orgId,
                    branchId: session.employee.branchId,
                  ),
              onSetPin: () => SetPinDialog.show(context),
              onSignInAgain: () => context.push(AppRoutes.login),
              onSignOut: () => context.read<AuthCubit>().signOut(),
            );
          },
        ),
      ],
    );
  }
}

class _SignedOutCard extends StatelessWidget {
  const _SignedOutCard({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.notSignedIn,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            AppButton(
              label: l10n.signIn,
              icon: LucideIcons.logIn,
              onPressed: onSignIn,
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedInPanel extends StatelessWidget {
  const _SignedInPanel({
    required this.session,
    required this.deviceNameController,
    required this.onRegisterDevice,
    required this.onSyncNow,
    required this.onSetPin,
    required this.onSignInAgain,
    required this.onSignOut,
  });

  final AuthSessionEntity session;
  final TextEditingController deviceNameController;
  final VoidCallback onRegisterDevice;
  final VoidCallback onSyncNow;
  final VoidCallback onSetPin;
  final VoidCallback onSignInAgain;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final semantic = context.semanticColors;
    final employee = session.employee;
    final subtitle = [
      if (employee.username != null && employee.username!.isNotEmpty)
        employee.username!,
      if (session.email != null && session.email!.isNotEmpty) session.email!,
    ].join(' · ');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: semantic.subdued,
                            ),
                      ),
                  ],
                ),
                if (session.unlockedOffline)
                  AppStatusBadge(
                    label: l10n.syncUnlockedOffline,
                    tone: AppStatusTone.warning,
                  ),
              ],
            ),
            if (session.needsCloudReauth) ...[
              const SizedBox(height: 12),
              Text(
                l10n.syncNeedsReauth,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: semantic.warning,
                    ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  label: l10n.signInAgain,
                  icon: LucideIcons.refreshCw,
                  variant: AppButtonVariant.secondary,
                  onPressed: onSignInAgain,
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            BlocBuilder<SyncStatusCubit, SyncStatusState>(
              builder: (context, syncState) {
                if (syncState is SyncStatusLoadingState) {
                  return const LinearProgressIndicator();
                }
                final isSyncing = syncState is SyncStatusSyncingState;
                final snapshot = switch (syncState) {
                  SyncStatusIdleState(:final snapshot) => snapshot,
                  SyncStatusSyncingState(:final snapshot) => snapshot,
                  SyncStatusLoadingState() => null,
                };
                final lastReport = syncState is SyncStatusIdleState
                    ? syncState.lastReport
                    : null;
                final error = syncState is SyncStatusIdleState
                    ? syncState.error
                    : null;
                if (snapshot == null) return const SizedBox.shrink();

                final paddedNum = snapshot.deviceNum?.toString().padLeft(2, '0');
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      snapshot.isDeviceRegistered && paddedNum != null
                          ? '${l10n.deviceLabel}: ${l10n.deviceNumberValue(paddedNum)}'
                          : l10n.deviceNotRegistered,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    if (!snapshot.isDeviceRegistered) ...[
                      AppTextField(
                        label: l10n.deviceNameLabel,
                        controller: deviceNameController,
                        enabled: !isSyncing,
                        prefixIcon: const Icon(LucideIcons.monitor, size: 18),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppButton(
                          label: l10n.registerDevice,
                          icon: LucideIcons.badgeCheck,
                          variant: AppButtonVariant.secondary,
                          isLoading: isSyncing,
                          onPressed: onRegisterDevice,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Wrap(
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        Text(
                          l10n.pendingChangesCount(snapshot.pendingOutboxCount),
                        ),
                        if (snapshot.failedOutboxCount > 0)
                          Text(
                            l10n.failedChangesCount(snapshot.failedOutboxCount),
                            style: TextStyle(color: semantic.error),
                          ),
                        Text(
                          l10n.pendingFilesCount(
                            snapshot.pendingAttachmentCount,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      snapshot.lastSyncedAtIso == null
                          ? l10n.neverSynced
                          : l10n.lastSyncedAt(snapshot.lastSyncedAtIso!),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: semantic.subdued,
                          ),
                    ),
                    if (lastReport != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.syncSummary(
                          lastReport.pushedCount,
                          lastReport.pulledRowCount,
                          lastReport.uploadedFilesCount,
                        ),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: semantic.success,
                            ),
                      ),
                    ],
                    if (error != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        error.toMessage(l10n),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: semantic.error,
                            ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        AppButton(
                          label: isSyncing ? l10n.syncing : l10n.syncNow,
                          icon: LucideIcons.refreshCw,
                          isLoading: isSyncing,
                          onPressed:
                              snapshot.isDeviceRegistered ? onSyncNow : null,
                        ),
                        AppButton(
                          label: l10n.setOrChangePin,
                          icon: LucideIcons.keyRound,
                          variant: AppButtonVariant.secondary,
                          onPressed: onSetPin,
                        ),
                        AppButton(
                          label: l10n.signOut,
                          icon: LucideIcons.logOut,
                          variant: AppButtonVariant.destructive,
                          onPressed: onSignOut,
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
