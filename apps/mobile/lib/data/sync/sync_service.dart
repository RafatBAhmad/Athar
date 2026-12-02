import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/events/act_event.dart';
import '../backup/backup.dart';
import '../remote/remote_api.dart';
import '../repositories/awrad_repository.dart';
import '../repositories/event_store.dart';
import '../repositories/settings_repository.dart';

/// What one sync did.
class SyncResult {
  const SyncResult({required this.uploaded, required this.downloaded, required this.profileChanged});
  final int uploaded;
  final int downloaded;

  /// The awrad or settings on this phone were replaced by the account's.
  final bool profileChanged;
}

/// Keeps this phone and the account in step.
///
/// Events: the phone uploads what it recorded and downloads what it has not
/// seen. The log only grows, so merging is a union by id.
///
/// Profile (awrad and settings): one copy per account. A phone sends its
/// copy when it changed it since the last sync, and the server keeps the
/// newest. A phone that has never synced takes the account's copy, so
/// signing in on a new phone brings your awrad instead of the defaults.
class SyncService {
  SyncService({
    required this.api,
    required this.events,
    required this.awrad,
    required this.settings,
    required this.prefs,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final RemoteApi api;
  final EventStore events;
  final AwradRepository awrad;
  final SettingsRepository settings;
  final SharedPreferences prefs;
  final DateTime Function() _clock;

  static const _kCursor = 'sync.cursor';
  static const _kProfileHash = 'sync.profileHash';
  static const _kProfileAt = 'sync.profileAt';
  static const _kLastAt = 'sync.lastAt';

  DateTime? get lastSyncedAt {
    final ms = prefs.getInt(_kLastAt);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  /// Forgets what this phone knows of an account, after signing out.
  Future<void> reset() async {
    for (final k in [_kCursor, _kProfileHash, _kProfileAt, _kLastAt]) {
      await prefs.remove(k);
    }
  }

  Future<SyncResult> sync(String token) async {
    final uploaded = await _upload(token);
    final downloaded = await _download(token);
    final profileChanged = await _syncProfile(token);
    await prefs.setInt(_kLastAt, _clock().millisecondsSinceEpoch);
    return SyncResult(uploaded: uploaded, downloaded: downloaded, profileChanged: profileChanged);
  }

  Future<int> _upload(String token) async {
    var total = 0;
    while (true) {
      final batch = await events.pendingUploads();
      if (batch.isEmpty) return total;
      total += await api.uploadEvents(token, [for (final e in batch) e.toJson()]);
      await events.markUploaded([for (final e in batch) e.id]);
    }
  }

  Future<int> _download(String token) async {
    var cursor = prefs.getInt(_kCursor) ?? 0;
    var total = 0;
    while (true) {
      final page = await api.downloadEvents(token, cursor);
      if (page.events.isNotEmpty) {
        await events.importAll([for (final e in page.events) ActEvent.fromJson(e)]);
        total += page.events.length;
      }
      cursor = page.cursor;
      await prefs.setInt(_kCursor, cursor);
      if (!page.more) return total;
    }
  }

  Future<Map<String, Object?>> _localProfile() async => {
        'awrad': [for (final w in await awrad.all()) Backup.wirdToJson(w)],
        'settings': settings.exportForBackup(),
      };

  static String _hash(Map<String, Object?> doc) => sha256.convert(utf8.encode(jsonEncode(doc))).toString();

  Future<void> _apply(Map<String, Object?> doc) async {
    for (final w in (doc['awrad'] as List? ?? const [])) {
      await awrad.save(Backup.wirdFromJson((w as Map).cast()));
    }
    await settings.importFromBackup((doc['settings'] as Map? ?? const {}).cast());
  }

  Future<void> _remember(int updatedAt) async {
    await prefs.setString(_kProfileHash, _hash(await _localProfile()));
    await prefs.setInt(_kProfileAt, updatedAt);
  }

  Future<bool> _syncProfile(String token) async {
    final local = await _localProfile();
    final lastHash = prefs.getString(_kProfileHash);
    final lastAt = prefs.getInt(_kProfileAt) ?? 0;
    final remote = await api.profile(token);

    // A phone that never synced takes the account's copy, if there is one.
    if (lastHash == null && remote.doc != null) {
      await _apply(remote.doc!);
      await _remember(remote.updatedAt);
      return true;
    }
    if (lastHash != _hash(local)) {
      final now = _clock().millisecondsSinceEpoch;
      final kept = await api.putProfile(token, local, now);
      // Another phone changed it more recently: the server kept theirs.
      if (kept.updatedAt > now && kept.doc != null) {
        await _apply(kept.doc!);
        await _remember(kept.updatedAt);
        return true;
      }
      await _remember(kept.updatedAt);
      return false;
    }
    if (remote.doc != null && remote.updatedAt > lastAt) {
      await _apply(remote.doc!);
      await _remember(remote.updatedAt);
      return true;
    }
    return false;
  }
}
