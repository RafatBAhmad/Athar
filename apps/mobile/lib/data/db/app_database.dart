import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../../domain/awrad/wird.dart';

part 'app_database.g.dart';

/// The append-only log. App code inserts rows and never updates them.
@DataClassName('EventRow')
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get payload => text()();
  IntColumn get occurredAt => integer()();
  IntColumn get recordedAt => integer()();

  /// Worship day `YYYY-MM-DD` the act belongs to.
  TextColumn get localDate => text()();
  TextColumn get deviceId => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The user's awrad. Configuration, not history, so rows are editable.
@DataClassName('WirdRow')
class Awrad extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get detail => text().withDefault(const Constant(''))();
  TextColumn get anchorPrayer => text()();
  IntColumn get anchorOffset => integer().withDefault(const Constant(0))();
  TextColumn get kind => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// [AlarmStyle] name. Added in schema 2.
  TextColumn get alarm => text().withDefault(const Constant('none'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Events written on this phone that the server has not stored yet. Kept
/// apart from [Events] so the log itself is never updated. Added in schema 3.
@DataClassName('PendingUploadRow')
class PendingUploads extends Table {
  TextColumn get id => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Events, Awrad, PendingUploads])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _open());

  static QueryExecutor _open() => driftDatabase(name: 'athar');

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
              'CREATE INDEX events_local_date ON events (local_date)');
          await customStatement('CREATE INDEX events_type ON events (type)');
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.addColumn(awrad, awrad.alarm);
          if (from < 3) {
            await m.createTable(pendingUploads);
            // Everything recorded before sync existed still has to reach the server.
            await customStatement('INSERT INTO pending_uploads (id) SELECT id FROM events');
          }
          // Adhkar awrad that joined the starter set later: phones set up
          // before them get them too, without an alarm they did not choose.
          if (from < 4) await _addWird(sleepAdhkar);
          if (from < 5) await _addWird(wakeAdhkar);
        },
      );

  Future<void> _addWird(Wird w) => customStatement(
        'INSERT OR IGNORE INTO awrad (id, title, anchor_prayer, anchor_offset, kind, sort_order) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        [w.id, w.title, w.anchor.prayer.name, w.anchor.offsetMinutes, w.kind.name, w.order],
      );
}
