import 'package:drift/drift.dart';

import '../../domain/awrad/wird.dart';
import '../../domain/prayer/prayer_times.dart';
import '../db/app_database.dart';

/// Reads and edits the user's awrad. Seeds the starter set on first run.
class AwradRepository {
  AwradRepository(this._db);
  final AppDatabase _db;

  Stream<List<Wird>> watchActive() {
    final q = _db.select(_db.awrad)
      ..where((w) => w.archived.equals(false))
      ..orderBy([(w) => OrderingTerm.asc(w.sortOrder)]);
    return q.watch().map((rows) => rows.map(_fromRow).toList());
  }

  /// Every wird, hidden ones too, for managing them.
  Stream<List<Wird>> watchAll() =>
      (_db.select(_db.awrad)..orderBy([(w) => OrderingTerm.asc(w.sortOrder)])).watch().map((rows) => rows.map(_fromRow).toList());

  /// Adds [defaultAwrad] when the table is empty. Safe to call every launch.
  Future<void> seedIfEmpty() async {
    final count = await _db.awrad.count().getSingle();
    if (count > 0) return;
    await _db.batch((b) => b.insertAll(_db.awrad, defaultAwrad.map(_toRow)));
  }

  /// Every wird, archived ones included (for onboarding and editing).
  Future<List<Wird>> all() async {
    final rows = await (_db.select(_db.awrad)..orderBy([(w) => OrderingTerm.asc(w.sortOrder)])).get();
    return rows.map(_fromRow).toList();
  }

  Future<void> save(Wird w) =>
      _db.into(_db.awrad).insertOnConflictUpdate(_toRow(w));

  static AwradCompanion _toRow(Wird w) => AwradCompanion.insert(
        id: w.id,
        title: w.title,
        detail: Value(w.detail),
        anchorPrayer: w.anchor.prayer.name,
        anchorOffset: Value(w.anchor.offsetMinutes),
        kind: w.kind.name,
        sortOrder: Value(w.order),
        archived: Value(w.archived),
        alarm: Value(w.alarm.name),
      );

  static Wird _fromRow(WirdRow r) => Wird(
        id: r.id,
        title: r.title,
        detail: r.detail,
        anchor: PrayerAnchor(PrayerName.values.byName(r.anchorPrayer), r.anchorOffset),
        kind: WirdKind.values.byName(r.kind),
        order: r.sortOrder,
        archived: r.archived,
        alarm: AlarmStyle.values.asNameMap()[r.alarm] ?? AlarmStyle.none,
      );
}
