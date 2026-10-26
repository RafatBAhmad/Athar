// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Athar';

  @override
  String get tabToday => 'Today';

  @override
  String get tabMushaf => 'Mushaf';

  @override
  String get tabTadabbur => 'Reflect';

  @override
  String get tabBooks => 'Books';

  @override
  String get tabInsights => 'My trace';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String nextPrayerIn(String prayer, String time) {
    return '$prayer in $time';
  }

  @override
  String get consistency => 'Consistency';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Steady for $count days',
      one: 'Steady for 1 day',
      zero: 'Start today, even with a small wird',
    );
    return '$_temp0';
  }

  @override
  String doneOfPlanned(int done, int planned) {
    return '$done of $planned awrad done today.';
  }

  @override
  String get todayAwrad => 'Today\'s awrad';

  @override
  String get memorizationPlan => 'Today\'s memorization';

  @override
  String get planNew => 'New';

  @override
  String get planNear => 'Near review';

  @override
  String get planFar => 'Far review';

  @override
  String get planEmpty => 'No memorization plan yet';

  @override
  String get planStart => 'Start from the mushaf';

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
      zero: 'none',
    );
    return '$_temp0';
  }

  @override
  String get slotBeforeFajr => 'Before Fajr';

  @override
  String slotAfter(String prayer) {
    return 'After $prayer';
  }

  @override
  String get slotDuha => 'Duha';

  @override
  String get wirdDoneToast => 'May Allah bless you';

  @override
  String get wirdUndone => 'Unmarked';

  @override
  String get undo => 'Undo';

  @override
  String get settings => 'Settings';

  @override
  String get settingsLocation => 'City';

  @override
  String get settingsMethod => 'Prayer time method';

  @override
  String get settingsMadhab => 'Asr calculation';

  @override
  String get madhabShafi => 'Majority (Shafi\'i, Maliki, Hanbali)';

  @override
  String get madhabHanafi => 'Hanafi';

  @override
  String get settingsName => 'Your name';

  @override
  String get comingSoonTitle => 'Being built';

  @override
  String get comingSoonMushaf =>
      'Live mushaf map, recitation and the review engine.';

  @override
  String get comingSoonTadabbur =>
      'Verse-linked reflection journal, theme map and cited tafsir.';

  @override
  String get comingSoonBooks => 'Reading tracking and benefit cards.';

  @override
  String get comingSoonInsights =>
      'Year map, daily rhythm, lapse recovery and the Friday review.';
}
