import 'dart:io';

import 'package:athar/app/app.dart';
import 'package:athar/app/providers.dart';
import 'package:athar/data/db/app_database.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/features/mushaf/mushaf_map.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_data/quran_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final now = DateTime(2026, 10, 20, 16, 0);
  final quran = QuranText.parse(
      File('../../packages/quran-data/source/tanzil/quran-uthmani.txt').readAsStringSync());

  Future<AppDatabase> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    await tester.pumpWidget(ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => now),
        nowProvider.overrideWith((ref) => Stream.value(now)),
        quranTextProvider.overrideWith((ref) async => quran),
      ],
      child: const AtharApp(),
    ));
    await tester.pumpAndSettle();
    return db;
  }

  Future<void> tearDownApp(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(Duration.zero);
    await tester.runAsync(db.close);
  }

  Future<List<String>> types(WidgetTester tester, AppDatabase db) async =>
      (await tester.runAsync(() => db.select(db.events).get()))!.map((r) => r.type).toList();

  testWidgets('page 604 shows its three surahs; memorize then review it', (tester) async {
    final db = await pumpApp(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/page/604');
    await tester.pumpAndSettle();

    expect(find.text('سورة الإخلاص'), findsOneWidget);
    expect(find.text('سورة الفلق'), findsOneWidget);
    expect(find.text('سورة الناس'), findsOneWidget);
    expect(find.text('٦'), findsOneWidget); // An-Nas has six ayat

    await tester.tap(find.text('حفظتها اليوم'));
    await tester.pumpAndSettle();
    expect(await types(tester, db), [PageMemorized.kType]);

    await tester.tap(find.text('جيدة'));
    await tester.pumpAndSettle();
    expect(await types(tester, db), [PageMemorized.kType, PageReviewed.kType]);
    await tearDownApp(tester, db);
  });

  testWidgets('hiding verses lets the reader test themselves', (tester) async {
    final db = await pumpApp(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/page/1');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.visibility_off_rounded));
    await tester.pumpAndSettle();
    expect(find.text('المس الآية لإظهارها'), findsOneWidget);
    await tearDownApp(tester, db);
  });

  testWidgets('tapping a juz number records the whole juz as known', (tester) async {
    final db = await pumpApp(tester);
    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();

    // Juz 30 is the last row; its number sits at the right edge.
    final box = tester.getRect(find.byType(MushafMap));
    final rowHeight = box.height / 30;
    await tester.tapAt(Offset(box.right - 8, box.bottom - rowHeight / 2));
    await tester.pumpAndSettle();
    expect(find.text('هل تحفظ الجزء 30 من قبل؟'), findsOneWidget);

    await tester.tap(find.text('ثابت جداً'));
    await tester.pumpAndSettle();
    final rows = await tester.runAsync(() => db.select(db.events).get());
    expect(rows!.length, 23);
    expect(find.textContaining('1.1'), findsOneWidget); // 23 pages ≈ 1.1 juz
    await tearDownApp(tester, db);
  });
}
