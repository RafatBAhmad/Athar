import 'package:athar/core/theme/app_theme.dart';
import 'package:athar/data/alarms/alarm_service.dart';
import 'package:athar/domain/adhkar/adhkar.dart';
import 'package:athar/domain/adhkar/tasbih.dart';
import 'package:athar/domain/alarms/alarm_plan.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/features/alarms/alarm_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // Morning, so the day's awrad are still ahead.
  final now = DateTime(2026, 12, 2, 2, 30);

  // Placeholder text: real adhkar are entered by the content editor from their sources.
  FakeRemoteApi server() => FakeRemoteApi()
    ..items['p1'] = const Dhikr(id: 'p1', collection: 'prayer', text: 'نَصٌّ تَجْرِيبِيٌّ', source: 'مصدر تجريبي')
    ..items['p2'] = const Dhikr(id: 'p2', collection: 'prayer', text: 'نص ثان', source: 'مصدر تجريبي', sort: 1);

  testWidgets('any collection can be read from the library, without completing a wird', (tester) async {
    final app = await pumpAthar(tester, now: now, server: server());
    await tester.tap(find.text('الأذكار'));
    await tester.pumpAndSettle();
    expect(find.text('أذكار بعد الصلاة'), findsOneWidget);
    expect(find.text('ذكران'), findsOneWidget);

    await tester.tap(find.text('أذكار بعد الصلاة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نَصٌّ تَجْرِيبِيٌّ'));
    await tester.pump();
    await tester.tap(find.text('نص ثان'));
    await tester.pumpAndSettle();
    expect(find.text('تقبّل الله'), findsOneWidget);
    expect(await app.eventTypes(tester), [DhikrSessionCompleted.kType]);
    await app.dispose(tester);
  });

  testWidgets('a starred dhikr is kept in the favourites and read from there', (tester) async {
    final app = await pumpAthar(tester, now: now, server: server());
    await tester.tap(find.text('الأذكار'));
    await tester.pumpAndSettle();
    expect(find.text('المس النجمة في أي ذكر ليُحفظ هنا.'), findsOneWidget);

    await tester.tap(find.text('أذكار بعد الصلاة'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('أضف إلى المفضلة'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('أزل من المفضلة'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('ذكر واحد'), findsOneWidget);
    await tester.tap(find.text('المفضلة'));
    await tester.pumpAndSettle();
    expect(find.text('نص ثان'), findsOneWidget);
    expect(find.text('نَصٌّ تَجْرِيبِيٌّ'), findsNothing);
    await app.dispose(tester);
  });

  testWidgets('reading settings change the reader, and diacritics can be hidden', (tester) async {
    final app = await pumpAthar(tester, now: now, server: server());
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tapInList(find.text('المظهر والقراءة'));
    expect(find.text('هَكَذَا تَظْهَرُ الْأَذْكَارُ عِنْدَ قِرَاءَتِهَا'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('هكذا تظهر الأذكار عند قراءتها'), findsOneWidget);

    // Dark, whatever the phone says.
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    expect(AppColors.current, Palette.dark);
    expect(Theme.of(tester.element(find.text('حجم الخط'))).brightness, Brightness.dark);
    await tester.tap(find.text('فاتح'));
    await tester.pumpAndSettle();
    expect(AppColors.current, Palette.light);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الأذكار'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أذكار بعد الصلاة'));
    await tester.pumpAndSettle();
    expect(find.text('نص تجريبي'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('the tasbih records each round and what is left when leaving', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await tester.tap(find.text('المسبحة'));
    await tester.pumpAndSettle();
    final counter = find.bySemanticsLabel('عدد التسبيح');
    for (var i = 0; i < 35; i++) {
      await tester.tap(counter);
    }
    await tester.pump();
    expect(find.text('الدورات: 1 · اليوم: 35'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byTooltip('تراجع عن واحدة'));
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final sessions = await tester.runAsync(() => app.events());
    expect([
      for (final e in sessions!)
        if (e.payload case DhikrSessionCompleted(:final setId, :final count)) (setId, count)
    ], [(tasbihSetId(TasbihPhrase.subhanallah), 33), (tasbihSetId(TasbihPhrase.subhanallah), 1)]);
    await app.dispose(tester);
  });

  testWidgets('leaving the tasbih before a round is done keeps the count', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await tester.tap(find.text('المسبحة'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.bySemanticsLabel('عدد التسبيح'));
    }
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final sessions = await tester.runAsync(() => app.events());
    expect([
      for (final e in sessions!)
        if (e.payload case DhikrSessionCompleted(:final count)) count
    ], [5]);
    await app.dispose(tester);
  });

  testWidgets('the Hijri date opens a calendar with the next occasion', (tester) async {
    final app = await pumpAthar(tester, now: now);
    expect(find.text('22 جمادى الآخرة 1448 هـ'), findsOneWidget);
    await tester.tap(find.text('22 جمادى الآخرة 1448 هـ'));
    await tester.pumpAndSettle();
    expect(find.text('جمادى الآخرة 1448'), findsOneWidget);
    expect(find.text('بداية رمضان'), findsOneWidget);
    await tester.tap(find.byTooltip('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('رجب 1448'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('after-prayer reminders are scheduled when turned on and open those adhkar', (tester) async {
    final app = await pumpAthar(tester, now: now);
    expect(app.alarms.current.where((a) => isAfterPrayerReminder(a.wird.id)), isEmpty);
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tapInList(find.text('تذكير بأذكار ما بعد الصلاة'));
    expect(app.alarms.permissionRequests, contains(AlarmStyle.notification));
    // Reminders are rescheduled once the home screen is showing again.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final after = app.alarms.current.where((a) => isAfterPrayerReminder(a.wird.id)).toList();
    // Five prayers a day over the planned days, all still ahead at 2:30.
    expect(after.length, greaterThanOrEqualTo(5));
    expect(after.first.wird.title, 'أذكار بعد الصلاة');
    final payload = AlarmPayload(wirdId: after.first.wird.id, title: '', body: '', style: AlarmStyle.notification);
    expect(routeForAlarm(payload, AlarmAction.opened), '/adhkar/prayer');
    await app.dispose(tester);
  });
}
