import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  // 4pm on a normal day: after Asr in Jerusalem regardless of the test zone.
  final now = DateTime(2026, 10, 20, 16, 0);

  testWidgets('shows the day, prayers and starter awrad', (tester) async {
    final app = await pumpAthar(tester, now: now, prefs: {'user.name': 'عبد الله'});
    expect(find.text('مساء الخير، عبد الله'), findsOneWidget);
    expect(find.text('العصر'), findsOneWidget);
    expect(find.text('أذكار الصباح'), findsOneWidget);
    expect(find.text('0/9'), findsOneWidget);
    // A new user sees today's progress; the score waits for a week.
    expect(find.text('يظهر مؤشر الثبات بعد 6 أيام.'), findsOneWidget);
    expect(find.text('ابدأ اليوم، ولو بورد صغير'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('tapping a wird records it and updates the day', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    expect(find.text('1/9'), findsOneWidget);
    expect(find.text('ثابت منذ يوم واحد'), findsOneWidget);

    final rows = (await tester.runAsync(() => app.db.select(app.db.events).get()))!;
    expect(rows.single.type, WirdCompleted.kType);
    expect(rows.single.localDate, const LocalDate(2026, 10, 20).toString());

    // Undo from the snackbar writes a compensating event.
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.text('0/9'), findsOneWidget);
    expect(await app.eventTypes(tester), hasLength(2));
    await app.dispose(tester);
  });

  testWidgets('the done toast goes away by itself', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('تراجع'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('تراجع'), findsNothing);
    await app.dispose(tester);
  });
}
