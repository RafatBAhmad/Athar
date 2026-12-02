import 'package:athar/data/alarms/alarm_service.dart';
import 'package:athar/domain/awrad/wird.dart';
import 'package:athar/domain/prayer/prayer_times.dart';
import 'package:athar/features/alarms/alarm_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // Morning, so the day's awrad are still ahead.
  final now = DateTime(2026, 12, 2, 2, 30);

  testWidgets('a Fajr call a quarter hour before the adhan is scheduled, with a warning when it cannot fill the screen',
      (tester) async {
    final app = await pumpAthar(tester, now: now);
    app.alarms.fullScreen = false;
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tapInList(find.text('منبّه الصلوات'));

    // The first card is Fajr: choose a call, then a quarter hour before.
    await tester.tap(find.text('منبّه كالاتصال').first);
    await tester.pumpAndSettle();
    expect(app.alarms.permissionRequests, contains(AlarmStyle.call));
    await tester.tap(find.text('قبل الأذان بـ15 دقيقة'));
    await tester.pumpAndSettle();

    expect(find.text('الاتصال لن يظهر فوق قفل الشاشة'), findsOneWidget);
    await tester.tap(find.text('اسمح الآن'));
    expect(app.alarms.fullScreenSettingsOpened, 1);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    final alarm = app.alarms.current.firstWhere((a) => a.wird.id == 'prayer-alarm-fajr');
    expect(alarm.style, AlarmStyle.call);
    expect(alarm.wird.title, 'صلاة الفجر');
    expect(alarm.wird.anchor, const PrayerAnchor(PrayerName.fajr, -15));
    await app.dispose(tester);
  });

  testWidgets('answering a prayer call goes to the day, not to a wird', (tester) async {
    final app = await pumpAthar(tester,
        now: now, prefs: {'prayer.alarms': const ['fajr:call:15']}, initialLocation: '/call/prayer-alarm-fajr');
    expect(find.text('صلاة الفجر'), findsOneWidget);
    await tester.tap(find.text('أجب'));
    await tester.pumpAndSettle();
    expect(find.text('ورد اليوم'), findsOneWidget);
    const payload = AlarmPayload(wirdId: 'prayer-alarm-fajr', title: '', body: '', style: AlarmStyle.notification);
    expect(routeForAlarm(payload, AlarmAction.opened), '/today');
    await app.dispose(tester);
  });

  testWidgets('a new wird is added, edited from Today, hidden and brought back', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await tester.tapInList(find.text('إدارة الأوراد'));
    await tester.tap(find.text('ورد جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'اسم الورد'), 'سورة الملك');
    await tester.tap(find.text('العشاء'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('سورة الملك'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('0/10'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('سورة الملك'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('سورة الملك'));
    await tester.pumpAndSettle();
    // Let the "saved" message go before the sheet opens under it.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('سورة الملك'));
    await tester.pumpAndSettle();
    expect(find.text('تعديل الورد'), findsOneWidget);
    await tester.ensureVisible(find.text('أخفِ الورد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أخفِ الورد'));
    await tester.pumpAndSettle();
    expect(find.text('سورة الملك'), findsNothing);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tapInList(find.text('إدارة الأوراد'));
    expect(find.text('الأوراد المخفية'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('سورة الملك'), 150,
        scrollable: find.ancestor(of: find.text('الأوراد المخفية'), matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('سورة الملك'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('سورة الملك'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'حفظ · أظهره'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ · أظهره'));
    await tester.pumpAndSettle();
    expect(find.text('الأوراد المخفية'), findsNothing);
    await app.dispose(tester);
  });
}
