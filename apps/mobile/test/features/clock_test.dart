import 'dart:convert';

import 'package:athar/domain/alarms/clock.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // Morning, so the day's awrad are still ahead.
  final now = DateTime(2026, 12, 2, 2, 30);

  Future<void> openClock(WidgetTester tester) async {
    await tester.tap(find.text('المنبّه والمؤقت'));
    await tester.pumpAndSettle();
  }

  testWidgets('an alarm at a chosen time is saved and scheduled', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openClock(tester);
    await tester.tap(find.text('منبّه جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'اسم المنبّه (اختياري)'), 'رياضة');
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();
    // 5:00 by default, once, and today since it is still ahead.
    expect(find.text('5:00'), findsOneWidget);
    expect(find.text('رياضة · مرة واحدة'), findsOneWidget);
    expect(find.text('يرنّ اليوم 5:00'), findsOneWidget);
    expect(app.alarms.permissionRequests, contains(AlarmStyle.call));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final ring = app.alarms.current.singleWhere((a) => isClockAlarm(a.wird.id));
    expect(ring.at, DateTime(2026, 12, 2, 5));
    expect(ring.wird.title, 'رياضة');
    expect(ring.style, AlarmStyle.call);
    await app.dispose(tester);
  });

  testWidgets('a ringing clock alarm shows its name and time and answers to the day', (tester) async {
    final a = ClockAlarm(id: 'w', hour: 5, minute: 30, label: 'استيقاظ', once: const LocalDate(2026, 12, 2));
    final app = await pumpAthar(tester,
        now: now, prefs: {'clock.alarms': [jsonEncode(a.toJson())]}, initialLocation: '/call/clock-w');
    expect(find.text('استيقاظ'), findsOneWidget);
    expect(find.text('5:30'), findsOneWidget);
    await tester.tap(find.text('أجب'));
    await tester.pumpAndSettle();
    expect(find.text('ورد اليوم'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('the interval timer sets a cue for every change and clears them when paused', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openClock(tester);
    await tester.tap(find.text('مؤقت التمارين'));
    await tester.pumpAndSettle();
    // A minute of work, ten seconds of rest, five rounds by default; make it three.
    expect(find.text('المدة كاملة: 05:40'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('أقل').last);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('المدة كاملة: 03:20'), findsOneWidget);

    await tester.tap(find.text('ابدأ'));
    await tester.pump();
    await tester.pump();
    expect(find.text('عمل'), findsOneWidget);
    expect(find.text('الدورة 1 من 3'), findsOneWidget);
    expect(app.alarms.cues.map((c) => (c.at.difference(now).inSeconds, c.title)), [
      (60, 'استراحة'),
      (70, 'الدورة 2'),
      (130, 'استراحة'),
      (140, 'الدورة 3'),
      (200, 'انتهى التمرين'),
    ]);
    await tester.tap(find.text('أوقف'));
    await tester.pump();
    expect(app.alarms.cues, isEmpty);
    await tester.tap(find.text('أنهِ'));
    await tester.pump();
    expect(find.text('المدة كاملة: 03:20'), findsOneWidget); // the plan is remembered
    await app.dispose(tester);
  });

  testWidgets('the stopwatch starts, records laps and resets', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openClock(tester);
    await tester.tap(find.text('ساعة الإيقاف'));
    await tester.pumpAndSettle();
    expect(find.text('00:00.00'), findsOneWidget);
    await tester.tap(find.text('ابدأ'));
    await tester.pump();
    await tester.tap(find.text('لفّة'));
    await tester.pump();
    expect(find.text('لفّة 1'), findsOneWidget);
    await tester.tap(find.text('أوقف'));
    await tester.pump();
    await tester.tap(find.text('صفّر'));
    await tester.pump();
    expect(find.text('لفّة 1'), findsNothing);
    await app.dispose(tester);
  });
}
