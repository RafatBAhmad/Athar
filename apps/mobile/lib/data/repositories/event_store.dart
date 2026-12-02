import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/events/act_event.dart';
import '../../domain/shared/local_date.dart';
import '../db/app_database.dart';

/// Appends events and streams them back. The only writer of the log.
class EventStore {
  EventStore(this._db, {required this.deviceId, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final String deviceId;
  final DateTime Function() _clock;
  static const _uuid = Uuid();

  /// Records [payload] on worship day [day]. [occurredAt] defaults to now.
  Future<ActEvent> append(
    EventPayload payload, {
    required LocalDate day,
    DateTime? occurredAt,
  }) async {
    final now = _clock();
    final event = ActEvent(
      id: _uuid.v7(),
      payload: payload,
      occurredAt: (occurredAt ?? now).toUtc(),
      recordedAt: now.toUtc(),
      localDate: day,
      deviceId: deviceId,
    );
    await _db.transaction(() async {
      await _db.into(_db.events).insert(_toRow(event));
      await _db.into(_db.pendingUploads).insert(PendingUploadsCompanion.insert(id: event.id));
    });
    return event;
  }

  /// Inserts events that came from elsewhere (sync, backup restore).
  /// Duplicates are ignored, which makes import idempotent. Events from a
  /// backup may never have reached the server, so they are queued with
  /// [upload]; events downloaded from it are not.
  Future<void> importAll(Iterable<ActEvent> events, {bool upload = false}) => _db.batch((b) {
        b.insertAll(_db.events, events.map(_toRow), mode: InsertMode.insertOrIgnore);
        if (upload) {
          b.insertAll(_db.pendingUploads, [for (final e in events) PendingUploadsCompanion.insert(id: e.id)],
              mode: InsertMode.insertOrIgnore);
        }
      });

  /// Up to [limit] events still to upload, oldest first.
  Future<List<ActEvent>> pendingUploads({int limit = 500}) async {
    final q = _db.select(_db.events).join([innerJoin(_db.pendingUploads, _db.pendingUploads.id.equalsExp(_db.events.id))])
      ..orderBy([OrderingTerm.asc(_db.events.recordedAt)])
      ..limit(limit);
    return [for (final r in await q.get()) _fromRow(r.readTable(_db.events))];
  }

  /// The server has stored these.
  Future<void> markUploaded(Iterable<String> ids) =>
      (_db.delete(_db.pendingUploads)..where((p) => p.id.isIn(ids))).go();

  Future<int> pendingCount() => _db.pendingUploads.count().getSingle();

  /// Every event on or after [from], live.
  Stream<List<ActEvent>> watchSince(LocalDate from) {
    final q = _db.select(_db.events)
      ..where((e) => e.localDate.isBiggerOrEqualValue(from.toString()))
      ..orderBy([(e) => OrderingTerm.asc(e.recordedAt)]);
    return q.watch().map((rows) => rows.map(_fromRow).toList());
  }

  /// Every event of the given [types], live. Used by long-lived projections
  /// such as page memory, which need the full history.
  Stream<List<ActEvent>> watchTypes(Set<String> types) {
    final q = _db.select(_db.events)
      ..where((e) => e.type.isIn(types))
      ..orderBy([(e) => OrderingTerm.asc(e.occurredAt)]);
    return q.watch().map((rows) => rows.map(_fromRow).toList());
  }

  /// The whole log, oldest first. Used for backups.
  Future<List<ActEvent>> all() async {
    final q = _db.select(_db.events)..orderBy([(e) => OrderingTerm.asc(e.recordedAt)]);
    return (await q.get()).map(_fromRow).toList();
  }

  Future<int> count() => _db.events.count().getSingle();

  Future<LocalDate?> firstDay() async {
    final min = _db.events.localDate.min();
    final row = await (_db.selectOnly(_db.events)..addColumns([min])).getSingle();
    final v = row.read(min);
    return v == null ? null : LocalDate.parse(v);
  }

  EventsCompanion _toRow(ActEvent e) => EventsCompanion.insert(
        id: e.id,
        type: e.type,
        version: Value(e.version),
        payload: jsonEncode(e.payload.toJson()),
        occurredAt: e.occurredAt.millisecondsSinceEpoch,
        recordedAt: e.recordedAt.millisecondsSinceEpoch,
        localDate: e.localDate.toString(),
        deviceId: e.deviceId,
      );

  static ActEvent _fromRow(EventRow r) => ActEvent.fromJson({
        'id': r.id,
        'type': r.type,
        'v': r.version,
        'payload': jsonDecode(r.payload),
        'occurredAt': r.occurredAt,
        'recordedAt': r.recordedAt,
        'localDate': r.localDate,
        'deviceId': r.deviceId,
      });
}
