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

  testWidgets('a page off the plan can only be recorded as known', (tester) async {
    final app = await pumpAthar(tester, now: now);
    push(tester, '/page/300');
    await tester.pumpAndSettle();

    expect(find.text('حفظتها اليوم'), findsNothing);
    expect(find.textContaining('يبدأ من الصفحة 604'), findsOneWidget);
    await tester.tap(find.text('أحفظ هذه الصفحة من قبل'));
    await tester.pumpAndSettle();
    expect(await app.eventTypes(tester), [PageMemorized.kType]);
    expect(find.text('جيدة'), findsOneWidget); // now reviewable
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
