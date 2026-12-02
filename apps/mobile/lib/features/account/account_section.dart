import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'account_providers.dart';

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
