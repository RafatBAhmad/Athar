import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2026, 10, 29, 16, 0);
  const today = LocalDate(2026, 10, 29);

  Future<TestApp> open(WidgetTester tester, {bool withHistory = true}) async {
    final app = await pumpAthar(tester, now: now, seed: !withHistory
        ? null
        : (db) async {
            final store = EventStore(db, deviceId: 't', clock: () => now);
            // 45 days: morning awrad kept, a 6-day lapse 20 days ago, Thursdays weak.
            for (var age = 44; age >= 1; age--) {
              final d = today.addDays(-age);
              if (age >= 20 && age < 26) continue;
              if (d.weekday == DateTime.thursday) continue;
              for (final id in ['adhkar-istiqaz', 'adhkar-sabah', 'quran-daily', 'duha']) {
                await store.append(WirdCompleted(wirdId: id), day: d);
              }
            }
          });
    await tester.tap(find.text('أثري').last);
    await tester.pumpAndSettle();
    return app;
  }

  testWidgets('shows the score, the lapse and notes drawn from history', (tester) async {
    final app = await open(tester);
    expect(find.text('سنتك في مربعات'), findsOneWidget);
    expect(find.text('عُدت بعد فتور'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('أقوى أوقاتك بعد الفجر'), 300);
    expect(find.textContaining('أقوى أوقاتك بعد الفجر'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('يوم الخميس'), 300);
    expect(find.textContaining('يوم الخميس'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('a new user sees how long until insights fill in', (tester) async {
    final app = await open(tester, withHistory: false);
    expect(find.textContaining('تكتمل تحليلاتك بعد أسبوع'), findsOneWidget);
    // No score on the first day: there is nothing yet to judge.
    expect(find.text('—'), findsOneWidget);
    expect(find.text('ثبات متوسط'), findsNothing);
    expect(find.text('بداية الطريق'), findsNothing);
    await app.dispose(tester);
  });

  testWidgets('the Friday review saves an intention as an event', (tester) async {
    final app = await open(tester);
    await tester.tap(find.byIcon(Icons.event_available_rounded));
    await tester.pumpAndSettle();
    expect(find.text('محاسبة الجمعة'), findsOneWidget);
    await tester.tap(find.text('قيام ثلاث ليالٍ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احفظ النية'));
    await tester.pumpAndSettle();
    expect((await app.eventTypes(tester)).where((t) => t == IntentionSet.kType), hasLength(1));
    await app.dispose(tester);
  });
}
