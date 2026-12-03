import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/adhkar/adhkar_library_screen.dart';
import '../features/adhkar/adhkar_reader_screen.dart';
import '../features/hijri/hijri_calendar_screen.dart';
import '../features/settings/reading_settings_screen.dart';
import '../features/tasbih/tasbih_screen.dart';
import '../features/admin/admin_adhkar_screens.dart';
import '../features/alarms/incoming_call_screen.dart';
import '../features/alarms/prayer_alarms_screen.dart';
import '../features/awrad/awrad_screen.dart';
import '../features/books/benefit_review_screen.dart';
import '../features/books/books_screen.dart';
import '../features/books/circles_screen.dart';
import '../features/clock/clock_screen.dart';
import '../features/alarms/wird_focus_screen.dart';
import '../features/insights/insights_screen.dart';
import '../features/mushaf/mushaf_map_screen.dart';
import '../features/mushaf/mushaf_reader_screen.dart';
import '../features/mushaf/recitation_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/home_shell.dart';
import '../features/tadabbur/note_composer_screen.dart';
import '../features/tadabbur/tadabbur_screen.dart';
import '../features/today/today_screen.dart';
import 'providers.dart';

/// Where the app opens. `main` overrides it when a reminder launched the app.
final initialLocationProvider = Provider<String>((ref) => '/today');

/// The app's routes. Reminders deep-link to `/call/:wird` and `/wird/:wird`.
final routerProvider = Provider<GoRouter>((ref) {
  // Read, not watched: the router must survive settings changes.
  final settings = ref.read(settingsRepositoryProvider);
  return GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    redirect: (context, state) {
      final onWelcome = state.matchedLocation == '/welcome';
      if (!settings.onboarded && !onWelcome) return '/welcome';
      if (settings.onboarded && onWelcome) return '/today';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const OnboardingScreen()),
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
            GoRoute(path: '/tadabbur', builder: (_, _) => const TadabburScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/books', builder: (_, _) => const BooksScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/insights', builder: (_, _) => const InsightsScreen()),
          ]),
        ],
      ),
      GoRoute(
        path: '/recite/:pages',
        builder: (_, state) => RecitationScreen(
          pages: [
            for (final p in state.pathParameters['pages']!.split(','))
              if (int.tryParse(p) case final n? when n >= 1 && n <= 604) n
          ].ifEmpty(604),
        ),
      ),
      GoRoute(path: '/adhkar', builder: (_, _) => const AdhkarLibraryScreen()),
      GoRoute(path: '/tasbih', builder: (_, _) => const TasbihScreen()),
      GoRoute(path: '/clock', builder: (_, _) => const ClockScreen()),
      GoRoute(path: '/hijri', builder: (_, _) => const HijriCalendarScreen()),
      GoRoute(path: '/settings/reading', builder: (_, _) => const ReadingSettingsScreen()),
      GoRoute(path: '/settings/prayer-alarms', builder: (_, _) => const PrayerAlarmsScreen()),
      GoRoute(path: '/awrad', builder: (_, _) => const AwradScreen()),
      GoRoute(
        path: '/adhkar/:collection',
        builder: (_, state) => AdhkarReaderScreen(
          collection: state.pathParameters['collection']!,
          wirdId: state.uri.queryParameters['wird'],
        ),
      ),
      GoRoute(path: '/admin/adhkar', builder: (_, _) => const AdminAdhkarScreen()),
      GoRoute(
        path: '/admin/adhkar/:collection',
        builder: (_, state) => AdminCollectionScreen(collection: state.pathParameters['collection']!),
      ),
      GoRoute(path: '/benefits', builder: (_, _) => const BenefitReviewScreen()),
      GoRoute(path: '/circles', builder: (_, _) => const CirclesScreen()),
      // An invitation link (https://<server>/c/CODE) opening the app.
      GoRoute(path: '/c/:code', builder: (_, state) => CirclesScreen(joinCode: state.pathParameters['code'])),
      GoRoute(
        path: '/circles/:id',
        builder: (_, state) => CircleScreen(circleId: int.tryParse(state.pathParameters['id']!) ?? -1),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: '/page/:page',
        builder: (_, state) => MushafReaderScreen(
          initialPage: (int.tryParse(state.pathParameters['page']!) ?? 1).clamp(1, 604),
        ),
      ),
      GoRoute(
        path: '/note/new',
        builder: (_, state) => NoteComposerScreen(
          surah: int.tryParse(state.uri.queryParameters['surah'] ?? '') ?? 1,
          ayah: int.tryParse(state.uri.queryParameters['ayah'] ?? '') ?? 1,
        ),
      ),
      GoRoute(
        path: '/note/:id/edit',
        builder: (_, state) => NoteComposerScreen(noteId: state.pathParameters['id']),
      ),
      GoRoute(path: '/call/:wird', builder: (_, state) => IncomingCallScreen(wirdId: state.pathParameters['wird']!)),
      GoRoute(path: '/wird/:wird', builder: (_, state) => WirdFocusScreen(wirdId: state.pathParameters['wird']!)),
    ],
  );
});

extension on List<int> {
  List<int> ifEmpty(int fallback) => isEmpty ? [fallback] : this;
}
