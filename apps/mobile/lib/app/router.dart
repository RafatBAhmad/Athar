import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/mushaf/mushaf_map_screen.dart';
import '../features/mushaf/mushaf_reader_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/home_shell.dart';
import '../features/today/today_screen.dart';
import '../l10n/gen/app_localizations.dart';

/// Routes. Deep links from call-style alarms will land on these paths.
GoRouter buildRouter() => GoRouter(
      initialLocation: '/today',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => HomeShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [
              GoRoute(path: '/today', builder: (_, _) => const TodayScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(path: '/mushaf', builder: (_, _) => const MushafMapScreen()),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/tadabbur',
                builder: (context, _) => ComingSoonScreen(
                  title: AppLocalizations.of(context).tabTadabbur,
                  description: AppLocalizations.of(context).comingSoonTadabbur,
                  icon: Icons.edit_note_rounded,
                ),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/books',
                builder: (context, _) => ComingSoonScreen(
                  title: AppLocalizations.of(context).tabBooks,
                  description: AppLocalizations.of(context).comingSoonBooks,
                  icon: Icons.local_library_rounded,
                ),
              ),
            ]),
            StatefulShellBranch(routes: [
              GoRoute(
                path: '/insights',
                builder: (context, _) => ComingSoonScreen(
                  title: AppLocalizations.of(context).tabInsights,
                  description: AppLocalizations.of(context).comingSoonInsights,
                  icon: Icons.insights_rounded,
                ),
              ),
            ]),
          ],
        ),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        GoRoute(
          path: '/page/:page',
          builder: (_, state) => MushafReaderScreen(
            initialPage: (int.tryParse(state.pathParameters['page']!) ?? 1).clamp(1, 604),
          ),
        ),
      ],
    );
