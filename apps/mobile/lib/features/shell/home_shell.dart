import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/gen/app_localizations.dart';
import '../account/sync_controller.dart';
import '../alarms/alarm_providers.dart';
import '../books/circles_providers.dart';

/// Bottom navigation around the five main sections. While it is on screen,
/// scheduled reminders follow every change to the awrad, and a signed-in
/// account stays in sync.
class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(alarmSyncProvider);
    ref.watch(syncControllerProvider);
    ref.watch(circleProgressSyncProvider);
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
