// Store screenshots: real screens with the bundled fonts and seeded data,
// each in a captioned frame at 1290×2796 (App Store 6.7", also fine for Play).
//
//   cd apps/mobile && TZ=Asia/Jerusalem flutter test store/screenshots_test.dart --update-goldens
//
// Kept outside test/ so the normal test run skips it.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:athar/core/theme/app_theme.dart';
import 'package:athar/data/db/app_database.dart';
import 'package:athar/data/repositories/event_store.dart';
import 'package:athar/domain/adhkar/adhkar.dart';
import 'package:athar/domain/adhkar/tasbih.dart';
import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../test/helpers.dart';

Future<void> _font(String family, String path) async {
  final loader = FontLoader(family)..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await loader.load();
}

/// The screen in a rounded device frame under a caption, on the night sky.
Widget Function(Widget) _framed(String title, String line) =>
    (app) => Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0B0F1E), Color(0xFF1B2350), Color(0xFF6E4636)],
            stops: [0, 0.62, 1],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 92),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'ReemKufi',
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: Color(0xFFFFD98A),
                height: 1.2,
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: Text(
                line,
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: 'ReadexPro', fontSize: 19, color: Color(0xFFD9DBEC), height: 1.5),
              ),
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(26, 0, 26, 0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(44)),
                    border: Border.all(color: const Color(0xFF3A4374), width: 7),
                  ),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(37)),
                    // The app inside sees a phone-sized screen with a status bar inset.
                    child: LayoutBuilder(
                      builder: (context, c) => MediaQuery(
                        data: MediaQuery.of(
                          context,
                        ).copyWith(size: c.biggest, padding: const EdgeInsets.only(top: 30), viewPadding: const EdgeInsets.only(top: 30)),
                        child: app,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

/// Forty days of a steady but human record, today's first awrad done,
/// Juz 'Amma memorized and some tasbih.
Future<void> _history(AppDatabase db, DateTime now) async {
  final store = EventStore(db, deviceId: 'shots', clock: () => now);
  final today = LocalDate.fromDateTime(now);
  final rnd = math.Random(7);
  const daily = ['adhkar-sabah', 'quran-daily', 'adhkar-masa', 'duha', 'review-near', 'adhkar-nawm', 'reading', 'qiyam', 'adhkar-istiqaz'];
  for (var age = 40; age >= 1; age--) {
    final d = today.addDays(-age);
    for (final id in daily) {
      if (rnd.nextDouble() < (id == 'qiyam' ? 0.45 : 0.82)) await store.append(WirdCompleted(wirdId: id), day: d);
    }
    if (rnd.nextDouble() < 0.6) {
      await store.append(DhikrSessionCompleted(setId: tasbihSetId(TasbihPhrase.subhanallah), count: 100), day: d);
    }
  }
  for (final id in ['adhkar-istiqaz', 'adhkar-sabah']) {
    await store.append(WirdCompleted(wirdId: id), day: today);
  }
  for (var p = 582; p <= 604; p++) {
    await store.append(
      PageMemorized(page: p, stabilityDays: 20 + (p % 7) * 6.0),
      day: today.addDays(-60),
    );
  }
  for (var p = 562; p <= 571; p++) {
    await store.append(PageMemorized(page: p, repetitions: 20), day: today.addDays(-(p - 560)));
    await store.append(
      PageReviewed(page: p, grade: p.isEven ? ReviewGrade.good : ReviewGrade.easy),
      day: today.addDays(-1),
    );
  }
}

/// The real adhkar, as the server publishes them.
FakeRemoteApi _server() {
  final s = FakeRemoteApi();
  s.collections
    ..clear()
    ..addAll(const [
      AdhkarCollection(id: 'sabah', title: 'أذكار الصباح', sort: 1),
      AdhkarCollection(id: 'masa', title: 'أذكار المساء', sort: 2),
      AdhkarCollection(id: 'prayer', title: 'الأذكار بعد السلام من الصلاة', sort: 3),
      AdhkarCollection(id: 'sleep', title: 'أذكار النوم', sort: 4),
      AdhkarCollection(id: 'wake', title: 'أذكار الاستيقاظ من النوم', sort: 5),
    ]);
  for (final f in Directory('../api/content/adhkar').listSync().whereType<File>()) {
    if (!f.path.endsWith('.json') || f.path.endsWith('.src.json')) continue;
    final doc = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
    for (final (i, it) in (doc['items']! as List).cast<Map<String, Object?>>().indexed) {
      s.items[it['id']! as String] = Dhikr(
        id: it['id']! as String,
        collection: doc['collection']! as String,
        text: it['text']! as String,
        source: it['source']! as String,
        repeat: it['repeat']! as int,
        note: it['note']! as String,
        sort: i,
      );
    }
  }
  return s;
}

void main() {
  // A Wednesday morning in Jerusalem, after the morning adhkar.
  final now = DateTime(2026, 12, 2, 7, 40);
  setUpAll(() async {
    await _font('ReadexPro', 'assets/fonts/ReadexPro.ttf');
    await _font('ReemKufi', 'assets/fonts/ReemKufi.ttf');
    await _font('AmiriQuran', 'assets/fonts/AmiriQuran-Regular.ttf');
    await _font('MaterialIcons', '/opt/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  });

  final shots = <(String file, String title, String line, String? route)>[
    ('01-today', 'وردٌ صغير كل يوم', 'أورادك مرتّبة حول أوقات الصلاة في مدينتك', null),
    ('02-adhkar', 'الأذكار بعدّادها ومصادرها', 'الصباح والمساء وبعد الصلاة والنوم والاستيقاظ', '/adhkar/sabah'),
    ('03-call', 'منبّه يرنّ كالاتصال', 'للأوراد وللصلوات ولأي ساعة تختارها', '/call/adhkar-sabah'),
    ('04-mushaf', 'حفظك يتوهّج صفحةً صفحة', 'خطة حفظ ومراجعة تُجدول قبل أن تنسى', '/mushaf'),
    ('05-insights', 'ثباتك، لا كثرة عملك', 'سنتك في مربعات، وإيقاع يومك، وملاحظات عنك', '/insights'),
    ('06-tasbih', 'مسبحة تُحسب في يومك', 'ومنبّه ومؤقت للتمارين', '/tasbih'),
    ('07-hijri', 'التقويم الهجري', 'المناسبة القادمة، والأيام البيض', '/hijri'),
    ('08-library', 'كل الأذكار في مكان واحد', 'ومفضلتك منها، تقرؤها متى شئت', '/adhkar'),
  ];

  // 1290×2796 (6.7"/6.9", also Play) and 1206×2622 (6.3", App Store's medium display slot).
  for (final (size, dir) in const [(Size(1290, 2796), 'screenshots'), (Size(1206, 2622), 'screenshots/iphone-6.3')]) {
    for (final (file, title, line, route) in shots) {
      testWidgets('$dir/$file', (tester) async {
        final app = await pumpAthar(
          tester,
          now: now,
          server: _server(),
          prefs: {
            'ui.theme': 'dark',
            'user.name': 'عبد الله',
            'adhkar.favorites': const ['sabah-02', 'sabah-21'],
          },
          seed: (db) => _history(db, now),
          physicalSize: size,
          frame: _framed(title, line),
        );
        if (route != null) {
          GoRouter.of(tester.element(find.byType(Scaffold).first)).go(route);
          for (var i = 0; i < 8; i++) {
            await tester.pump(const Duration(milliseconds: 250));
          }
        }
        if (file == '02-adhkar') {
          // Past the opening praise, to Ayat al-Kursi.
          await tester.tap(find.byTooltip('التالي'));
          await tester.pump(const Duration(milliseconds: 400));
        }
        if (file == '06-tasbih') {
          for (var i = 0; i < 27; i++) {
            await tester.tap(find.bySemanticsLabel('عدد التسبيح'));
            await tester.pump(const Duration(milliseconds: 30));
          }
        }
        await expectLater(find.byType(Directionality).first, matchesGoldenFile('$dir/$file.png'));
        // Leave the screen and let what it saves on leaving (the tasbih's
        // count) reach the database before it closes.
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/today');
        await tester.pump(const Duration(milliseconds: 300));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pump();
        await app.dispose(tester);
      });
    }
  }

  // Google Play's feature graphic, 1024×500, and the App Store's product page
  // header, 3840×1646, drawn at the same layout scaled up.
  for (final (size, ratio, file) in const [
    (Size(1024, 500), 1.0, 'screenshots/feature-graphic.png'),
    (Size(3840, 1646), 3.75, 'screenshots/app-store-header.png'),
  ]) {
    testWidgets(file, (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = ratio;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0B0F1E), Color(0xFF1B2350), Color(0xFF7A4A3A)],
                stops: [0, 0.6, 1],
              ),
            ),
            child: Stack(
              children: [
                // First light on the horizon.
                Positioned(
                  left: -160,
                  right: -160,
                  bottom: -420,
                  height: 640,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Palette.dark.glow.withValues(alpha: 0.55), Palette.dark.dawn.withValues(alpha: 0.18), Colors.transparent],
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'أثر',
                        style: TextStyle(
                          fontFamily: 'ReemKufi',
                          fontSize: 150,
                          fontWeight: FontWeight.w700,
                          color: Palette.dark.glow,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'وردٌ صغير كل يوم، يصنع أثراً كبيراً',
                        style: TextStyle(fontFamily: 'ReadexPro', fontSize: 34, color: Color(0xFFECEAF4)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await expectLater(find.byType(Directionality).first, matchesGoldenFile(file));
    });
  }
}
