import 'package:athar/domain/events/act_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2026, 11, 2, 2, 30);

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
  }

  testWidgets('a backup saved on one phone restores on a new one', (tester) async {
    // Old phone: finish a wird, then save a backup.
    var app = await pumpAthar(tester, now: now);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    await openSettings(tester);
    expect(find.textContaining('لم تحفظ نسخة بعد'), findsOneWidget);
    await tester.tap(find.text('احفظ نسخة احتياطية'));
    await tester.pumpAndSettle();
    expect(app.files.saved.single.$1, 'athar-backup-2026-11-02.json');
    expect(find.text('آخر نسخة: اليوم'), findsOneWidget);
    final file = app.files.saved.single.$2;
    final eventsBefore = await app.eventTypes(tester);
    expect(eventsBefore, contains(WirdCompleted.kType));
    await app.dispose(tester);

    // New phone: restore from the welcome screen and land on Today.
    app = await pumpAthar(tester, now: now, onboarded: false);
    app.files.toPick = file;
    await tester.tap(find.text('لديّ نسخة احتياطية'));
    await tester.pumpAndSettle();
    expect(find.text('استعادة هذه النسخة؟'), findsOneWidget);
    await tester.tap(find.text('استعد'));
    await tester.pumpAndSettle();
    expect(await app.eventTypes(tester), eventsBefore);
    expect(find.text('1/7'), findsOneWidget); // the restored wird is done today
    await app.dispose(tester);
  });

  testWidgets('a file that is not a backup is refused', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openSettings(tester);
    app.files.toPick = '{"hello": "world"}';
    await tester.tap(find.text('استعد من نسخة'));
    await tester.pumpAndSettle();
    expect(find.text('هذا الملف ليس نسخة احتياطية من أثر، أو أنه تالف'), findsOneWidget);
    expect(await app.eventTypes(tester), isEmpty);
    await app.dispose(tester);
  });
}
