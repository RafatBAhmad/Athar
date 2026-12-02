import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../app/providers.dart';
import '../mushaf/strength_colors.dart';
import 'account_providers.dart';
import 'sync_controller.dart';

/// Sign in with Google, and for admins the content tools. Hidden in builds
/// made without a server.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(remoteConfigProvider).enabled) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final account = session.value?.account;

    Future<void> signIn(Future<bool> Function(SessionNotifier n) how) async {
      final messenger = ScaffoldMessenger.of(context);
      try {
        await how(ref.read(sessionProvider.notifier));
      } catch (_) {
        messenger.showSnackBar(SnackBar(content: Text(l.signInFailed)));
      }
    }

    final hasApple = ref.watch(appleIdentityProvider) != null;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
        child: Text(l.account, style: AppText.muted(12.5)),
      ),
      if (account == null) ...[
        if (hasApple)
          ListTile(
            leading: const Icon(Icons.apple),
            title: Text(l.signInApple),
            subtitle: Text(l.signInHint, style: AppText.muted(13)),
            onTap: session.isLoading ? null : () => signIn((n) => n.signInWithApple()),
          ),
        ListTile(
          leading: const Icon(Icons.account_circle_outlined),
          title: Text(l.signInGoogle),
          subtitle: hasApple ? null : Text(l.signInHint, style: AppText.muted(13)),
          onTap: session.isLoading ? null : () => signIn((n) => n.signIn()),
        ),
      ] else ...[
        ListTile(
          leading: const Icon(Icons.account_circle_rounded, color: AppColors.sage),
          title: Text(account.name.isEmpty ? account.email : account.name),
          subtitle: account.name.isEmpty ? null : Text(account.email, style: AppText.muted(13)),
          trailing: TextButton(
            onPressed: () => ref.read(sessionProvider.notifier).signOut(),
            child: Text(l.signOut),
          ),
        ),
        _SyncTile(),
        ListTile(
          leading: const Icon(Icons.person_remove_outlined, color: AppColors.rose),
          title: Text(l.deleteAccount, style: AppText.body(15, color: AppColors.rose)),
          onTap: () => _confirmDelete(context, ref),
        ),
        if (account.isAdmin)
          ListTile(
            leading: const Icon(Icons.admin_panel_settings_outlined, color: AppColors.dawn),
            title: Text(l.adminAdhkar),
            subtitle: Text(l.adminOnly, style: AppText.muted(13)),
            onTap: () => context.push('/admin/adhkar'),
          ),
      ],
      const Divider(height: 24),
    ]);
  }
}

class _SyncTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final sync = ref.watch(syncControllerProvider);
    final status = sync.running
        ? l.syncRunning
        : sync.failed
            ? l.syncFailed
            : sync.lastAt == null
                ? l.syncNever
                : l.syncedAt(agoDays(l, sync.lastAt!, ref.read(clockProvider)()));
    return ListTile(
      leading: Icon(Icons.sync_rounded, color: sync.failed ? AppColors.rose : AppColors.sage),
      title: Text(l.syncNow),
      subtitle: Text(status, style: AppText.muted(13)),
      onTap: sync.running ? null : () => ref.read(syncControllerProvider.notifier).syncNow(),
    );
  }
}

Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.deleteAccountTitle),
      content: Text(l.deleteAccountBody, style: AppText.body(14)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.rose),
          onPressed: () => Navigator.pop(c, true),
          child: Text(l.deleteAccount),
        ),
      ],
    ),
  );
  if (ok != true) return;
  try {
    await ref.read(sessionProvider.notifier).deleteAccount();
    messenger.showSnackBar(SnackBar(content: Text(l.accountDeleted)));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.adminOffline)));
  }
}
