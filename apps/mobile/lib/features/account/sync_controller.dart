import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/remote/remote_api.dart';
import '../../data/sync/sync_service.dart';
import 'account_providers.dart';

/// Where syncing stands, for the account section.
class SyncState {
  const SyncState({this.running = false, this.lastAt, this.failed = false});
  final bool running;
  final DateTime? lastAt;
  final bool failed;
}

final syncServiceProvider = Provider<SyncService?>((ref) {
  final api = ref.watch(remoteApiProvider);
  if (api == null) return null;
  return SyncService(
    api: api,
    events: ref.watch(eventStoreProvider),
    awrad: ref.watch(awradRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    prefs: ref.watch(sharedPreferencesProvider),
    clock: ref.watch(clockProvider),
  );
});

/// Syncs while signed in: on sign-in and app start, when the app comes back
/// to the foreground, and a few seconds after anything changes locally.
class SyncController extends Notifier<SyncState> {
  Timer? _pending;
  static const delay = Duration(seconds: 5);

  @override
  SyncState build() {
    ref.onDispose(() => _pending?.cancel());
    final lifecycle = AppLifecycleListener(onResume: syncNow);
    ref.onDispose(lifecycle.dispose);

    ref.listen(sessionProvider, (prev, next) {
      final was = prev?.value, now = next.value;
      if (now != null && was?.token != now.token) unawaited(syncNow());
      if (now == null && was != null) unawaited(ref.read(syncServiceProvider)?.reset() ?? Future.value());
    }, fireImmediately: true);
    ref.listen(recentEventsProvider, (_, _) => schedule());
    ref.listen(awradProvider, (_, _) => schedule());
    ref.listen(prayerSettingsProvider, (_, _) => schedule());

    return SyncState(lastAt: ref.read(syncServiceProvider)?.lastSyncedAt);
  }

  /// Syncs soon, folding a burst of changes into one sync.
  void schedule() {
    if (ref.read(sessionProvider).value == null) return;
    _pending?.cancel();
    _pending = Timer(delay, syncNow);
  }

  Future<void> syncNow() async {
    final service = ref.read(syncServiceProvider);
    final session = ref.read(sessionProvider).value;
    if (service == null || session == null || state.running) return;
    _pending?.cancel();
    state = SyncState(running: true, lastAt: state.lastAt);
    try {
      final result = await service.sync(session.token);
      if (result.profileChanged) {
        // Settings live in preferences; reload everything read from them.
        ref
          ..invalidate(settingsRepositoryProvider)
          ..invalidate(prayerSettingsProvider)
          ..invalidate(memorizationSettingsProvider);
      }
      state = SyncState(lastAt: service.lastSyncedAt);
    } on RemoteException catch (e) {
      state = SyncState(lastAt: state.lastAt, failed: true);
      if (e.unauthorized) await ref.read(sessionProvider.notifier).signOut();
    } catch (_) {
      // Offline or the server is away: try again on the next change or resume.
      state = SyncState(lastAt: state.lastAt, failed: true);
    }
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncState>(SyncController.new);
