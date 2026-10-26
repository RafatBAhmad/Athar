import 'package:athar/app/app.dart';
import 'package:athar/app/providers.dart';
import 'package:athar/data/db/app_database.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // 4pm on a normal day: after Asr in Jerusalem regardless of the test zone.
  final now = DateTime(2026, 10, 20, 16, 0);

  Future<AppDatabase> pumpApp(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({'user.name': 'عبد الله'});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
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
    return db;
  }

  Future<void> tearDownApp(WidgetTester tester, AppDatabase db) async {
    // Dispose the providers (cancelling drift streams), then close the
    // database on the real event loop: drift's close does not finish under
    // the test's fake clock.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
    await tester.runAsync(db.close);
  }

  testWidgets('shows the day, prayers and starter awrad', (tester) async {
    final db = await pumpApp(tester);
    expect(find.text('مساء الخير، عبد الله'), findsOneWidget);
    expect(find.text('العصر'), findsOneWidget);
    expect(find.text('أذكار الصباح'), findsOneWidget);
    expect(find.text('0/7'), findsOneWidget);
    expect(find.text('ابدأ اليوم، ولو بورد صغير'), findsOneWidget);
    await tearDownApp(tester, db);
  });

  testWidgets('tapping a wird records it and updates the day', (tester) async {
    final db = await pumpApp(tester);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    expect(find.text('1/7'), findsOneWidget);
    expect(find.text('ثابت منذ يوم واحد'), findsOneWidget);

    final rows = await db.select(db.events).get();
    expect(rows.single.type, WirdCompleted.kType);
    expect(rows.single.localDate, const LocalDate(2026, 10, 20).toString());

    // Undo from the snackbar writes a compensating event.
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.text('0/7'), findsOneWidget);
    expect((await db.select(db.events).get()).length, 2);
    await tearDownApp(tester, db);
  });
}
