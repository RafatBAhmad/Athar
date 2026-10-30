import 'package:athar/data/location/location_service.dart';
import 'package:athar/features/location/place_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  final now = DateTime(2026, 11, 2, 2, 30);

  Future<void> openPicker(WidgetTester tester) async {
    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المدينة'));
    await tester.pumpAndSettle();
    expect(find.byType(PlacePickerScreen), findsOneWidget);
  }

  testWidgets('Biddya is under Salfit governorate', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openPicker(tester);
    await tester.tap(find.text('فلسطين'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('محافظة سلفيت'), 100,
        scrollable: find.descendant(of: find.byType(PlacePickerScreen), matching: find.byType(Scrollable)).last);
    await tester.tap(find.text('محافظة سلفيت'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بديا'));
    await tester.pumpAndSettle();
    expect(find.text('بديا · سلفيت'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('searching finds a village without its harakat or hamza', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openPicker(tester);
    await tester.enterText(find.byType(TextField), 'اذنا');
    await tester.pumpAndSettle();
    expect(find.text('إذنا'), findsOneWidget);
    expect(find.text('الخليل · فلسطين'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('the phone position is used and named after the nearest place', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openPicker(tester);
    app.location.position = (lat: 32.1140, lon: 35.0560); // a few hundred metres from Biddya's point
    await tester.tap(find.text('حدّد موقعي تلقائياً'));
    await tester.pumpAndSettle();
    expect(find.text('موقعي الحالي · قرب بديا'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('a refused location explains itself and stays in the picker', (tester) async {
    final app = await pumpAthar(tester, now: now);
    await openPicker(tester);
    app.location.failure = LocationFailure.serviceOff;
    await tester.tap(find.text('حدّد موقعي تلقائياً'));
    await tester.pumpAndSettle();
    expect(find.textContaining('خدمة الموقع مطفأة'), findsOneWidget);
    expect(find.byType(PlacePickerScreen), findsOneWidget);
    await app.dispose(tester);
  });
}
