import 'dart:convert';

import '../../domain/awrad/wird.dart';
import '../../domain/events/act_event.dart';
import '../../domain/prayer/prayer_times.dart';
import '../repositories/awrad_repository.dart';
import '../repositories/event_store.dart';
import '../repositories/settings_repository.dart';

/// A backup file could not be read: wrong app, damaged, or from a newer
/// version that this one does not understand.
class BackupFormatException implements Exception {
  const BackupFormatException(this.reason);
  final String reason;
  @override
  String toString() => 'BackupFormatException: $reason';
}

/// Everything the user made in Athar, in one JSON file: the whole event
/// log, their awrad and their settings.
class Backup {
  const Backup({required this.createdAt, required this.events, required this.awrad, required this.settings});

  static const format = 'athar-backup';
  static const version = 1;

  final DateTime createdAt;
  final List<ActEvent> events;
  final List<Wird> awrad;
  final Map<String, Object?> settings;

  String encode() => const JsonEncoder.withIndent(' ').convert({
        'format': format,
        'version': version,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'settings': settings,
        'awrad': [for (final w in awrad) wirdToJson(w)],
        'events': [for (final e in events) e.toJson()],
      });

  /// Reads a backup, refusing anything that is not one rather than
  /// restoring half of it.
  static Backup decode(String raw) {
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      throw const BackupFormatException('not JSON');
    }
    if (json is! Map<String, Object?> || json['format'] != format) {
      throw const BackupFormatException('not an Athar backup');
    }
    final v = json['version'];
    if (v is! int || v > version) throw BackupFormatException('unsupported version $v');
    try {
      return Backup(
        createdAt: DateTime.parse(json['createdAt']! as String),
        settings: (json['settings'] as Map?)?.cast<String, Object?>() ?? const {},
        awrad: [for (final w in json['awrad']! as List) wirdFromJson((w as Map).cast<String, Object?>())],
        events: [for (final e in json['events']! as List) ActEvent.fromJson((e as Map).cast<String, Object?>())],
      );
    } catch (e) {
      throw BackupFormatException('damaged: $e');
    }
  }

  static Map<String, Object?> wirdToJson(Wird w) => {
        'id': w.id,
        'title': w.title,
        'detail': w.detail,
        'prayer': w.anchor.prayer.name,
        'offset': w.anchor.offsetMinutes,
        'kind': w.kind.name,
        'order': w.order,
        'archived': w.archived,
        'alarm': w.alarm.name,
      };

  static Wird wirdFromJson(Map<String, Object?> j) => Wird(
        id: j['id']! as String,
        title: j['title']! as String,
        detail: (j['detail'] as String?) ?? '',
        anchor: PrayerAnchor(PrayerName.values.byName(j['prayer']! as String), (j['offset'] as int?) ?? 0),
        kind: WirdKind.values.asNameMap()[j['kind']] ?? WirdKind.custom,
        order: (j['order'] as int?) ?? 0,
        archived: (j['archived'] as bool?) ?? false,
        alarm: AlarmStyle.values.asNameMap()[j['alarm']] ?? AlarmStyle.none,
      );
}

/// What a restore changed.
class RestoreResult {
  const RestoreResult({required this.newEvents, required this.awrad});

  /// Events that were not on this device yet. Restoring the same file twice
  /// adds nothing the second time.
  final int newEvents;
  final int awrad;
}

/// Makes and restores backups.
class BackupService {
  BackupService({required this.events, required this.awrad, required this.settings});
  final EventStore events;
  final AwradRepository awrad;
  final SettingsRepository settings;

  Future<Backup> create(DateTime now) async => Backup(
        createdAt: now,
        events: await events.all(),
        awrad: await awrad.all(),
        settings: settings.exportForBackup(),
      );

  /// Merges the backup into this device: events are added by id (the log
  /// only grows), and the backup's awrad and settings replace the current ones.
  Future<RestoreResult> restore(Backup b) async {
    final before = await events.count();
    await events.importAll(b.events, upload: true);
    final added = await events.count() - before;
    for (final w in b.awrad) {
      await awrad.save(w);
    }
    await settings.importFromBackup(b.settings);
    await settings.setOnboarded();
    return RestoreResult(newEvents: added, awrad: b.awrad.length);
  }

  static String fileName(DateTime now) =>
      'athar-backup-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.json';
}
