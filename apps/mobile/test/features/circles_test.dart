import 'package:athar/data/db/app_database.dart';
import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2026, 12, 2, 2, 30);

  Future<void> signIn(WidgetTester tester, TestApp app, String email) async {
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    app.google.email = email;
    await tester.tapInList(find.text('سجّل الدخول بحساب Google'));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  Future<void> shelfWithBook(AppDatabase db) => EventStore(db, deviceId: 't', clock: () => now).append(
      const BookAdded(bookId: 'riyad', title: 'رياض الصالحين', totalPages: 400), day: const LocalDate(2026, 12, 1));

  testWidgets('a leader shares a circle; a member joins with the code and their reading shows', (tester) async {
    final server = FakeRemoteApi();

    // The leader creates a circle from a book on the shelf.
    var app = await pumpAthar(tester, now: now, server: server, prefs: {'user.name': 'أبو عمر'}, seed: shelfWithBook);
    await signIn(tester, app, 'leader@gmail.com');
    await tester.tap(find.text('الكتب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رياض الصالحين'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أنشئ حلقة قراءة لهذا الكتاب'));
    await tester.pumpAndSettle();
    expect(find.text('حلقة رياض الصالحين'), findsOneWidget); // suggested name
    await tester.tap(find.widgetWithText(FilledButton, 'أنشئ'));
    await tester.pumpAndSettle();
    final code = server.circleStore.values.single.code;
    expect(find.text(code), findsOneWidget);
    expect(find.text('أبو عمر (أنت)'), findsOneWidget);
    await app.dispose(tester);

    // Another phone joins with the code; the book appears on its shelf.
    app = await pumpAthar(tester, now: now, server: server, prefs: {'user.name': 'سارة'});
    await signIn(tester, app, 'member@gmail.com');
    await tester.tap(find.text('الكتب'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('حلقات القراءة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('انضم بكود'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'كود الحلقة'), code.toLowerCase());
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'انضم'));
    await tester.pumpAndSettle();
    expect(find.text('أبو عمر'), findsOneWidget);
    expect(find.text('سارة (أنت)'), findsOneWidget);

    // Logging reading on the shelf moves the member along in the circle.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رياض الصالحين'));
    await tester.pumpAndSettle();
    expect(find.text('افتح حلقة هذا الكتاب'), findsOneWidget);
    await tester.tap(find.text('+20'));
    await tester.pumpAndSettle();
    final circle = server.circleStore.values.single;
    expect(circle.members.values.map((m) => m.$2), containsAll([0, 20]));
    await app.dispose(tester);
  });

  testWidgets('an invitation link opens the join window with its code filled in', (tester) async {
    final server = FakeRemoteApi();
    final (leader, _) = await server.signInWithGoogle('leader@gmail.com');
    final c = await server.createCircle(leader,
        name: 'حلقة الفجر', bookTitle: 'رياض الصالحين', bookAuthor: '', totalPages: 400, displayName: 'أبو عمر');
    final app = await pumpAthar(tester, now: now, server: server, prefs: {'user.name': 'سارة'});
    await signIn(tester, app, 'member@gmail.com');

    // As when the phone opens https://<server>/c/<code>.
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/c/${c.code.toLowerCase()}');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextField, c.code), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'انضم'));
    await tester.pumpAndSettle();
    expect(find.text('سارة (أنت)'), findsOneWidget);
    expect(find.text('أبو عمر'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('without signing in, circles ask the user to sign in', (tester) async {
    final app = await pumpAthar(tester, now: now, server: FakeRemoteApi());
    await tester.tap(find.text('الكتب'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('حلقات القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('سجّل الدخول من الإعدادات لتنشئ حلقة أو تنضم إليها.'), findsOneWidget);
    expect(find.text('انضم بكود'), findsNothing);
    await app.dispose(tester);
  });
}
