import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:athar/features/tadabbur/tadabbur_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2026, 10, 20, 16, 0);

  void push(WidgetTester tester, String location) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(location);

  Future<void> seedNotes(db) async {
    var t = now.subtract(const Duration(days: 3));
    final store = EventStore(db, deviceId: 't', clock: () => t = t.add(const Duration(hours: 1)));
    final day = LocalDate.fromDateTime(now);
    await store.append(
        const NoteWritten(noteId: 'a', surah: 94, ayahFrom: 5, ayahTo: 6, text: 'بعد كل ضيق فرج', tags: ['الصبر', 'اليقين']),
        day: day);
    await store.append(
        const NoteWritten(noteId: 'b', surah: 2, ayahFrom: 153, ayahTo: 153, text: 'الاستعانة بالصلاة', tags: ['الصبر', 'الصلاة']),
        day: day);
    await store.append(
        const NoteWritten(noteId: 'c', surah: 1, ayahFrom: 5, ayahTo: 5, text: 'إياك نستعين', tags: ['الدعاء']),
        day: day);
  }

  testWidgets('writing a reflection on a range of ayat', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await tester.tap(find.text('التدبر'));
    await tester.pumpAndSettle();
    expect(find.text('ابدأ دفتر تدبّرك'), findsOneWidget);

    push(tester, '/note/new?surah=94&ayah=5');
    await tester.pumpAndSettle();
    expect(find.text('الشرح'), findsOneWidget);
    // The verified text of the ayah is shown while writing.
    final ayah5 = loadQuran().ayah((94, 5));
    expect(find.textContaining(ayah5), findsOneWidget);

    await tester.tap(find.text('5').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('6').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'بعد كل ضيق فرج');
    await tester.enterText(find.byType(TextField).last, '#الصبر');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('الصبر'), findsOneWidget);

    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(await app.eventTypes(tester), [NoteWritten.kType]);
    expect(find.text('الشرح 5–6'), findsOneWidget);
    expect(find.text('#الصبر'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('themes filter the journal and lead to related reflections', (tester) async {
    final app = await pumpAthar(tester, now: now, seed: seedNotes);
    await tester.tap(find.text('التدبر'));
    await tester.pumpAndSettle();

    expect(find.byType(ThemesGraph), findsOneWidget);

    await tester.tap(find.text('الدعاء · 1'));
    await tester.pumpAndSettle();
    expect(find.byType(NoteCard), findsOneWidget);
    expect(find.text('الفاتحة 5'), findsOneWidget);
    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();

    // Search folds spelling: "الصلاه" finds "الصلاة".
    await tester.enterText(find.byType(TextField), 'الصلاه');
    await tester.pumpAndSettle();
    expect(find.byType(NoteCard), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('الشرح 5–6'), 200,
        scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first);
    await tester.tap(find.text('الشرح 5–6'));
    await tester.pumpAndSettle();
    expect(find.text('تدبّرات تشاركها الموضوع'), findsOneWidget);
    expect(find.text('البقرة 153'), findsWidgets);
    await app.dispose(tester);
  });

  testWidgets('editing and deleting write new events', (tester) async {
    final app = await pumpAthar(tester, now: now, seed: seedNotes);
    await tester.tap(find.text('التدبر'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('الفاتحة 5'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('تعديل التدبر'));
    await tester.pumpAndSettle();
    expect(find.text('إياك نستعين'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'لا حول ولا قوة إلا بالله');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();
    expect(find.text('لا حول ولا قوة إلا بالله'), findsOneWidget);

    await tester.tap(find.text('الفاتحة 5'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('حذف'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'حذف'));
    await tester.pumpAndSettle();
    expect(find.text('الفاتحة 5'), findsNothing);
    expect((await app.eventTypes(tester)).skip(3), [NoteEdited.kType, NoteDeleted.kType]);
    await app.dispose(tester);
  });

  testWidgets('tapping an ayah number in the mushaf starts a reflection', (tester) async {
    final app = await pumpAthar(tester, now: now, seed: seedNotes);
    push(tester, '/page/596'); // Ash-Sharh
    await tester.pumpAndSettle();

    // Ad-Duha also has a fifth ayah on this page; Ash-Sharh's comes after it.
    await tester.ensureVisible(find.text('٥').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('٥').last);
    await tester.pumpAndSettle();
    expect(find.text('تدبّر الآية 5'), findsOneWidget);
    expect(find.text('لك تدبّر واحد عليها'), findsOneWidget);

    await tester.tap(find.text('اكتب تدبّراً'));
    await tester.pumpAndSettle();
    expect(find.text('تدبّر جديد'), findsOneWidget);
    expect(find.text('الشرح'), findsOneWidget);
    await app.dispose(tester);
  });
}
