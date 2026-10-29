import 'package:athar/app/app.dart';
import 'package:athar/app/providers.dart';
import 'package:athar/data/db/app_database.dart';
import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2026, 10, 29, 16, 0);
  const today = LocalDate(2026, 10, 29);

  Future<AppDatabase> pumpApp(WidgetTester tester, {bool withHistory = true}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    if (withHistory) {
      final store = EventStore(db, deviceId: 't', clock: () => now);
      await tester.runAsync(() async {
        // 45 days: morning awrad kept, a 6-day lapse 20 days ago, Thursdays weak.
        for (var age = 44; age >= 1; age--) {
          final d = today.addDays(-age);
          if (age >= 20 && age < 26) continue;
          if (d.weekday == DateTime.thursday) continue;
          for (final id in ['adhkar-sabah', 'quran-daily', 'duha']) {
            await store.append(WirdCompleted(wirdId: id), day: d);
          }
        }
      });
    }
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        nowProvider.overrideWith((ref) => Stream.value(now)),
      ],
      child: const AtharApp(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أثري').last);
    await tester.pumpAndSettle();
    return db;
  }

  Future<void> tearDownApp(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
    await tester.runAsync(db.close);
  }

  testWidgets('shows the score, the lapse and notes drawn from history', (tester) async {
    final db = await pumpApp(tester);
    expect(find.text('سنتك في مربعات'), findsOneWidget);
    expect(find.text('عُدت بعد فتور'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('أقوى أوقاتك بعد الفجر'), 300);
    expect(find.textContaining('أقوى أوقاتك بعد الفجر'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('يوم الخميس'), 300);
    expect(find.textContaining('يوم الخميس'), findsOneWidget);
    await tearDownApp(tester, db);
  });

  testWidgets('a new user sees how long until insights fill in', (tester) async {
    final db = await pumpApp(tester, withHistory: false);
    expect(find.textContaining('تكتمل تحليلاتك بعد أسبوع'), findsOneWidget);
    await tearDownApp(tester, db);
  });

  testWidgets('the Friday review saves an intention as an event', (tester) async {
    final db = await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.event_available_rounded));
    await tester.pumpAndSettle();
    expect(find.text('محاسبة الجمعة'), findsOneWidget);
    await tester.tap(find.text('قيام ثلاث ليالٍ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احفظ النية'));
    await tester.pumpAndSettle();
    final rows = (await tester.runAsync(() => db.select(db.events).get()))!;
    expect(rows.where((r) => r.type == IntentionSet.kType).length, 1);
    await tearDownApp(tester, db);
  });
}
