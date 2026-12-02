import 'package:athar/domain/events/act_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // Morning, so the day's awrad are still ahead.
  final now = DateTime(2026, 12, 2, 2, 30);
  const me = 'rafat.b.ahmad@gmail.com';

  Future<void> signIn(WidgetTester tester, TestApp app) async {
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    app.google.email = me;
    await tester.tap(find.text('سجّل الدخول بحساب Google'));
    await tester.pumpAndSettle();
  }

  testWidgets('a wird done on one phone shows on the other after signing in', (tester) async {
    final server = FakeRemoteApi();

    // Phone A: done before ever signing in, then signs in.
    var app = await pumpAthar(tester, now: now, server: server);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    await signIn(tester, app);
    expect(find.text('آخر مزامنة: اليوم'), findsOneWidget);
    expect(server.events[me]!.map((e) => e['type']), [WirdCompleted.kType]);
    await app.dispose(tester);

    // Phone B: a fresh install signs in and finds it.
    app = await pumpAthar(tester, now: now, server: server);
    expect(find.text('0/9'), findsOneWidget);
    await signIn(tester, app);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('1/9'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('a change while signed in is synced a few seconds later', (tester) async {
    final server = FakeRemoteApi();
    final app = await pumpAthar(tester, now: now, server: server);
    await signIn(tester, app);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    expect(server.events[me] ?? const [], isEmpty);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(server.events[me]!.single['type'], WirdCompleted.kType);
    await app.dispose(tester);
  });

  testWidgets('deleting the account clears the server and keeps the phone', (tester) async {
    final server = FakeRemoteApi();
    final app = await pumpAthar(tester, now: now, server: server);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    await signIn(tester, app);
    expect(server.events[me], isNotEmpty);

    await tester.scrollUntilVisible(find.text('حذف الحساب'), 100,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('حذف الحساب'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف الحساب'));
    await tester.pumpAndSettle();

    expect(server.events[me], isNull);
    expect(find.text('سجّل الدخول بحساب Google'), findsOneWidget);
    expect(await app.eventTypes(tester), [WirdCompleted.kType]);
    await app.dispose(tester);
  });
}
