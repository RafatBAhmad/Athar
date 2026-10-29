import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2026, 10, 20, 16, 0);

  Future<void> seedBook(db) async {
    var t = now.subtract(const Duration(days: 3));
    final store = EventStore(db, deviceId: 't', clock: () => t = t.add(const Duration(minutes: 1)));
    final day = LocalDate.fromDateTime(t);
    await store.append(const BookAdded(bookId: 'b1', title: 'كتاب التجربة', author: 'مؤلف', totalPages: 120), day: day);
    await store.append(const ReadingLogged(bookId: 'b1', pages: 30), day: day);
    await store.append(
        const BenefitAdded(benefitId: 'f1', bookId: 'b1', text: 'جواب الفائدة', question: 'سؤال الفائدة', page: 12),
        day: day);
  }

  testWidgets('adding a book and logging pages completes the reading wird', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await tester.tap(find.text('الكتب'));
    await tester.pumpAndSettle();
    expect(find.text('رفّك فارغ'), findsOneWidget);

    await tester.tap(find.text('أضف كتاباً'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'عنوان الكتاب'), 'كتاب جديد');
    await tester.enterText(find.widgetWithText(TextField, 'عدد الصفحات'), '120');
    await tester.pump(); // let the save button enable
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('0 من 120 صفحة'), findsOneWidget);

    await tester.tap(find.text('كتاب جديد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+10'));
    await tester.pumpAndSettle();
    expect(find.text('10 من 120 صفحة'), findsWidgets);
    expect(await app.eventTypes(tester), [BookAdded.kType, ReadingLogged.kType, WirdCompleted.kType]);

    // Logging again the same day does not complete the wird twice.
    await tester.tap(find.text('+5'));
    await tester.pumpAndSettle();
    expect((await app.eventTypes(tester)).where((t) => t == WirdCompleted.kType), hasLength(1));
    await app.dispose(tester);
  });

  testWidgets('a benefit comes back for review and is graded', (tester) async {
    final app = await pumpAthar(tester, now: now, seed: seedBook);
    await tester.tap(find.text('الكتب'));
    await tester.pumpAndSettle();
    expect(find.text('30 من 120 صفحة'), findsOneWidget);

    await tester.tap(find.text('فائدة واحدة للمراجعة'));
    await tester.pumpAndSettle();
    expect(find.text('سؤال الفائدة'), findsOneWidget);
    expect(find.text('جواب الفائدة'), findsNothing);

    await tester.tap(find.text('أظهر الفائدة'));
    await tester.pumpAndSettle();
    expect(find.text('جواب الفائدة'), findsOneWidget);
    await tester.tap(find.text('تذكّرتها'));
    await tester.pumpAndSettle();
    expect(find.text('راجعت كل فوائد اليوم'), findsOneWidget);
    expect((await app.eventTypes(tester)).last, BenefitReviewed.kType);
    await app.dispose(tester);
  });

  testWidgets('a benefit is added from the book sheet', (tester) async {
    final app = await pumpAthar(tester, now: now, seed: seedBook);
    await tester.tap(find.text('الكتب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('كتاب التجربة'));
    await tester.pumpAndSettle();
    expect(find.text('جواب الفائدة'), findsOneWidget);

    await tester.tap(find.text('فائدة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'الفائدة'), 'فائدة ثانية');
    await tester.pump(); // let the save button enable
    await tester.tap(find.widgetWithText(FilledButton, 'حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('فائدة ثانية'), findsOneWidget);
    expect((await app.eventTypes(tester)).last, BenefitAdded.kType);
    await app.dispose(tester);
  });
}
