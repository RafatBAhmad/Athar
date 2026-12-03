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

  @override
  String get insightsTitle => 'My trace';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get scoreStrong => 'Strong consistency';

  @override
  String get scoreMedium => 'Moderate consistency';

  @override
  String get scoreStarting => 'Getting started';

  @override
  String get scoreMeaning => 'Measures regularity, not volume.';

  @override
  String trendUp(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0 above last month.';
  }

  @override
  String trendDown(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return '$_temp0 below last month.';
  }

  @override
  String get trendSame => 'Same as last month.';

  @override
  String get yearTitle => 'Your year in squares';

  @override
  String get yearSubtitle => 'One square per day';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String notEnoughData(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Insights fill in after a week of use. $_temp0 to go.';
  }

  @override
  String get lapseOngoingTitle => 'Come back with a small step';

  @override
  String lapseOngoingBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'You\'ve been away $_temp0. What matters is returning. A small plan:';
  }

  @override
  String get lapseRecoveredTitle => 'You came back';

  @override
  String lapseRecoveredBody(int days, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'You were away $_temp0 ($from – $to), then returned. Alhamdulillah.';
  }

  @override
  String reentryStep1(String wird) {
    return 'Days 1–3: $wird only';
  }

  @override
  String reentryStep2(String wird) {
    return 'Days 4–7: add $wird';
  }

  @override
  String get reentryStep3 => 'Week 2: back to your full wird';

  @override
  String get reentryStart => 'Start now';

  @override
  String get rhythmTitle => 'Your daily rhythm';

  @override
  String get rhythmSubtitle => 'Share kept in each part of the day';

  @override
  String get windowAfterFajr => 'After Fajr';

  @override
  String get windowDuha => 'Duha';

  @override
  String get windowAfterDhuhr => 'After Dhuhr';

  @override
  String get windowAfterAsr => 'After Asr';

  @override
  String get windowAfterMaghrib => 'After Maghrib';

  @override
  String get windowAfterIsha => 'After Isha';

  @override
  String get windowSuhoor => 'Before dawn';

  @override
  String get notesTitle => 'Notes about you';

  @override
  String noteBestWindow(String window, int percent) {
    return 'Your strongest time is $window ($percent%).';
  }

  @override
  String noteWeakWindow(String window) {
    return 'Your weakest time is $window. Try moving a wird to a stronger time.';
  }

  @override
  String noteWeakDay(String day) {
    return 'You slip on ${day}s. Make that day\'s wird lighter?';
  }

  @override
  String noteRamadan(int percent, String wird) {
    return '$percent% of your Ramadan level stayed with you. Kept best: $wird.';
  }

  @override
  String noteBestStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Longest streak: $_temp0.';
  }

  @override
  String get noNotesYet => 'Notes appear after a few weeks of use.';

  @override
  String get fridayTitle => 'Friday review';

  @override
  String get fridaySubtitle => 'A calm look at your week';

  @override
  String get fridayAwrad => 'Awrad kept';

  @override
  String get fridayMemorized => 'New pages';

  @override
  String get fridayReviewed => 'Reviews';

  @override
  String get fridayMissed => 'Missed most';

  @override
  String get fridayLastIntention => 'Your last intention';

  @override
  String get fridayIntention => 'Intention for next week';

  @override
  String get fridayIntentionHint => 'Write your intention';

  @override
  String get fridaySave => 'Save intention';

  @override
  String get fridaySaved => 'Intention saved. May Allah help you keep it';

  @override
  String get intention1 => 'Night prayer three nights';

  @override
  String get intention2 => 'Two new pages';

  @override
  String get intention3 => 'Morning and evening adhkar daily';

  @override
  String get intention4 => 'Charity on Monday';

  @override
  String ofCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String timesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return '$_temp0';
  }

  @override
  String get alarmTitle => 'Reminder';

  @override
  String get alarmNone => 'No reminder';

  @override
  String get alarmNotification => 'Notification';

  @override
  String get alarmNotificationHint =>
      'A normal notification at the wird\'s time';

  @override
  String get alarmCall => 'Call-style alarm';

  @override
  String get alarmCallHint =>
      'Rings full screen even when locked; answering opens the wird';

  @override
  String get alarmPreview => 'Try it now';

  @override
  String get alarmPreviewSent =>
      'Arriving in 5 seconds. Lock the screen to see it';

  @override
  String get alarmDenied =>
      'Notifications are off. Enable them in the phone\'s settings';

  @override
  String alarmBody(String title) {
    return 'Time for $title';
  }

  @override
  String get callKicker => 'Athar · wird alarm';

  @override
  String get callAnswer => 'Answer';

  @override
  String get callLater => 'Later';

  @override
  String get callSnoozed => 'Reminding you in 10 minutes';

  @override
  String get focusKicker => 'Time for';

  @override
  String get focusDone => 'Done';

  @override
  String get focusOpenReview => 'Open the review page';

  @override
  String get focusOpenMushaf => 'Open the mushaf';

  @override
  String get focusBack => 'Not now';

  @override
  String get welcomeTagline => 'A small wird every day leaves a great trace.';

  @override
  String get welcomePoint1 =>
      'Awrad tied to prayer times, moving with them all year';

  @override
  String get welcomePoint2 =>
      'A live map of your memorization that shows what needs review';

  @override
  String get welcomePoint3 =>
      'Insights that measure consistency and help you return after a lapse';

  @override
  String get welcomeStart => 'Let\'s begin';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get onbAboutYou => 'About you';

  @override
  String get onbNameHint => 'Your name (optional)';

  @override
  String get onbCity => 'Your city, for prayer times';

  @override
  String get onbAwradTitle => 'Choose your awrad';

  @override
  String get onbAwradBody =>
      'Start with what you can keep up daily. You can change it later. Tap the bell to choose a reminder.';

  @override
  String get onbMemoTitle => 'What do you know now?';

  @override
  String get onbMemoNone => 'Not yet';

  @override
  String get onbMemoNoneHint => 'We start with you from An-Nas, a page a day';

  @override
  String get onbMemoAmma => 'I know Juz \'Amma';

  @override
  String get onbMemoAmmaHint =>
      'We record it, schedule its review, and continue from Juz Tabarak';

  @override
  String get onbMemoMore => 'I know more';

  @override
  String get onbMemoMoreHint =>
      'Record what you know juz by juz on the mushaf map';

  @override
  String get onbFinish => 'Start';

  @override
  String get planDirectionHint =>
      'New memorization continues from the first page you have not memorized from this end';

  @override
  String newStartsAt(int page) {
    return 'Your new memorization continues at page $page: it moves on from An-Nas or from Al-Fatiha';
  }

  @override
  String get knewPageBefore => 'I already know this page';

  @override
  String get onbMemoDirTitle => 'Where do you start memorizing?';

  @override
  String get onbFromNas => 'From An-Nas';

  @override
  String get onbFromNasHint =>
      'Juz \'Amma first, then backwards. The most common way';

  @override
  String get onbFromFatiha => 'From Al-Fatiha';

  @override
  String get onbFromFatihaHint => 'In mushaf order, from Al-Baqarah onwards';

  @override
  String get onbMemoNoneHintFwd =>
      'We start with you from Al-Fatiha, a page a day';

  @override
  String get onbMemoJuz1 => 'I know Juz 1';

  @override
  String get onbMemoJuz1Hint =>
      'We record it, schedule its review, and continue from Juz 2';

  @override
  String get newNote => 'New reflection';

  @override
  String get editNote => 'Edit reflection';

  @override
  String tadabburSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reflections',
      one: '1 reflection',
    );
    return '$_temp0 on the Quran';
  }

  @override
  String get searchNotes => 'Search your reflections';

  @override
  String get themesTitle => 'Themes map';

  @override
  String get themesHint =>
      'Bigger circles come up more; a line joins themes that met on one ayah. Tap a theme to filter.';

  @override
  String get allNotes => 'All';

  @override
  String get noResults => 'No results';

  @override
  String get emptyJournalTitle => 'Start your reflection journal';

  @override
  String get emptyJournalBody =>
      'Pick an ayah that stopped you, write what you understood and how you will act on it, and give it a theme. You can also tap any ayah number while reading the mushaf.';

  @override
  String get composerSurah => 'Surah';

  @override
  String get composerFrom => 'From ayah';

  @override
  String get composerTo => 'To ayah';

  @override
  String get composerHint =>
      'What stopped you in these ayat? How will you act on it?';

  @override
  String get composerTags => 'Themes';

  @override
  String get composerTagsHint => 'Add a theme, e.g. patience';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteNote => 'Delete';

  @override
  String get deleteNoteConfirm => 'Delete this reflection from your journal?';

  @override
  String get noteSaved => 'Reflection saved';

  @override
  String get noteDeleted => 'Reflection deleted';

  @override
  String get openInMushaf => 'Open in mushaf';

  @override
  String get relatedNotes => 'Reflections on the same theme';

  @override
  String ayahRef(String surah, int ayah) {
    return '$surah $ayah';
  }

  @override
  String ayahRange(String surah, int from, int to) {
    return '$surah $from–$to';
  }

  @override
  String get searchSurah => 'Search surahs';

  @override
  String ayatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayat',
      one: '1 ayah',
    );
    return '$_temp0';
  }

  @override
  String reflectOnAyah(int ayah) {
    return 'Reflect on ayah $ayah';
  }

  @override
  String notesOnAyah(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count reflections on it',
      one: 'You have 1 reflection on it',
    );
    return '$_temp0';
  }

  @override
  String get writeReflection => 'Write a reflection';

  @override
  String get addBook => 'Add a book';

  @override
  String get readingNow => 'Reading now';

  @override
  String finishedBooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count books finished',
      one: '1 book finished',
    );
    return '$_temp0';
  }

  @override
  String get setAside => 'Set aside';

  @override
  String get emptyShelfTitle => 'Your shelf is empty';

  @override
  String get emptyShelfBody =>
      'Add the book you are reading, log your pages each day, and keep its benefits to review until they stay. Logging reading completes your reading wird.';

  @override
  String get pagesThisWeek => 'pages this week';

  @override
  String get daysReadThisWeek => 'days you read';

  @override
  String get pagesThisMonth => 'pages in 30 days';

  @override
  String benefitsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count benefits to review',
      one: '1 benefit to review',
    );
    return '$_temp0';
  }

  @override
  String get benefitsDueHint =>
      'Recall it before you see it; that is how it stays';

  @override
  String pagesOf(int read, int total) {
    return '$read of $total pages';
  }

  @override
  String finishIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'done in $count days',
      one: 'done tomorrow',
    );
    return '$_temp0';
  }

  @override
  String get bookTitle => 'Title';

  @override
  String get bookAuthor => 'Author (optional)';

  @override
  String get bookPages => 'Number of pages';

  @override
  String get logPagesToday => 'How many pages did you read today?';

  @override
  String readingLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages logged',
      one: '1 page logged',
    );
    return '$_temp0';
  }

  @override
  String get pagesLabel => 'Pages';

  @override
  String get benefitsTitle => 'Benefits';

  @override
  String get addBenefit => 'Benefit';

  @override
  String get benefitsEmpty =>
      'Write down what you learned; we will bring it back at growing intervals until it stays.';

  @override
  String get addBenefitHint =>
      'In your own words. A question helps you recall it before you see it.';

  @override
  String get benefitText => 'Benefit';

  @override
  String get benefitQuestion => 'A question to recall it by (optional)';

  @override
  String get benefitPage => 'Page (optional)';

  @override
  String pageN(int page) {
    return 'Page $page';
  }

  @override
  String get setBookAside => 'Set this book aside';

  @override
  String get reviewBenefits => 'Review benefits';

  @override
  String get benefitsAllDone => 'All of today\'s benefits reviewed';

  @override
  String benefitsReviewedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You reviewed $count benefits',
      one: 'You reviewed 1 benefit',
      zero: 'Nothing due right now',
    );
    return '$_temp0';
  }

  @override
  String benefitsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
    );
    return '$_temp0';
  }

  @override
  String get benefitRecallPrompt => 'What do you remember from this passage?';

  @override
  String get tapToShowBenefit => 'Recall it first, then tap the card';

  @override
  String get showBenefit => 'Show the benefit';

  @override
  String get forgotIt => 'Forgot it';

  @override
  String get rememberedIt => 'Remembered it';

  @override
  String get reciteTitle => 'Recitation';

  @override
  String get recitePage => 'Recite it';

  @override
  String recitePageOf(int index, int total) {
    return '$index of $total';
  }

  @override
  String get reciteHint =>
      'Recite the ayah from memory, then show it and grade yourself honestly';

  @override
  String get hintWord => 'A word';

  @override
  String get showAyah => 'Show the ayah';

  @override
  String get ayahCorrect => 'Correct';

  @override
  String get ayahHesitated => 'Hesitated';

  @override
  String get ayahMistake => 'Mistake';

  @override
  String get weakLastTime => 'You stumbled on this ayah last time';

  @override
  String pageRecited(int page) {
    return 'Page $page done';
  }

  @override
  String mistakesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '1 mistake',
      zero: 'no mistakes',
    );
    return '$_temp0';
  }

  @override
  String hesitationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hesitations',
      one: '1 hesitation',
      zero: 'no hesitations',
    );
    return '$_temp0';
  }

  @override
  String get nextPageToRecite => 'Next page';

  @override
  String get finish => 'Finish';

  @override
  String get yourData => 'Your data';

  @override
  String get saveBackup => 'Save a backup';

  @override
  String lastBackup(String when) {
    return 'Last backup: $when';
  }

  @override
  String get noBackupYet =>
      'No backup yet. Your whole trace is on this phone only.';

  @override
  String get restoreBackup => 'Restore from a backup';

  @override
  String get restoreBackupHint =>
      'Merged with what is on this phone, so nothing is lost';

  @override
  String get backupSaved => 'Backup ready. Keep it somewhere safe';

  @override
  String get backupFailed => 'Could not save the backup';

  @override
  String get backupInvalid =>
      'This file is not an Athar backup, or it is damaged';

  @override
  String get restoreConfirmTitle => 'Restore this backup?';

  @override
  String restoreConfirmBody(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records',
      one: '1 record',
    );
    return 'Backup from $date with $_temp0. Its records are added to what is on this phone, and your awrad and settings are restored from it.';
  }

  @override
  String get restore => 'Restore';

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Backup restored: $count new records',
      one: 'Backup restored: 1 new record',
      zero: 'Backup restored; nothing new in it',
    );
    return '$_temp0';
  }

  @override
  String get haveBackup => 'I have a backup';

  @override
  String scoreAfter(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Your consistency score appears in $_temp0.';
  }

  @override
  String get consistencyWhatTitle => 'What is consistency?';

  @override
  String get consistencyWhatBody =>
      'A number from 0 to 100 that measures how steadily you kept your awrad over the last 30 days, not how much you did.\n\n70% of it is whether you kept at least one wird each day; 30% is how many of your awrad you completed. Recent days weigh more than older ones.\n\nSo a small wird every day raises it more than many awrad now and then.\n\nIt appears after a week of use; a day or two is not enough to judge.';

  @override
  String ofPlannedToday(int count) {
    return 'of $count today';
  }

  @override
  String get chooseLocation => 'Choose your place';

  @override
  String get changeLocation => 'Tap to change';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get useMyLocationHint => 'Most accurate; works in any town or village';

  @override
  String get searchPlace => 'Search a city or village';

  @override
  String governorate(String name) {
    return '$name Governorate';
  }

  @override
  String placesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String gpsNear(String place) {
    return 'My location · near $place';
  }

  @override
  String get placeNotListed =>
      'Not listed? Use \"Use my location\", or pick the nearest city.';

  @override
  String get gpsOff =>
      'Location is off on this phone. Turn it on and try again';

  @override
  String get gpsDenied => 'Location access was not allowed';

  @override
  String get gpsDeniedForever =>
      'Location access is blocked. Allow it for Athar in the phone\'s settings';

  @override
  String get gpsUnavailable =>
      'Could not find your location now. Try again somewhere open';

  @override
  String get placesCredit =>
      'Places data: countries-states-cities-database, ODbL';

  @override
  String get account => 'Account';

  @override
  String get signInGoogle => 'Sign in with Google';

  @override
  String get signInHint => 'Optional. The app works fully without it';

  @override
  String get signInFailed =>
      'Could not sign in. Check your connection and try again';

  @override
  String get signOut => 'Sign out';

  @override
  String get adminAdhkar => 'Manage adhkar';

  @override
  String get adminOnly => 'Visible to the developer account only';

  @override
  String get adminAdhkarHint =>
      'What you save here reaches every user when they open the app. Enter each text as in its source, and cite the source.';

  @override
  String get adminNewCollection => 'New collection';

  @override
  String get adminRename => 'Rename';

  @override
  String get adminCollectionTitle => 'Collection name';

  @override
  String get adminAddDhikr => 'New dhikr';

  @override
  String get adminEditDhikr => 'Edit dhikr';

  @override
  String get adminNoAdhkar => 'No adhkar in this collection yet';

  @override
  String get adminDhikrText => 'Text';

  @override
  String get adminDhikrRepeat => 'Times';

  @override
  String get adminDhikrSource => 'Source (required)';

  @override
  String get adminDhikrSourceHint =>
      'e.g. Hisn al-Muslim, no. 75, or the hadith reference';

  @override
  String get adminDhikrNote =>
      'Virtue or note (optional, from the same source)';

  @override
  String get adminDeleteConfirm =>
      'Delete this dhikr? It disappears from users\' apps';

  @override
  String get adminSaved => 'Saved and sent to users';

  @override
  String get adminForbidden => 'This page is for the developer account only';

  @override
  String adminFailed(String reason) {
    return 'Not saved: $reason';
  }

  @override
  String get adminOffline => 'Not saved. Check your internet connection';

  @override
  String adhkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count adhkar',
      one: '1 dhikr',
      zero: 'no adhkar',
    );
    return '$_temp0';
  }

  @override
  String get adhkarEmpty =>
      'This collection has no adhkar yet. They will appear here once the Athar team adds them from verified sources.';

  @override
  String get previous => 'Previous';

  @override
  String dhikrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left',
      one: '1 left',
    );
    return '$_temp0';
  }

  @override
  String ofTimes(int count) {
    return 'of $count';
  }

  @override
  String get adhkarDone => 'May Allah accept it';

  @override
  String adhkarSaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Said $count times',
      one: 'Said once',
    );
    return '$_temp0';
  }

  @override
  String get backToToday => 'Back to Today';

  @override
  String get signInApple => 'Sign in with Apple';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String get syncFailed => 'Could not sync. We will try again automatically';

  @override
  String get syncNever => 'Not synced yet';

  @override
  String syncedAt(String when) {
    return 'Last synced: $when';
  }

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountBody =>
      'Your account and everything synced are permanently removed from Athar\'s server. What is on this phone stays.';

  @override
  String get accountDeleted => 'Account deleted. Your data on this phone stays';

  @override
  String get settingsAppearance => 'Appearance and reading';

  @override
  String get settingsAppearanceHint =>
      'Colours, text size, line spacing and diacritics';

  @override
  String get themeLabel => 'App theme';

  @override
  String get themeSystem => 'As the phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get fontSize => 'Text size';

  @override
  String get lineSpacing => 'Line spacing';

  @override
  String get spacingCompact => 'Compact';

  @override
  String get spacingMedium => 'Medium';

  @override
  String get spacingRelaxed => 'Relaxed';

  @override
  String get showTashkeel => 'Show diacritics';

  @override
  String get showTashkeelHint =>
      'Hidden from adhkar only; Quran text is never changed.';

  @override
  String get readingPreview => 'This is how adhkar look when you read them';

  @override
  String get hijriAdjust => 'Hijri date adjustment';

  @override
  String get hijriAdjustHint =>
      'If it differs from the moon sighting where you live';

  @override
  String get hijriNoAdjust => 'No adjustment';

  @override
  String hijriAdjustDays(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0 $direction';
  }

  @override
  String get hijriLater => 'later';

  @override
  String get hijriEarlier => 'earlier';

  @override
  String get afterPrayerReminder => 'Reminder for the adhkar after prayer';

  @override
  String get afterPrayerReminderHint =>
      'A quarter hour after each call to prayer';

  @override
  String get afterPrayerAdhkar => 'Adhkar after prayer';

  @override
  String get adhkarLibrary => 'Adhkar';

  @override
  String get adhkarLibraryEmpty =>
      'Adhkar appear here after the first time online.';

  @override
  String get favorites => 'Favourites';

  @override
  String get favoritesEmpty => 'Tap the star on any dhikr to keep it here.';

  @override
  String get addFavorite => 'Add to favourites';

  @override
  String get removeFavorite => 'Remove from favourites';

  @override
  String get tasbih => 'Tasbih';

  @override
  String get tasbihOpen => 'Open';

  @override
  String tasbihOf(int count) {
    return 'of $count';
  }

  @override
  String tasbihRounds(int count) {
    return 'Rounds: $count';
  }

  @override
  String tasbihToday(int count) {
    return 'Today: $count';
  }

  @override
  String get tasbihUndo => 'Undo one';

  @override
  String get tasbihReset => 'Reset the count';

  @override
  String get tasbihCount => 'Tasbih count';

  @override
  String get tasbihSubhanallah => 'Subhan Allah';

  @override
  String get tasbihAlhamdulillah => 'Alhamdulillah';

  @override
  String get tasbihAllahuakbar => 'Allahu akbar';

  @override
  String get tasbihTahlil => 'La ilaha illa Allah';

  @override
  String get tasbihIstighfar => 'Astaghfirullah';

  @override
  String get tasbihSalawat => 'Allahumma salli ala Muhammad';

  @override
  String get tasbihHawqala => 'La hawla wa la quwwata illa billah';

  @override
  String get tasbihFree => 'Any dhikr';

  @override
  String get hijriCalendar => 'Hijri calendar';

  @override
  String get hijriMonths =>
      'Muharram|Safar|Rabi al-Awwal|Rabi al-Akhir|Jumada al-Ula|Jumada al-Akhirah|Rajab|Shaban|Ramadan|Shawwal|Dhul Qadah|Dhul Hijjah';

  @override
  String get gregorianMonths =>
      'January|February|March|April|May|June|July|August|September|October|November|December';

  @override
  String get weekdaysFromSaturday => 'Sat|Sun|Mon|Tue|Wed|Thu|Fri';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year AH';
  }

  @override
  String get nextOccasion => 'Next occasion';

  @override
  String get thisMonth => 'This month';

  @override
  String get noOccasions => 'Nothing this month besides the white days';

  @override
  String get occHijriNewYear => 'Hijri new year';

  @override
  String get occTasua => 'Day of Tasu\'a';

  @override
  String get occAshura => 'Day of Ashura';

  @override
  String get occRamadan => 'Ramadan begins';

  @override
  String get occLastTen => 'The last ten nights';

  @override
  String get occEidFitr => 'Eid al-Fitr';

  @override
  String get occDhulHijjahTen => 'The ten days of Dhul Hijjah';

  @override
  String get occArafah => 'Day of Arafah';

  @override
  String get occEidAdha => 'Eid al-Adha';

  @override
  String get occTashreeq => 'Days of Tashreeq';

  @override
  String get whiteDays => 'The white days';

  @override
  String get quickAccess => 'Quick access';

  @override
  String get repeatHint => 'Tap each time you repeat the page';

  @override
  String repeatedPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Repeated $count times',
      one: 'Repeated once',
      zero: 'Not repeated yet',
    );
    return '$_temp0';
  }

  @override
  String get repeatLess => 'One less';

  @override
  String get memorizedRepetitions => 'Repetitions when memorized';

  @override
  String memorizedAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Memorized after $count repetitions',
      one: 'Memorized after 1 repetition',
    );
    return '$_temp0';
  }

  @override
  String get circlesTitle => 'Reading circles';

  @override
  String get circlesHint =>
      'Read a book with friends: create a circle for a book on your shelf and share its code; every member sees how far the others have read.';

  @override
  String get circlesSignIn =>
      'Sign in from Settings to create or join a circle.';

  @override
  String get circlesEmpty =>
      'You are in no circle yet. Create one from any book on your shelf, or join with a code.';

  @override
  String get joinCircle => 'Join with a code';

  @override
  String get circleCode => 'Circle code';

  @override
  String get yourNameInCircle => 'Your name in the circle';

  @override
  String get yourNameInCircleHint => 'Only members see it, never your email';

  @override
  String get join => 'Join';

  @override
  String get createCircle => 'Create a reading circle for this book';

  @override
  String get openCircle => 'Open this book\'s circle';

  @override
  String get circleName => 'Circle name';

  @override
  String circleDefaultName(String book) {
    return '$book circle';
  }

  @override
  String get create => 'Create';

  @override
  String get circleNotFound => 'No circle has this code';

  @override
  String get circleError => 'Could not reach the server. Try again later.';

  @override
  String get circleShare => 'Share the invitation';

  @override
  String get circleCopied => 'Code copied';

  @override
  String circleInvite(String book, String code, String link) {
    return 'Join the «$book» reading circle in Athar: Books → Reading circles → Join with a code, and enter $code\n$link';
  }

  @override
  String get circleLeader => 'Circle leader';

  @override
  String circleMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get circleYou => 'You';

  @override
  String circleAverage(int count) {
    return 'Circle average: $count pages';
  }

  @override
  String get circleAutoProgress =>
      'Your place updates by itself whenever you log reading of this book on your shelf.';

  @override
  String get leaveCircle => 'Leave the circle';

  @override
  String get leaveCircleConfirm =>
      'You leave the circle; the book and your reading stay on your shelf.';

  @override
  String get endCircle => 'End the circle';

  @override
  String get endCircleConfirm =>
      'The circle ends for every member and cannot be restored.';

  @override
  String get removeMember => 'Remove from the circle';

  @override
  String removeMemberConfirm(String name) {
    return 'Remove $name from the circle?';
  }

  @override
  String get prayerAlarms => 'Prayer alarms';

  @override
  String get prayerAlarmsHint =>
      'A notification or a call at the adhan or before it';

  @override
  String get prayerAlarmsBody =>
      'A call rings full screen even when the phone is locked. Times follow your city and calculation method every day.';

  @override
  String prayerAlarmTitle(String prayer) {
    return '$prayer prayer';
  }

  @override
  String prayerAlarmSoon(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes to $title',
      one: '1 minute to $title',
    );
    return '$_temp0';
  }

  @override
  String get atAdhan => 'At the adhan';

  @override
  String beforeAdhan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String prayerAlarmsOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prayer alarms',
      one: '1 prayer alarm',
    );
    return '$_temp0';
  }

  @override
  String get manageAwrad => 'Manage awrad';

  @override
  String get manageAwradHint =>
      'Add a wird, or change one\'s name, time and reminder, or hide it.';

  @override
  String get newWird => 'New wird';

  @override
  String get editWird => 'Edit wird';

  @override
  String get wirdTitle => 'Wird name';

  @override
  String get wirdDetail => 'Detail (optional)';

  @override
  String get wirdDetailHint => 'For example: two rakahs, or one hizb';

  @override
  String get wirdPrayer => 'Tied to';

  @override
  String get wirdWhen => 'When';

  @override
  String get wirdAtTime => 'At the time';

  @override
  String wirdAfterBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes after',
      one: '1 minute after',
    );
    return '$_temp0';
  }

  @override
  String wirdBeforeBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String get prayerNextFajr => 'Next Fajr (suhoor)';

  @override
  String get hideWird => 'Hide the wird';

  @override
  String get hiddenAwrad => 'Hidden awrad';

  @override
  String get hiddenAwradHint =>
      'They are not in your day or your score; their history stays. Tap one to bring it back.';

  @override
  String get showWird => 'Show it';

  @override
  String get wirdSaved => 'Wird saved';

  @override
  String get wirdHidden => 'Wird hidden';

  @override
  String get fullScreenOff => 'Calls will not show over the lock screen';

  @override
  String get fullScreenOffBody =>
      'The alarm rings, but the screen stays dark until you allow Athar full-screen alerts.';

  @override
  String get fullScreenAllow => 'Allow now';

  @override
  String ringsAt(String time) {
    return 'Rings at $time';
  }

  @override
  String get clockTools => 'Alarm and timer';

  @override
  String get tabAlarms => 'Alarms';

  @override
  String get tabStopwatch => 'Stopwatch';

  @override
  String get tabIntervals => 'Interval timer';

  @override
  String get clockAlarmDefault => 'Alarm';

  @override
  String clockAlarmBody(String time) {
    return 'It is $time';
  }

  @override
  String get newAlarm => 'New alarm';

  @override
  String get editAlarm => 'Edit alarm';

  @override
  String get alarmLabel => 'Alarm name (optional)';

  @override
  String get alarmOnce => 'Once';

  @override
  String get alarmRepeats => 'Repeats';

  @override
  String get everyDay => 'Every day';

  @override
  String get deleteAlarm => 'Delete alarm';

  @override
  String get noClockAlarms =>
      'No alarms yet. Add one for any time, once or on the days you choose.';

  @override
  String get ringsToday => 'Today';

  @override
  String get ringsTomorrow => 'Tomorrow';

  @override
  String get alarmOffLabel => 'Off';

  @override
  String get swStart => 'Start';

  @override
  String get swPause => 'Pause';

  @override
  String get swResume => 'Resume';

  @override
  String get swReset => 'Reset';

  @override
  String get swLap => 'Lap';

  @override
  String swLapN(int n) {
    return 'Lap $n';
  }

  @override
  String get ivWork => 'Work';

  @override
  String get ivRest => 'Rest';

  @override
  String get ivRounds => 'Rounds';

  @override
  String ivTotal(String time) {
    return 'Total: $time';
  }

  @override
  String ivRoundOf(int round, int rounds) {
    return 'Round $round of $rounds';
  }

  @override
  String get ivPhaseWork => 'Work';

  @override
  String get ivPhaseRest => 'Rest';

  @override
  String get ivDone => 'Workout done';

  @override
  String get ivStop => 'Stop';

  @override
  String get ivCueRest => 'Rest';

  @override
  String ivCueRestBody(String time, int round) {
    return '$time rest before round $round';
  }

  @override
  String ivCueWork(int round) {
    return 'Round $round';
  }

  @override
  String ivCueWorkBody(String time) {
    return 'Go: $time';
  }

  @override
  String ivCueDoneBody(int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: '$rounds rounds done',
      one: '1 round done',
    );
    return '$_temp0';
  }

  @override
  String get ivScreenOffHint =>
      'The phone rings for a few seconds at each change, even with the screen off.';
}
