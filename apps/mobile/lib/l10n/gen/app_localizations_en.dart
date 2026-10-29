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

  @override
  String get mushafTitle => 'Mushaf map';

  @override
  String get mushafSubtitle => '604 pages · one row per juz';

  @override
  String get statMemorized => 'Memorized';

  @override
  String get statJuz => 'juz';

  @override
  String get statDue => 'Due for review';

  @override
  String get statPage => 'pages';

  @override
  String get statNext => 'Next to memorize';

  @override
  String get legendStrong => 'Strong';

  @override
  String get legendFading => 'Fading';

  @override
  String get legendNotYet => 'Not yet';

  @override
  String get mapHint =>
      'Tap a page for details, or a juz number to record it whole.';

  @override
  String pageLabel(int page) {
    return 'Page $page';
  }

  @override
  String juzLabel(int juz) {
    return 'Juz $juz';
  }

  @override
  String pageAndJuz(int page, int juz) {
    return 'Page $page · Juz $juz';
  }

  @override
  String get strength => 'Strength';

  @override
  String get lastReview => 'Last review';

  @override
  String get nextReview => 'Next review';

  @override
  String get reviewsCount => 'Reviews';

  @override
  String get dueNow => 'now';

  @override
  String get today => 'today';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'in $count days',
      one: 'tomorrow',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get notMemorized => 'Not memorized yet.';

  @override
  String get openPage => 'Open page';

  @override
  String get markMemorized => 'I memorized it today';

  @override
  String get startPlanHere => 'Start my plan here';

  @override
  String recordJuzTitle(int juz) {
    return 'Do you already know Juz $juz?';
  }

  @override
  String get recordJuzBody =>
      'Record it so it is scheduled for review instead of new memorization. How firm is it?';

  @override
  String get strengthStrong => 'Very firm';

  @override
  String get strengthMedium => 'Medium';

  @override
  String get strengthWeak => 'Needs review';

  @override
  String recordedJuz(int juz) {
    return 'Juz $juz recorded';
  }

  @override
  String get howWasReview => 'How did the review go?';

  @override
  String get gradeAgain => 'Forgot';

  @override
  String get gradeHard => 'Hard';

  @override
  String get gradeGood => 'Good';

  @override
  String get gradeEasy => 'Perfect';

  @override
  String reviewLogged(String when) {
    return 'Review saved. Next $when';
  }

  @override
  String get memorizedLogged => 'Added to your memorization';

  @override
  String get hideText => 'Hide verses';

  @override
  String get showText => 'Show verses';

  @override
  String get tapToReveal => 'Tap a verse to reveal it';

  @override
  String get logReview => 'Log review';

  @override
  String get loadingQuran => 'Loading the mushaf';

  @override
  String get planSettings => 'Memorization plan';

  @override
  String get planDirection => 'Direction';

  @override
  String get dirBackward => 'From An-Nas to Al-Fatiha';

  @override
  String get dirForward => 'From Al-Fatiha to An-Nas';

  @override
  String get planPerDay => 'New pages per day';

  @override
  String planNextPage(int page) {
    return 'Next page: $page';
  }

  @override
  String get aboutSources => 'Quran text source';

  @override
  String get tanzilCredit =>
      'Quran text from the Tanzil Project (tanzil.net), Uthmani script v1.1, used verbatim without modification.';

  @override
  String get close => 'Close';
}
