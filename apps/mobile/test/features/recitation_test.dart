import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:athar/features/mushaf/recitation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2026, 10, 20, 16, 0);

  void push(WidgetTester tester, String location) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(location);

  /// Pages 603 and 604, known well and due for review.
  Future<void> seed(db) async {
    final t = now.subtract(const Duration(days: 40));
    final store = EventStore(db, deviceId: 't', clock: () => t);
    for (final p in [603, 604]) {
      await store.append(PageMemorized(page: p, stabilityDays: 30), day: LocalDate.fromDateTime(t));
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('far review on Today opens a recitation of the due pages', (tester) async {
    final app = await pumpAthar(tester, now: now, seed: seed);
    await tester.ensureVisible(find.text('مراجعة بعيدة'));
    await tester.tap(find.text('مراجعة بعيدة'));
    await tester.pumpAndSettle();
    final screen = tester.widget<RecitationScreen>(find.byType(RecitationScreen));
    expect(screen.pages.toSet(), {603, 604});
    expect(find.textContaining('1 من 2'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('a page recited ayah by ayah is recorded with its weak ayat', (tester) async {
    final app = await pumpAthar(tester, now: now, seed: seed);
    push(tester, '/recite/604');
    await tester.pumpAndSettle();
    expect(find.text('التسميع'), findsOneWidget);

    // Al-Ikhlas 1: a mistake.
    await tapText(tester, 'أظهر الآية');
    await tapText(tester, 'أخطأت');
    // Al-Ikhlas 2: needed a word, so "correct" is no longer offered.
    await tapText(tester, 'كلمة');
    await tapText(tester, 'أظهر الآية');
    expect(find.text('صحيحة'), findsNothing);
    await tapText(tester, 'تردّدت');
    // The other 13 ayat: correct.
    for (var i = 0; i < 13; i++) {
      await tapText(tester, 'أظهر الآية');
      await tapText(tester, 'صحيحة');
    }
    await tester.pumpAndSettle();

    expect(find.text('انتهت الصفحة 604'), findsOneWidget);
    expect(find.text('بصعوبة'), findsOneWidget);
    expect(find.text('خطأ واحد · تردّد واحد'), findsOneWidget);
    expect((await app.eventTypes(tester)).last, PageReviewed.kType);

    await tester.tap(find.text('إنهاء'));
    await tester.pumpAndSettle();

    // Next time, the weak ayah is flagged before it is recited.
    push(tester, '/recite/604');
    await tester.pumpAndSettle();
    expect(find.text('تعثّرت في هذه الآية آخر مرة'), findsOneWidget);
    await app.dispose(tester);
  });
}
