import 'package:athar/domain/events/act_event.dart';
import 'package:athar/features/mushaf/mushaf_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2026, 10, 20, 16, 0);

  void push(WidgetTester tester, String location) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(location);

  testWidgets('page 604 shows its three surahs; memorize then review it', (tester) async {
    final app = await pumpAthar(tester, now: now);
    push(tester, '/page/604');
    await tester.pumpAndSettle();

    expect(find.text('سورة الإخلاص'), findsOneWidget);
    expect(find.text('سورة الفلق'), findsOneWidget);
    expect(find.text('سورة الناس'), findsOneWidget);
    expect(find.text('٦'), findsOneWidget); // An-Nas has six ayat

    await tester.tap(find.text('حفظتها اليوم'));
    await tester.pumpAndSettle();
    expect(await app.eventTypes(tester), [PageMemorized.kType]);

    await tester.tap(find.text('جيدة'));
    await tester.pumpAndSettle();
    expect(await app.eventTypes(tester), [PageMemorized.kType, PageReviewed.kType]);
    await app.dispose(tester);
  });

  testWidgets('any page can be memorized now or recorded as known, off the plan', (tester) async {
    final app = await pumpAthar(tester, now: now);
    push(tester, '/page/300');
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظتها اليوم'));
    await tester.pumpAndSettle();
    final events = (await tester.runAsync(() => app.events()))!;
    expect([for (final e in events) if (e.payload case PageMemorized(:final page, :final stabilityDays)) (page, stabilityDays)],
        [(300, null)]);
    expect(find.text('جيدة'), findsOneWidget); // now reviewable

    push(tester, '/page/301');
    await tester.pumpAndSettle();
    await tester.tap(find.text('أحفظ هذه الصفحة من قبل'));
    await tester.pumpAndSettle();
    expect(await app.eventTypes(tester), [PageMemorized.kType, PageMemorized.kType]);
    expect(find.text('جيدة'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('the grade given shows as chosen, and another replaces it', (tester) async {
    final app = await pumpAthar(tester, now: now);
    push(tester, '/page/300');
    await tester.pumpAndSettle();
    await tester.tap(find.text('أحفظ هذه الصفحة من قبل'));
    await tester.pumpAndSettle();
    Finder chosen(String label) => find.ancestor(of: find.text(label), matching: find.byType(FilledButton));
    expect(chosen('جيدة'), findsNothing);

    await tester.tap(find.text('جيدة'));
    await tester.pumpAndSettle();
    expect(chosen('جيدة'), findsOneWidget);
    await tester.tap(find.text('متقنة'));
    await tester.pumpAndSettle();
    expect(chosen('متقنة'), findsOneWidget);
    expect(chosen('جيدة'), findsNothing);
    // Known for 10 days, then one easy review (×2.5), not good and easy stacked.
    expect(find.text('سُجّلت المراجعة. القادمة بعد 25 يوماً'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('hiding verses lets the reader test themselves', (tester) async {
    final app = await pumpAthar(tester, now: now);
    push(tester, '/page/1');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.visibility_off_rounded));
    await tester.pumpAndSettle();
    expect(find.text('المس الآية لإظهارها'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('tapping a juz number records the whole juz as known', (tester) async {
    final app = await pumpAthar(tester, now: now);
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
    expect(await app.eventTypes(tester), hasLength(23));
    expect(find.textContaining('1.1'), findsOneWidget); // 23 pages ≈ 1.1 juz
    await app.dispose(tester);
  });
}
