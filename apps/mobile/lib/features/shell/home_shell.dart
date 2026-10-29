import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/gen/app_localizations.dart';
import '../alarms/alarm_providers.dart';

/// Bottom navigation around the five main sections. While it is on screen,
/// scheduled reminders follow every change to the awrad.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(alarmSyncProvider);
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.wb_twilight_rounded), label: l.tabToday),
          NavigationDestination(icon: const Icon(Icons.menu_book_rounded), label: l.tabMushaf),
          NavigationDestination(icon: const Icon(Icons.edit_note_rounded), label: l.tabTadabbur),
          NavigationDestination(icon: const Icon(Icons.local_library_rounded), label: l.tabBooks),
          NavigationDestination(icon: const Icon(Icons.insights_rounded), label: l.tabInsights),
        ],
      ),
    );
  }
}

/// Placeholder for sections still being built. Says what is coming.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, required this.description, required this.icon});
  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(l.comingSoonTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(description, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          ]),
        ),
      ),
    );
  }
}
