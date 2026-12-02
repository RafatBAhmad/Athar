import 'package:athar/domain/adhkar/adhkar.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // Morning, so the day's awrad are still ahead.
  final now = DateTime(2026, 11, 2, 2, 30);

  // Placeholder text: real adhkar are entered by the content editor from their sources.
  FakeRemoteApi serverWithSabah() => FakeRemoteApi()
    ..items['d1'] = const Dhikr(id: 'd1', collection: 'sabah', text: 'نص تجريبي أول', source: 'مصدر تجريبي', repeat: 3)
    ..items['d2'] = const Dhikr(id: 'd2', collection: 'sabah', text: 'نص تجريبي ثانٍ', source: 'مصدر تجريبي', sort: 1);

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
  }

  testWidgets('builds without a server show no account section', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openSettings(tester);
    expect(find.text('سجّل الدخول بحساب Google'), findsNothing);
    await app.dispose(tester);
  });

  testWidgets('the content tools appear for the developer account only', (tester) async {
    final app = await pumpAthar(tester, now: now, server: FakeRemoteApi());
    await openSettings(tester);

    app.google.email = 'someone@gmail.com';
    await tester.tap(find.text('سجّل الدخول بحساب Google'));
    await tester.pumpAndSettle();
    expect(find.text('someone@gmail.com'), findsOneWidget);
    expect(find.text('إدارة الأذكار'), findsNothing);

    await tester.tap(find.text('خروج'));
    await tester.pumpAndSettle();
    app.google.email = 'rafat.b.ahmad@gmail.com';
    await tester.tap(find.text('سجّل الدخول بحساب Google'));
    await tester.pumpAndSettle();
    expect(find.text('إدارة الأذكار'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('on iPhone, Sign in with Apple is offered first', (tester) async {
    final app = await pumpAthar(tester, now: now, server: FakeRemoteApi(), iPhone: true);
    await openSettings(tester);
    expect(find.text('سجّل الدخول بـApple'), findsOneWidget);
    app.apple!.email = 'rafat.b.ahmad@gmail.com';
    await tester.tap(find.text('سجّل الدخول بـApple'));
    await tester.pumpAndSettle();
    expect(find.text('إدارة الأذكار'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('on Android only Google is offered', (tester) async {
    final app = await pumpAthar(tester, now: now, server: FakeRemoteApi());
    await openSettings(tester);
    expect(find.text('سجّل الدخول بـApple'), findsNothing);
    expect(find.text('سجّل الدخول بحساب Google'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('the developer adds a dhikr from the app and it is saved on the server', (tester) async {
    final server = FakeRemoteApi();
    final app = await pumpAthar(tester, now: now, server: server);
    await openSettings(tester);
    app.google.email = 'rafat.b.ahmad@gmail.com';
    await tester.tap(find.text('سجّل الدخول بحساب Google'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إدارة الأذكار'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    expect(find.text('لا أذكار في هذه المجموعة بعد'), findsOneWidget);

    await tester.tap(find.text('ذكر جديد'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'نص الذكر'), 'نص تجريبي');
    await tester.enterText(find.widgetWithText(TextField, 'عدد المرات'), '3');
    await tester.pump();
    // No source yet: saving is not allowed.
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'حفظ')).onPressed, isNull);
    await tester.enterText(find.widgetWithText(TextField, 'المصدر (إلزامي)'), 'مصدر تجريبي');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();

    expect(server.items.values.single.text, 'نص تجريبي');
    expect(server.items.values.single.repeat, 3);
    expect(server.items.values.single.source, 'مصدر تجريبي');
    expect(find.text('نص تجريبي'), findsOneWidget); // listed in the collection
    await app.dispose(tester);
  });

  testWidgets('the morning adhkar open with a counter and complete the wird', (tester) async {
    final app = await pumpAthar(tester, now: now, server: serverWithSabah());
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();

    expect(find.text('نص تجريبي أول'), findsOneWidget);
    expect(find.text('مصدر تجريبي'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('نص تجريبي أول').evaluate().isEmpty ? find.text('نص تجريبي ثانٍ') : find.text('نص تجريبي أول'));
      await tester.pump();
    }
    expect(find.text('نص تجريبي ثانٍ'), findsOneWidget);
    await tester.tap(find.text('نص تجريبي ثانٍ'));
    await tester.pumpAndSettle();

    expect(find.text('تقبّل الله'), findsOneWidget);
    expect(await app.eventTypes(tester), [DhikrSessionCompleted.kType, WirdCompleted.kType]);
    await tester.tap(find.text('عودة إلى اليوم'));
    await tester.pumpAndSettle();
    expect(find.text('1/8'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('answering the morning alarm opens the adhkar', (tester) async {
    final app = await pumpAthar(tester, now: now, server: serverWithSabah(), initialLocation: '/call/adhkar-sabah');
    await tester.tap(find.text('أجب'));
    await tester.pumpAndSettle();
    expect(find.text('نص تجريبي أول'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('the circle still ticks an adhkar wird without opening it', (tester) async {
    final app = await pumpAthar(tester, now: now, server: serverWithSabah());
    final row = find.ancestor(of: find.text('أذكار الصباح'), matching: find.byType(Row)).first;
    await tester.tap(find.descendant(of: row, matching: find.byType(AnimatedContainer)).first);
    await tester.pumpAndSettle();
    expect(await app.eventTypes(tester), [WirdCompleted.kType]);
    expect(find.text('نص تجريبي أول'), findsNothing);
    await app.dispose(tester);
  });
}
