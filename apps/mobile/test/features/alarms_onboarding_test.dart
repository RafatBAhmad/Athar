import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // Morning, so the day's awrad are still ahead.
  final now = DateTime(2026, 11, 2, 2, 30);

  testWidgets('a first launch goes through onboarding to Today', (tester) async {
    final app = await pumpAthar(tester, now: now, onboarded: false);
    expect(find.text('وردٌ صغير كل يوم، يصنع أثراً كبيراً.'), findsOneWidget);

    await tester.tap(find.text('لنبدأ'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'مريم');
    // Country, governorate, town.
    expect(find.text('القدس · فلسطين'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.place_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('فلسطين'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('محافظة نابلس'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نابلس'));
    await tester.pumpAndSettle();
    expect(find.text('نابلس · فلسطين'), findsOneWidget);
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    // Drop night prayer; keep the rest.
    await tester.scrollUntilVisible(find.text('قيام الليل'), 100,
        scrollable: find.ancestor(of: find.text('أذكار الصباح'), matching: find.byType(Scrollable)).first);
    await tester.tap(find.text('قيام الليل'));
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أحفظ جزء عمّ'));
    await tester.tap(find.text('ابدأ رحلتك'));
    await tester.pumpAndSettle();

    expect(find.text('صباح الخير، مريم'), findsOneWidget);
    expect(find.text('0/8'), findsOneWidget);
    expect(find.text('قيام الليل'), findsNothing);
    // Juz 'Amma recorded as known: 23 pages.
    expect((await app.eventTypes(tester)).where((t) => t == PageMemorized.kType), hasLength(23));
    // The starter reminders were scheduled after asking permission.
    expect(app.alarms.permissionRequests, isNotEmpty);
    expect(app.alarms.current.map((a) => a.wird.id).toSet(), {'adhkar-sabah', 'adhkar-masa', 'adhkar-nawm', 'adhkar-istiqaz'});
    await app.dispose(tester);
  });

  testWidgets('memorizing from Al-Fatiha with Juz 1 known continues at Juz 2', (tester) async {
    final app = await pumpAthar(tester, now: now, onboarded: false);
    for (final step in ['لنبدأ', 'التالي', 'التالي']) {
      await tester.tap(find.text(step));
      await tester.pumpAndSettle();
    }
    expect(find.text('أحفظ جزء عمّ'), findsOneWidget);
    await tester.tap(find.text('من سورة الفاتحة'));
    await tester.pumpAndSettle();
    expect(find.text('أحفظ جزء عمّ'), findsNothing);
    await tester.tap(find.text('أحفظ الجزء الأول'));
    await tester.tap(find.text('ابدأ رحلتك'));
    await tester.pumpAndSettle();

    expect((await app.eventTypes(tester)).where((t) => t == PageMemorized.kType), hasLength(21));
    await tester.tap(find.text('المصحف'));
    await tester.pumpAndSettle();
    expect(find.text('22'), findsOneWidget); // next page to memorize
    await app.dispose(tester);
  });

  testWidgets('choosing a call-style alarm schedules it and offers a preview', (tester) async {
    final app = await pumpAthar(tester, now: now);
    expect(app.alarms.current, isEmpty);

    // The bell beside "أذكار المساء".
    await tester.ensureVisible(find.text('أذكار المساء'));
    await tester.pumpAndSettle();
    // The bell on the same line as the wird's title.
    final y = tester.getCenter(find.text('أذكار المساء')).dy;
    final bells = find.byTooltip('التنبيه');
    final bell = [for (var i = 0; i < bells.evaluate().length; i++) bells.at(i)]
        .firstWhere((b) => (tester.getCenter(b).dy - y).abs() < 30);
    await tester.tap(bell);
    await tester.pumpAndSettle();
    await tester.tap(find.text('منبّه كالاتصال'));
    await tester.pumpAndSettle();
    expect(app.alarms.permissionRequests.last, AlarmStyle.call);

    await tester.tap(find.text('جرّبه الآن'));
    await tester.pumpAndSettle();
    expect(app.alarms.previews.single.style, AlarmStyle.call);

    await tester.tapAt(const Offset(20, 40)); // close the sheet
    await tester.pumpAndSettle();
    final masa = app.alarms.current.where((a) => a.wird.id == 'adhkar-masa').toList();
    expect(masa, isNotEmpty);
    expect(masa.first.style, AlarmStyle.call);
    await app.dispose(tester);
  });

  testWidgets('answering a call-style alarm opens the wird; "done" records it', (tester) async {
    final app = await pumpAthar(tester, now: now, initialLocation: '/call/adhkar-masa');
    expect(find.text('أذكار المساء'), findsOneWidget);
    expect(find.text('أجب'), findsOneWidget);

    await tester.tap(find.text('أجب'));
    await tester.pumpAndSettle();
    expect(app.alarms.dismissed, 1); // the ringing stops on answer
    expect(find.text('حان وقت'), findsOneWidget);
    await tester.tap(find.text('أنجزته'));
    await tester.pumpAndSettle();

    expect(await app.eventTypes(tester), [WirdCompleted.kType]);
    expect(find.text('1/9'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('"later" on the call screen snoozes the alarm', (tester) async {
    final app = await pumpAthar(tester, now: now, initialLocation: '/call/adhkar-masa');
    await tester.tap(find.text('لاحقاً'));
    await tester.pumpAndSettle();
    expect(app.alarms.dismissed, 1);
    expect(app.alarms.snoozed.single.wirdId, 'adhkar-masa');
    expect(app.alarms.snoozed.single.style, AlarmStyle.call);
    expect(find.text('سيذكّرك بعد 10 دقائق'), findsOneWidget);
    await app.dispose(tester);
  });
}
