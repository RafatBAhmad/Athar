// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'أثر';

  @override
  String get tabToday => 'اليوم';

  @override
  String get tabMushaf => 'المصحف';

  @override
  String get tabTadabbur => 'التدبر';

  @override
  String get tabBooks => 'الكتب';

  @override
  String get tabInsights => 'أثري';

  @override
  String get greetingMorning => 'صباح الخير';

  @override
  String get greetingEvening => 'مساء الخير';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting، $name';
  }

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String nextPrayerIn(String prayer, String time) {
    return '$prayer بعد $time';
  }

  @override
  String get consistency => 'الثبات';

  @override
  String streakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ثابت منذ $count يوماً',
      few: 'ثابت منذ $count أيام',
      two: 'ثابت منذ يومين',
      one: 'ثابت منذ يوم واحد',
      zero: 'ابدأ اليوم، ولو بورد صغير',
    );
    return '$_temp0';
  }

  @override
  String doneOfPlanned(int done, int planned) {
    return 'أنجزت $done من $planned أوراد اليوم.';
  }

  @override
  String get todayAwrad => 'ورد اليوم';

  @override
  String get memorizationPlan => 'خطة الحفظ اليوم';

  @override
  String get planNew => 'حفظ جديد';

  @override
  String get planNear => 'مراجعة قريبة';

  @override
  String get planFar => 'مراجعة بعيدة';

  @override
  String get planEmpty => 'لم تبدأ خطة الحفظ بعد';

  @override
  String get planStart => 'ابدأ من المصحف';

  @override
  String pagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفحة',
      few: '$count صفحات',
      two: 'صفحتان',
      one: 'صفحة',
      zero: 'لا شيء',
    );
    return '$_temp0';
  }

  @override
  String get slotBeforeFajr => 'قبل الفجر';

  @override
  String slotAfter(String prayer) {
    return 'بعد $prayer';
  }

  @override
  String get slotDuha => 'الضحى';

  @override
  String get wirdDoneToast => 'بارك الله فيك';

  @override
  String get wirdUndone => 'أُلغي التعليم';

  @override
  String get undo => 'تراجع';

  @override
  String get settings => 'الإعدادات';

  @override
  String get settingsLocation => 'المدينة';

  @override
  String get settingsMethod => 'طريقة حساب أوقات الصلاة';

  @override
  String get settingsMadhab => 'حساب العصر';

  @override
  String get madhabShafi => 'الجمهور (الشافعي والمالكي والحنبلي)';

  @override
  String get madhabHanafi => 'الحنفي';

  @override
  String get settingsName => 'اسمك';

  @override
  String get mushafTitle => 'خريطة المصحف';

  @override
  String get mushafSubtitle => '604 صفحة · كل صف جزء';

  @override
  String get statMemorized => 'محفوظ';

  @override
  String get statJuz => 'جزء';

  @override
  String get statDue => 'تستحق المراجعة';

  @override
  String get statPage => 'صفحة';

  @override
  String get statNext => 'الحفظ القادم';

  @override
  String get legendStrong => 'قوي';

  @override
  String get legendFading => 'يبهت';

  @override
  String get legendNotYet => 'لم يُحفظ';

  @override
  String get mapHint =>
      'المس أي صفحة لتفاصيلها، والمس رقم الجزء لتسجيله كاملاً.';

  @override
  String pageLabel(int page) {
    return 'صفحة $page';
  }

  @override
  String juzLabel(int juz) {
    return 'الجزء $juz';
  }

  @override
  String pageAndJuz(int page, int juz) {
    return 'صفحة $page · الجزء $juz';
  }

  @override
  String get strength => 'قوة الحفظ';

  @override
  String get lastReview => 'آخر مراجعة';

  @override
  String get nextReview => 'المراجعة القادمة';

  @override
  String get reviewsCount => 'عدد المراجعات';

  @override
  String get dueNow => 'الآن';

  @override
  String get today => 'اليوم';

  @override
  String inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $count يوماً',
      few: 'بعد $count أيام',
      two: 'بعد يومين',
      one: 'غداً',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count يوماً',
      few: 'قبل $count أيام',
      two: 'قبل يومين',
      one: 'أمس',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String get notMemorized => 'لم تُحفظ بعد.';

  @override
  String get openPage => 'افتح الصفحة';

  @override
  String get markMemorized => 'حفظتها اليوم';

  @override
  String recordJuzTitle(int juz) {
    return 'هل تحفظ الجزء $juz من قبل؟';
  }

  @override
  String get recordJuzBody =>
      'سجّله كاملاً حتى تُجدوَل مراجعته بدل حفظه من جديد. اختر مدى ثباته:';

  @override
  String get strengthStrong => 'ثابت جداً';

  @override
  String get strengthMedium => 'متوسط';

  @override
  String get strengthWeak => 'يحتاج مراجعة';

  @override
  String recordedJuz(int juz) {
    return 'سُجّل الجزء $juz';
  }

  @override
  String get howWasReview => 'كيف كانت المراجعة؟';

  @override
  String get gradeAgain => 'نسيتها';

  @override
  String get gradeHard => 'بصعوبة';

  @override
  String get gradeGood => 'جيدة';

  @override
  String get gradeEasy => 'متقنة';

  @override
  String reviewLogged(String when) {
    return 'سُجّلت المراجعة. القادمة $when';
  }

  @override
  String get memorizedLogged => 'مبارك، أُضيفت الصفحة لحفظك';

  @override
  String get hideText => 'إخفاء الآيات';

  @override
  String get showText => 'إظهار الآيات';

  @override
  String get tapToReveal => 'المس الآية لإظهارها';

  @override
  String get logReview => 'سجّل مراجعة';

  @override
  String get loadingQuran => 'جارٍ تحميل المصحف';

  @override
  String get planSettings => 'خطة الحفظ';

  @override
  String get planDirection => 'اتجاه الحفظ';

  @override
  String get dirBackward => 'من الناس إلى الفاتحة';

  @override
  String get dirForward => 'من الفاتحة إلى الناس';

  @override
  String get planPerDay => 'صفحات الحفظ الجديد يومياً';

  @override
  String planNextPage(int page) {
    return 'الصفحة القادمة: $page';
  }

  @override
  String get aboutSources => 'مصدر النص القرآني';

  @override
  String get tanzilCredit =>
      'نص المصحف من مشروع تنزيل (tanzil.net)، الرسم العثماني، الإصدار 1.1، مستخدم كما هو دون أي تعديل.';

  @override
  String get close => 'إغلاق';

  @override
  String get insightsTitle => 'أثري';

  @override
  String get last30Days => 'آخر 30 يوماً';

  @override
  String get scoreStrong => 'ثبات قوي';

  @override
  String get scoreMedium => 'ثبات متوسط';

  @override
  String get scoreStarting => 'بداية الطريق';

  @override
  String get scoreMeaning => 'يقيس انتظامك لا كثرة عملك.';

  @override
  String trendUp(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'بـ $points نقطة',
      few: 'بـ $points نقاط',
      two: 'بنقطتين',
      one: 'بنقطة واحدة',
    );
    return 'أعلى من الشهر الماضي $_temp0.';
  }

  @override
  String trendDown(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'بـ $points نقطة',
      few: 'بـ $points نقاط',
      two: 'بنقطتين',
      one: 'بنقطة واحدة',
    );
    return 'أقل من الشهر الماضي $_temp0.';
  }

  @override
  String get trendSame => 'مثل الشهر الماضي.';

  @override
  String get yearTitle => 'سنتك في مربعات';

  @override
  String get yearSubtitle => 'كل مربع يوم';

  @override
  String get less => 'أقل';

  @override
  String get more => 'أكثر';

  @override
  String notEnoughData(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوماً',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم',
    );
    return 'تكتمل تحليلاتك بعد أسبوع من الاستخدام. بقي $_temp0.';
  }

  @override
  String get lapseOngoingTitle => 'عُد بخطوة صغيرة';

  @override
  String lapseOngoingBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوماً',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوماً',
    );
    return 'انقطعت $_temp0. لا بأس، المهم أن تعود. هذه خطة صغيرة:';
  }

  @override
  String get lapseRecoveredTitle => 'عُدت بعد فتور';

  @override
  String lapseRecoveredBody(int days, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوماً',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوماً',
    );
    return 'انقطعت $_temp0 ($from – $to)، ثم عدت. الحمد لله.';
  }

  @override
  String reentryStep1(String wird) {
    return 'الأيام 1–3: $wird فقط';
  }

  @override
  String reentryStep2(String wird) {
    return 'الأيام 4–7: أضف $wird';
  }

  @override
  String get reentryStep3 => 'الأسبوع الثاني: العودة لوردك كاملاً';

  @override
  String get reentryStart => 'ابدأ الآن';

  @override
  String get rhythmTitle => 'إيقاعك اليومي';

  @override
  String get rhythmSubtitle => 'نسبة ما أنجزته في كل وقت';

  @override
  String get windowAfterFajr => 'بعد الفجر';

  @override
  String get windowDuha => 'الضحى';

  @override
  String get windowAfterDhuhr => 'بعد الظهر';

  @override
  String get windowAfterAsr => 'بعد العصر';

  @override
  String get windowAfterMaghrib => 'بعد المغرب';

  @override
  String get windowAfterIsha => 'بعد العشاء';

  @override
  String get windowSuhoor => 'السَّحَر';

  @override
  String get notesTitle => 'ملاحظات عنك';

  @override
  String noteBestWindow(String window, int percent) {
    return 'أقوى أوقاتك $window ($percent%).';
  }

  @override
  String noteWeakWindow(String window) {
    return 'أضعف أوقاتك $window. جرّب نقل ورد منه إلى وقت أقوى.';
  }

  @override
  String noteWeakDay(String day) {
    return 'نشاطك يضعف يوم $day. هل تجعل ورد هذا اليوم أخف؟';
  }

  @override
  String noteRamadan(int percent, String wird) {
    return 'بقي معك بعد رمضان $percent% من مستواك فيه. أكثر ما ثبتّ عليه: $wird.';
  }

  @override
  String noteBestStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوماً',
      few: '$days أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return 'أطول ثبات لك: $_temp0.';
  }

  @override
  String get noNotesYet => 'تظهر الملاحظات بعد أسابيع من الاستخدام.';

  @override
  String get fridayTitle => 'محاسبة الجمعة';

  @override
  String get fridaySubtitle => 'مراجعة هادئة لأسبوعك';

  @override
  String get fridayAwrad => 'أوراد أنجزتها';

  @override
  String get fridayMemorized => 'صفحات حفظ جديد';

  @override
  String get fridayReviewed => 'مراجعات';

  @override
  String get fridayMissed => 'أكثر ما فاتك';

  @override
  String get fridayLastIntention => 'نيّتك السابقة';

  @override
  String get fridayIntention => 'نيّتك للأسبوع القادم';

  @override
  String get fridayIntentionHint => 'اكتب نيّتك';

  @override
  String get fridaySave => 'احفظ النية';

  @override
  String get fridaySaved => 'حُفظت نيتك. أعانك الله عليها';

  @override
  String get intention1 => 'قيام ثلاث ليالٍ';

  @override
  String get intention2 => 'صفحتان حفظ جديد';

  @override
  String get intention3 => 'أذكار الصباح والمساء كل يوم';

  @override
  String get intention4 => 'صدقة يوم الاثنين';

  @override
  String ofCount(int done, int total) {
    return '$done من $total';
  }

  @override
  String timesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة',
      few: '$count مرات',
      two: 'مرتان',
      one: 'مرة',
    );
    return '$_temp0';
  }

  @override
  String get alarmTitle => 'التنبيه';

  @override
  String get alarmNone => 'بدون تنبيه';

  @override
  String get alarmNotification => 'إشعار';

  @override
  String get alarmNotificationHint => 'إشعار عادي في وقت الورد';

  @override
  String get alarmCall => 'منبّه كالاتصال';

  @override
  String get alarmCallHint =>
      'يرنّ بملء الشاشة حتى لو كان الهاتف مقفلاً، والإجابة تفتح الورد مباشرة';

  @override
  String get alarmPreview => 'جرّبه الآن';

  @override
  String get alarmPreviewSent => 'سيصلك بعد 5 ثوانٍ. أقفل الشاشة لترى شكله';

  @override
  String get alarmDenied => 'لم يُسمح بالإشعارات. فعّلها من إعدادات الهاتف';

  @override
  String alarmBody(String title) {
    return 'حان وقت $title';
  }

  @override
  String get callKicker => 'أثر · منبّه ورد';

  @override
  String get callAnswer => 'أجب';

  @override
  String get callLater => 'لاحقاً';

  @override
  String get callSnoozed => 'سيذكّرك بعد 10 دقائق';

  @override
  String get focusKicker => 'حان وقت';

  @override
  String get focusDone => 'أنجزته';

  @override
  String get focusOpenReview => 'افتح صفحة المراجعة';

  @override
  String get focusOpenMushaf => 'افتح المصحف';

  @override
  String get focusBack => 'ليس الآن';

  @override
  String get welcomeTagline => 'وردٌ صغير كل يوم، يصنع أثراً كبيراً.';

  @override
  String get welcomePoint1 =>
      'أوراد مرتبطة بأوقات الصلاة، تتحرك معها طوال السنة';

  @override
  String get welcomePoint2 => 'خريطة حية لحفظك، تذكّرك بما يحتاج مراجعة';

  @override
  String get welcomePoint3 =>
      'تحليلات تقيس ثباتك، وتعينك على العودة بعد الفتور';

  @override
  String get welcomeStart => 'لنبدأ';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get onbAboutYou => 'عرّفنا بك';

  @override
  String get onbNameHint => 'اسمك (اختياري)';

  @override
  String get onbCity => 'مدينتك، لحساب أوقات الصلاة';

  @override
  String get onbAwradTitle => 'اختر أورادك';

  @override
  String get onbAwradBody =>
      'ابدأ بالقليل الذي تستطيع المداومة عليه. يمكنك التعديل لاحقاً. المس الجرس لاختيار التنبيه.';

  @override
  String get onbMemoTitle => 'وماذا تحفظ الآن؟';

  @override
  String get onbMemoNone => 'لم أبدأ بعد';

  @override
  String get onbMemoNoneHint => 'نبدأ معك من سورة الناس، صفحة كل يوم';

  @override
  String get onbMemoAmma => 'أحفظ جزء عمّ';

  @override
  String get onbMemoAmmaHint =>
      'نسجله محفوظاً ونجدول مراجعته، ونكمل من جزء تبارك';

  @override
  String get onbMemoMore => 'أحفظ أكثر';

  @override
  String get onbMemoMoreHint => 'سجّل ما تحفظه جزءاً جزءاً من خريطة المصحف';

  @override
  String get onbFinish => 'ابدأ رحلتك';

  @override
  String get planDirectionHint =>
      'يبدأ الحفظ الجديد من أول صفحة لم تحفظها من هذا الطرف';

  @override
  String newStartsAt(int page) {
    return 'حفظك الجديد يبدأ من الصفحة $page، فالحفظ يمضي من الناس أو من الفاتحة';
  }

  @override
  String get knewPageBefore => 'أحفظ هذه الصفحة من قبل';

  @override
  String get onbMemoDirTitle => 'من أين تبدأ الحفظ؟';

  @override
  String get onbFromNas => 'من سورة الناس';

  @override
  String get onbFromNasHint => 'جزء عمّ أولاً ثم ما قبله، وهي الطريقة الأشيع';

  @override
  String get onbFromFatiha => 'من سورة الفاتحة';

  @override
  String get onbFromFatihaHint => 'على ترتيب المصحف من البقرة فما بعدها';

  @override
  String get onbMemoNoneHintFwd => 'نبدأ معك من سورة الفاتحة، صفحة كل يوم';

  @override
  String get onbMemoJuz1 => 'أحفظ الجزء الأول';

  @override
  String get onbMemoJuz1Hint =>
      'نسجله محفوظاً ونجدول مراجعته، ونكمل من الجزء الثاني';

  @override
  String get newNote => 'تدبّر جديد';

  @override
  String get editNote => 'تعديل التدبر';

  @override
  String tadabburSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تدبّراً',
      few: '$count تدبّرات',
      two: 'تدبّران',
      one: 'تدبّر واحد',
    );
    return '$_temp0 مع الآيات';
  }

  @override
  String get searchNotes => 'ابحث في تدبّراتك';

  @override
  String get themesTitle => 'خريطة المواضيع';

  @override
  String get themesHint =>
      'الأكبر أكثر تكراراً، والخط يجمع موضوعين التقيا في آية. المس موضوعاً لتصفية التدبرات.';

  @override
  String get allNotes => 'الكل';

  @override
  String get noResults => 'لا نتائج';

  @override
  String get emptyJournalTitle => 'ابدأ دفتر تدبّرك';

  @override
  String get emptyJournalBody =>
      'اختر آية استوقفتك، واكتب ما فهمته منها وكيف ستعمل بها، وصنّفها بموضوع. يمكنك أيضاً لمس رقم أي آية وأنت تقرأ في المصحف.';

  @override
  String get composerSurah => 'السورة';

  @override
  String get composerFrom => 'من آية';

  @override
  String get composerTo => 'إلى آية';

  @override
  String get composerHint => 'ما الذي استوقفك في هذه الآيات؟ وكيف ستعمل بها؟';

  @override
  String get composerTags => 'المواضيع';

  @override
  String get composerTagsHint => 'أضف موضوعاً، مثل: الصبر';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get deleteNote => 'حذف';

  @override
  String get deleteNoteConfirm => 'حذف هذا التدبر من دفترك؟';

  @override
  String get noteSaved => 'حُفظ تدبّرك';

  @override
  String get noteDeleted => 'حُذف التدبر';

  @override
  String get openInMushaf => 'افتحها في المصحف';

  @override
  String get relatedNotes => 'تدبّرات تشاركها الموضوع';

  @override
  String ayahRef(String surah, int ayah) {
    return '$surah $ayah';
  }

  @override
  String ayahRange(String surah, int from, int to) {
    return '$surah $from–$to';
  }

  @override
  String get searchSurah => 'ابحث عن سورة';

  @override
  String ayatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية',
    );
    return '$_temp0';
  }

  @override
  String reflectOnAyah(int ayah) {
    return 'تدبّر الآية $ayah';
  }

  @override
  String notesOnAyah(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لك $count تدبّراً عليها',
      few: 'لك $count تدبّرات عليها',
      two: 'لك تدبّران عليها',
      one: 'لك تدبّر واحد عليها',
    );
    return '$_temp0';
  }

  @override
  String get writeReflection => 'اكتب تدبّراً';

  @override
  String get addBook => 'أضف كتاباً';

  @override
  String get readingNow => 'أقرأ الآن';

  @override
  String finishedBooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أتممت $count كتاباً',
      few: 'أتممت $count كتب',
      two: 'أتممت كتابين',
      one: 'أتممت كتاباً',
    );
    return '$_temp0';
  }

  @override
  String get setAside => 'مؤجّلة';

  @override
  String get emptyShelfTitle => 'رفّك فارغ';

  @override
  String get emptyShelfBody =>
      'أضف الكتاب الذي تقرؤه، وسجّل صفحاتك كل يوم، واحفظ فوائده لتراجعها حتى تثبت. تسجيل القراءة يُتم وِرد القراءة تلقائياً.';

  @override
  String get pagesThisWeek => 'صفحة هذا الأسبوع';

  @override
  String get daysReadThisWeek => 'أيام قرأت فيها';

  @override
  String get pagesThisMonth => 'صفحة في 30 يوماً';

  @override
  String benefitsDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فائدة للمراجعة',
      few: '$count فوائد للمراجعة',
      two: 'فائدتان للمراجعة',
      one: 'فائدة واحدة للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String get benefitsDueHint => 'تذكّرها قبل أن تراها، فهكذا تثبت';

  @override
  String pagesOf(int read, int total) {
    return '$read من $total صفحة';
  }

  @override
  String finishIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تُتمه بعد $count يوماً',
      few: 'تُتمه بعد $count أيام',
      two: 'تُتمه بعد يومين',
      one: 'تُتمه غداً',
    );
    return '$_temp0';
  }

  @override
  String get bookTitle => 'عنوان الكتاب';

  @override
  String get bookAuthor => 'المؤلف (اختياري)';

  @override
  String get bookPages => 'عدد الصفحات';

  @override
  String get logPagesToday => 'كم صفحة قرأت اليوم؟';

  @override
  String readingLogged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سُجّلت $count صفحة',
      few: 'سُجّلت $count صفحات',
      two: 'سُجّلت صفحتان',
      one: 'سُجّلت صفحة',
    );
    return '$_temp0';
  }

  @override
  String get pagesLabel => 'الصفحات';

  @override
  String get benefitsTitle => 'الفوائد';

  @override
  String get addBenefit => 'فائدة';

  @override
  String get benefitsEmpty =>
      'سجّل ما استفدته، وسنذكّرك به على فترات متباعدة حتى يثبت.';

  @override
  String get addBenefitHint =>
      'اكتبها بكلماتك. السؤال يساعدك على استرجاعها قبل أن تراها.';

  @override
  String get benefitText => 'الفائدة';

  @override
  String get benefitQuestion => 'سؤال تتذكرها به (اختياري)';

  @override
  String get benefitPage => 'الصفحة (اختياري)';

  @override
  String pageN(int page) {
    return 'صفحة $page';
  }

  @override
  String get setBookAside => 'أجّل هذا الكتاب';

  @override
  String get reviewBenefits => 'مراجعة الفوائد';

  @override
  String get benefitsAllDone => 'راجعت كل فوائد اليوم';

  @override
  String benefitsReviewedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'راجعت $count فائدة',
      few: 'راجعت $count فوائد',
      two: 'راجعت فائدتين',
      one: 'راجعت فائدة واحدة',
      zero: 'لا شيء مستحق الآن',
    );
    return '$_temp0';
  }

  @override
  String benefitsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count فائدة',
      few: 'بقيت $count فوائد',
      two: 'بقيت فائدتان',
      one: 'بقيت فائدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get benefitRecallPrompt => 'ماذا تذكر من فائدة هذا الموضع؟';

  @override
  String get tapToShowBenefit => 'تذكّرها أولاً، ثم المس البطاقة';

  @override
  String get showBenefit => 'أظهر الفائدة';

  @override
  String get forgotIt => 'نسيتها';

  @override
  String get rememberedIt => 'تذكّرتها';

  @override
  String get reciteTitle => 'التسميع';

  @override
  String get recitePage => 'سمّعها';

  @override
  String recitePageOf(int index, int total) {
    return '$index من $total';
  }

  @override
  String get reciteHint => 'اقرأ الآية من حفظك، ثم أظهرها وقيّم قراءتك بصدق';

  @override
  String get hintWord => 'كلمة';

  @override
  String get showAyah => 'أظهر الآية';

  @override
  String get ayahCorrect => 'صحيحة';

  @override
  String get ayahHesitated => 'تردّدت';

  @override
  String get ayahMistake => 'أخطأت';

  @override
  String get weakLastTime => 'تعثّرت في هذه الآية آخر مرة';

  @override
  String pageRecited(int page) {
    return 'انتهت الصفحة $page';
  }

  @override
  String mistakesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطأً',
      few: '$count أخطاء',
      two: 'خطآن',
      one: 'خطأ واحد',
      zero: 'بلا أخطاء',
    );
    return '$_temp0';
  }

  @override
  String hesitationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تردّداً',
      few: '$count تردّدات',
      two: 'تردّدان',
      one: 'تردّد واحد',
      zero: 'بلا تردّد',
    );
    return '$_temp0';
  }

  @override
  String get nextPageToRecite => 'الصفحة التالية';

  @override
  String get finish => 'إنهاء';

  @override
  String get yourData => 'بياناتك';

  @override
  String get saveBackup => 'احفظ نسخة احتياطية';

  @override
  String lastBackup(String when) {
    return 'آخر نسخة: $when';
  }

  @override
  String get noBackupYet => 'لم تحفظ نسخة بعد. أثرك كله على هذا الهاتف فقط.';

  @override
  String get restoreBackup => 'استعد من نسخة';

  @override
  String get restoreBackupHint => 'تُدمج مع ما على هذا الهاتف، فلا يضيع شيء';

  @override
  String get backupSaved => 'جُهّزت النسخة. احفظها في مكان آمن';

  @override
  String get backupFailed => 'تعذّر حفظ النسخة';

  @override
  String get backupInvalid => 'هذا الملف ليس نسخة احتياطية من أثر، أو أنه تالف';

  @override
  String get restoreConfirmTitle => 'استعادة هذه النسخة؟';

  @override
  String restoreConfirmBody(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجلاً',
      few: '$count سجلات',
      two: 'سجلان',
      one: 'سجل واحد',
      zero: 'لا سجلات',
    );
    return 'نسخة بتاريخ $date فيها $_temp0. تُضاف سجلاتها إلى ما على هذا الهاتف، وتُستعاد أورادك وإعداداتك منها.';
  }

  @override
  String get restore => 'استعد';

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استُعيدت النسخة: $count سجلاً جديداً',
      few: 'استُعيدت النسخة: $count سجلات جديدة',
      two: 'استُعيدت النسخة: سجلان جديدان',
      one: 'استُعيدت النسخة: سجل واحد جديد',
      zero: 'استُعيدت النسخة، ولم يكن فيها جديد',
    );
    return '$_temp0';
  }

  @override
  String get haveBackup => 'لديّ نسخة احتياطية';

  @override
  String scoreAfter(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوماً',
      few: '$days أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return 'يظهر مؤشر الثبات بعد $_temp0.';
  }

  @override
  String get consistencyWhatTitle => 'ما هو الثبات؟';

  @override
  String get consistencyWhatBody =>
      'رقم من 0 إلى 100 يقيس مداومتك في آخر 30 يوماً، لا كثرة عملك.\n\nسبعون بالمئة منه: هل حافظت على وِرد واحد على الأقل كل يوم؟ وثلاثون: كم أتممت من أورادك. والأيام القريبة أثقل وزناً من البعيدة.\n\nلذلك وِرد صغير كل يوم يرفعه أكثر من أوراد كثيرة متقطعة.\n\nيظهر بعد أسبوع من الاستخدام، فيوم أو يومان لا يكفيان للحكم.';

  @override
  String ofPlannedToday(int count) {
    return 'من $count اليوم';
  }

  @override
  String get chooseLocation => 'اختر مكانك';

  @override
  String get changeLocation => 'المس للتغيير';

  @override
  String get useMyLocation => 'حدّد موقعي تلقائياً';

  @override
  String get useMyLocationHint => 'أدق خيار، ويعمل في أي قرية أو مدينة';

  @override
  String get searchPlace => 'ابحث عن مدينة أو قرية';

  @override
  String governorate(String name) {
    return 'محافظة $name';
  }

  @override
  String placesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مكاناً',
      few: '$count أماكن',
      two: 'مكانان',
      one: 'مكان واحد',
    );
    return '$_temp0';
  }

  @override
  String gpsNear(String place) {
    return 'موقعي الحالي · قرب $place';
  }

  @override
  String get placeNotListed =>
      'ليست في القائمة؟ استخدم «حدّد موقعي تلقائياً»، أو اختر أقرب مدينة إليك.';

  @override
  String get gpsOff => 'خدمة الموقع مطفأة في الهاتف. شغّلها ثم حاول مجدداً';

  @override
  String get gpsDenied => 'لم يُسمح بالوصول إلى الموقع';

  @override
  String get gpsDeniedForever =>
      'الوصول إلى الموقع ممنوع. فعّله لأثر من إعدادات الهاتف';

  @override
  String get gpsUnavailable =>
      'تعذّر تحديد الموقع الآن. حاول مجدداً في مكان مكشوف';

  @override
  String get placesCredit =>
      'بيانات المدن والقرى: countries-states-cities-database، برخصة ODbL';

  @override
  String get account => 'الحساب';

  @override
  String get signInGoogle => 'سجّل الدخول بحساب Google';

  @override
  String get signInHint => 'اختياري. التطبيق يعمل كاملاً بدونه';

  @override
  String get signInFailed => 'تعذّر تسجيل الدخول. تأكد من الاتصال وحاول مجدداً';

  @override
  String get signOut => 'خروج';

  @override
  String get adminAdhkar => 'إدارة الأذكار';

  @override
  String get adminOnly => 'يظهر لحساب المطوّر فقط';

  @override
  String get adminAdhkarHint =>
      'ما تحفظه هنا يصل إلى كل المستخدمين عند فتحهم التطبيق. أدخل النص كما في مصدره، واذكر المصدر لكل ذكر.';

  @override
  String get adminNewCollection => 'مجموعة جديدة';

  @override
  String get adminRename => 'تعديل الاسم';

  @override
  String get adminCollectionTitle => 'اسم المجموعة';

  @override
  String get adminAddDhikr => 'ذكر جديد';

  @override
  String get adminEditDhikr => 'تعديل الذكر';

  @override
  String get adminNoAdhkar => 'لا أذكار في هذه المجموعة بعد';

  @override
  String get adminDhikrText => 'نص الذكر';

  @override
  String get adminDhikrRepeat => 'عدد المرات';

  @override
  String get adminDhikrSource => 'المصدر (إلزامي)';

  @override
  String get adminDhikrSourceHint =>
      'مثل: حصن المسلم، رقم 75 — أو تخريج الحديث';

  @override
  String get adminDhikrNote => 'فضله أو ملاحظة (اختياري، من المصدر نفسه)';

  @override
  String get adminDeleteConfirm => 'حذف هذا الذكر؟ يختفي من تطبيقات المستخدمين';

  @override
  String get adminSaved => 'حُفظ ووصل إلى المستخدمين';

  @override
  String get adminForbidden => 'هذه الصفحة لحساب المطوّر فقط';

  @override
  String adminFailed(String reason) {
    return 'لم يُحفظ: $reason';
  }

  @override
  String get adminOffline => 'لم يُحفظ. تأكد من الاتصال بالإنترنت';

  @override
  String adhkarCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ذكراً',
      few: '$count أذكار',
      two: 'ذكران',
      one: 'ذكر واحد',
      zero: 'لا أذكار',
    );
    return '$_temp0';
  }

  @override
  String get adhkarEmpty =>
      'لم تُضف أذكار هذه المجموعة بعد. ستظهر هنا حين يضيفها فريق أثر من مصادر موثّقة.';

  @override
  String get previous => 'السابق';

  @override
  String dhikrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count',
      one: 'بقيت مرة',
    );
    return '$_temp0';
  }

  @override
  String ofTimes(int count) {
    return 'من $count';
  }

  @override
  String get adhkarDone => 'تقبّل الله';

  @override
  String adhkarSaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ذكرت $count مرة',
      few: 'ذكرت $count مرات',
      two: 'ذكرت مرتين',
      one: 'ذكرت مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get backToToday => 'عودة إلى اليوم';

  @override
  String get signInApple => 'سجّل الدخول بـApple';

  @override
  String get syncNow => 'زامن الآن';

  @override
  String get syncRunning => 'تجري المزامنة…';

  @override
  String get syncFailed => 'تعذّرت المزامنة. سنحاول مجدداً تلقائياً';

  @override
  String get syncNever => 'لم تتم مزامنة بعد';

  @override
  String syncedAt(String when) {
    return 'آخر مزامنة: $when';
  }

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String get deleteAccountTitle => 'حذف حسابك؟';

  @override
  String get deleteAccountBody =>
      'يُحذف حسابك وكل ما زامنته من خادم أثر نهائياً، ولا يمكن استرجاعه. ما على هذا الهاتف يبقى كما هو.';

  @override
  String get accountDeleted => 'حُذف حسابك. بياناتك على هذا الهاتف باقية';

  @override
  String get settingsAppearance => 'المظهر والقراءة';

  @override
  String get settingsAppearanceHint =>
      'الألوان وحجم الخط وتباعد الأسطر والتشكيل';

  @override
  String get themeLabel => 'مظهر التطبيق';

  @override
  String get themeSystem => 'حسب الهاتف';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get fontSize => 'حجم الخط';

  @override
  String get lineSpacing => 'تباعد الأسطر';

  @override
  String get spacingCompact => 'متقارب';

  @override
  String get spacingMedium => 'متوسط';

  @override
  String get spacingRelaxed => 'مريح';

  @override
  String get showTashkeel => 'إظهار التشكيل';

  @override
  String get showTashkeelHint =>
      'يُخفى من الأذكار فقط، ولا يُمسّ نص القرآن أبداً.';

  @override
  String get readingPreview =>
      'هَكَذَا تَظْهَرُ الْأَذْكَارُ عِنْدَ قِرَاءَتِهَا';

  @override
  String get hijriAdjust => 'تعديل التاريخ الهجري';

  @override
  String get hijriAdjustHint => 'إن اختلف عن رؤية الهلال في بلدك';

  @override
  String get hijriNoAdjust => 'بلا تعديل';

  @override
  String hijriAdjustDays(int count, String direction) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0 $direction';
  }

  @override
  String get hijriLater => 'للأمام';

  @override
  String get hijriEarlier => 'للخلف';

  @override
  String get afterPrayerReminder => 'تذكير بأذكار ما بعد الصلاة';

  @override
  String get afterPrayerReminderHint => 'بعد ربع ساعة من كل أذان';

  @override
  String get afterPrayerAdhkar => 'أذكار بعد الصلاة';

  @override
  String get adhkarLibrary => 'الأذكار';

  @override
  String get adhkarLibraryEmpty => 'تظهر الأذكار هنا بعد أول اتصال بالإنترنت.';

  @override
  String get favorites => 'المفضلة';

  @override
  String get favoritesEmpty => 'المس النجمة في أي ذكر ليُحفظ هنا.';

  @override
  String get addFavorite => 'أضف إلى المفضلة';

  @override
  String get removeFavorite => 'أزل من المفضلة';

  @override
  String get tasbih => 'المسبحة';

  @override
  String get tasbihOpen => 'مفتوح';

  @override
  String tasbihOf(int count) {
    return 'من $count';
  }

  @override
  String tasbihRounds(int count) {
    return 'الدورات: $count';
  }

  @override
  String tasbihToday(int count) {
    return 'اليوم: $count';
  }

  @override
  String get tasbihUndo => 'تراجع عن واحدة';

  @override
  String get tasbihReset => 'تصفير العدّاد';

  @override
  String get tasbihCount => 'عدد التسبيح';

  @override
  String get tasbihSubhanallah => 'سُبْحَانَ اللَّهِ';

  @override
  String get tasbihAlhamdulillah => 'الْحَمْدُ لِلَّهِ';

  @override
  String get tasbihAllahuakbar => 'اللَّهُ أَكْبَرُ';

  @override
  String get tasbihTahlil => 'لَا إِلَهَ إِلَّا اللَّهُ';

  @override
  String get tasbihIstighfar => 'أَسْتَغْفِرُ اللَّهَ';

  @override
  String get tasbihSalawat => 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ';

  @override
  String get tasbihHawqala => 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ';

  @override
  String get tasbihFree => 'ذكر حر';

  @override
  String get hijriCalendar => 'التقويم الهجري';

  @override
  String get hijriMonths =>
      'محرم|صفر|ربيع الأول|ربيع الآخر|جمادى الأولى|جمادى الآخرة|رجب|شعبان|رمضان|شوال|ذو القعدة|ذو الحجة';

  @override
  String get gregorianMonths =>
      'يناير|فبراير|مارس|أبريل|مايو|يونيو|يوليو|أغسطس|سبتمبر|أكتوبر|نوفمبر|ديسمبر';

  @override
  String get weekdaysFromSaturday => 'سبت|أحد|اثنين|ثلاثاء|أربعاء|خميس|جمعة';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year هـ';
  }

  @override
  String get nextOccasion => 'المناسبة القادمة';

  @override
  String get thisMonth => 'في هذا الشهر';

  @override
  String get noOccasions => 'لا مناسبات في هذا الشهر سوى الأيام البيض';

  @override
  String get occHijriNewYear => 'رأس السنة الهجرية';

  @override
  String get occTasua => 'يوم تاسوعاء';

  @override
  String get occAshura => 'يوم عاشوراء';

  @override
  String get occRamadan => 'بداية رمضان';

  @override
  String get occLastTen => 'العشر الأواخر من رمضان';

  @override
  String get occEidFitr => 'عيد الفطر';

  @override
  String get occDhulHijjahTen => 'عشر ذي الحجة';

  @override
  String get occArafah => 'يوم عرفة';

  @override
  String get occEidAdha => 'عيد الأضحى';

  @override
  String get occTashreeq => 'أيام التشريق';

  @override
  String get whiteDays => 'الأيام البيض';

  @override
  String get quickAccess => 'وصول سريع';

  @override
  String get repeatHint => 'المس مع كل تكرار للصفحة';

  @override
  String repeatedPage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كرّرتها $count مرة',
      few: 'كرّرتها $count مرات',
      two: 'كرّرتها مرتين',
      one: 'كرّرتها مرة واحدة',
      zero: 'لم تكرّرها بعد',
    );
    return '$_temp0';
  }

  @override
  String get repeatLess => 'أنقص واحدة';

  @override
  String get memorizedRepetitions => 'التكرار عند الحفظ';

  @override
  String memorizedAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سُجّل الحفظ بعد $count تكراراً',
      few: 'سُجّل الحفظ بعد $count تكرارات',
      two: 'سُجّل الحفظ بعد تكرارين',
      one: 'سُجّل الحفظ بعد تكرار واحد',
    );
    return '$_temp0';
  }

  @override
  String get circlesTitle => 'حلقات القراءة';

  @override
  String get circlesHint =>
      'اقرأ كتاباً مع أصحابك: أنشئ حلقة لكتاب من رفّك وشارك كودها، فيرى كل عضو أين وصل الآخرون.';

  @override
  String get circlesSignIn =>
      'سجّل الدخول من الإعدادات لتنشئ حلقة أو تنضم إليها.';

  @override
  String get circlesEmpty =>
      'لست في أي حلقة بعد. أنشئ حلقة من صفحة أي كتاب في رفّك، أو انضم بكود.';

  @override
  String get joinCircle => 'انضم بكود';

  @override
  String get circleCode => 'كود الحلقة';

  @override
  String get yourNameInCircle => 'اسمك في الحلقة';

  @override
  String get yourNameInCircleHint => 'يراه أعضاء الحلقة فقط، لا بريدك';

  @override
  String get join => 'انضم';

  @override
  String get createCircle => 'أنشئ حلقة قراءة لهذا الكتاب';

  @override
  String get openCircle => 'افتح حلقة هذا الكتاب';

  @override
  String get circleName => 'اسم الحلقة';

  @override
  String circleDefaultName(String book) {
    return 'حلقة $book';
  }

  @override
  String get create => 'أنشئ';

  @override
  String get circleNotFound => 'لا توجد حلقة بهذا الكود';

  @override
  String get circleError => 'تعذّر الاتصال بالخادم. حاول لاحقاً.';

  @override
  String get circleShare => 'شارك الدعوة';

  @override
  String get circleCopied => 'نُسخ الكود';

  @override
  String circleInvite(String book, String code, String link) {
    return 'انضم إلى حلقة قراءة «$book» في تطبيق أثر: الكتب ← حلقات القراءة ← انضم بكود، واكتب $code\n$link';
  }

  @override
  String get circleLeader => 'قائد الحلقة';

  @override
  String circleMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضواً',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
    );
    return '$_temp0';
  }

  @override
  String get circleYou => 'أنت';

  @override
  String circleAverage(int count) {
    return 'متوسط الحلقة: $count صفحة';
  }

  @override
  String get circleAutoProgress =>
      'يتحدّث موضعك تلقائياً كلما سجّلت قراءة من هذا الكتاب في رفّك.';

  @override
  String get leaveCircle => 'اخرج من الحلقة';

  @override
  String get leaveCircleConfirm =>
      'تخرج من الحلقة، ويبقى الكتاب وقراءتك على رفّك.';

  @override
  String get endCircle => 'أنهِ الحلقة';

  @override
  String get endCircleConfirm => 'تنتهي الحلقة لكل أعضائها ولا يمكن استرجاعها.';

  @override
  String get removeMember => 'أخرجه من الحلقة';

  @override
  String removeMemberConfirm(String name) {
    return 'إخراج $name من الحلقة؟';
  }

  @override
  String get prayerAlarms => 'منبّه الصلوات';

  @override
  String get prayerAlarmsHint => 'إشعار أو اتصال عند الأذان أو قبله';

  @override
  String get prayerAlarmsBody =>
      'يرنّ الاتصال بملء الشاشة حتى والهاتف مقفل. الأوقات تتبع مدينتك وطريقة الحساب كل يوم.';

  @override
  String prayerAlarmTitle(String prayer) {
    return 'صلاة $prayer';
  }

  @override
  String prayerAlarmSoon(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count دقيقة على $title',
      few: 'بقيت $count دقائق على $title',
      two: 'بقيت دقيقتان على $title',
      one: 'بقيت دقيقة على $title',
    );
    return '$_temp0';
  }

  @override
  String get atAdhan => 'عند الأذان';

  @override
  String beforeAdhan(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل الأذان بـ$count دقيقة',
      few: 'قبل الأذان بـ$count دقائق',
      two: 'قبل الأذان بدقيقتين',
      one: 'قبل الأذان بدقيقة',
    );
    return '$_temp0';
  }

  @override
  String prayerAlarmsOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منبّه لـ$count صلاة',
      few: 'منبّه لـ$count صلوات',
      two: 'منبّه لصلاتين',
      one: 'منبّه لصلاة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get manageAwrad => 'إدارة الأوراد';

  @override
  String get manageAwradHint =>
      'أضف ورداً، أو عدّل اسم ورد ووقته وتنبيهه، أو أخفِه.';

  @override
  String get newWird => 'ورد جديد';

  @override
  String get editWird => 'تعديل الورد';

  @override
  String get wirdTitle => 'اسم الورد';

  @override
  String get wirdDetail => 'تفصيل (اختياري)';

  @override
  String get wirdDetailHint => 'مثل: ركعتان، أو حزب واحد';

  @override
  String get wirdPrayer => 'مرتبط بـ';

  @override
  String get wirdWhen => 'متى';

  @override
  String get wirdAtTime => 'عند الوقت';

  @override
  String wirdAfterBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعده بـ$count دقيقة',
      few: 'بعده بـ$count دقائق',
      two: 'بعده بدقيقتين',
      one: 'بعده بدقيقة',
    );
    return '$_temp0';
  }

  @override
  String wirdBeforeBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبله بـ$count دقيقة',
      few: 'قبله بـ$count دقائق',
      two: 'قبله بدقيقتين',
      one: 'قبله بدقيقة',
    );
    return '$_temp0';
  }

  @override
  String get prayerNextFajr => 'الفجر التالي (السَّحَر)';

  @override
  String get hideWird => 'أخفِ الورد';

  @override
  String get hiddenAwrad => 'الأوراد المخفية';

  @override
  String get hiddenAwradHint =>
      'لا تظهر في يومك ولا تُحسب في ثباتك، ويبقى سجلّها. المسها لإظهارها.';

  @override
  String get showWird => 'أظهره';

  @override
  String get wirdSaved => 'حُفظ الورد';

  @override
  String get wirdHidden => 'أُخفي الورد';

  @override
  String get fullScreenOff => 'الاتصال لن يظهر فوق قفل الشاشة';

  @override
  String get fullScreenOffBody =>
      'يرنّ المنبّه لكن الشاشة لا تُفتح حتى تسمح لأثر بالتنبيهات بملء الشاشة.';

  @override
  String get fullScreenAllow => 'اسمح الآن';

  @override
  String ringsAt(String time) {
    return 'يرنّ $time';
  }

  @override
  String get clockTools => 'المنبّه والمؤقت';

  @override
  String get tabAlarms => 'المنبّه';

  @override
  String get tabStopwatch => 'ساعة الإيقاف';

  @override
  String get tabIntervals => 'مؤقت التمارين';

  @override
  String get clockAlarmDefault => 'منبّه';

  @override
  String clockAlarmBody(String time) {
    return 'الساعة $time';
  }

  @override
  String get newAlarm => 'منبّه جديد';

  @override
  String get editAlarm => 'تعديل المنبّه';

  @override
  String get alarmLabel => 'اسم المنبّه (اختياري)';

  @override
  String get alarmOnce => 'مرة واحدة';

  @override
  String get alarmRepeats => 'يتكرر';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get deleteAlarm => 'احذف المنبّه';

  @override
  String get noClockAlarms =>
      'لا منبّهات بعد. أضف منبّهاً لأي ساعة تريدها، مرة واحدة أو في أيام تختارها.';

  @override
  String get ringsToday => 'اليوم';

  @override
  String get ringsTomorrow => 'غداً';

  @override
  String get alarmOffLabel => 'متوقف';

  @override
  String get swStart => 'ابدأ';

  @override
  String get swPause => 'أوقف';

  @override
  String get swResume => 'تابع';

  @override
  String get swReset => 'صفّر';

  @override
  String get swLap => 'لفّة';

  @override
  String swLapN(int n) {
    return 'لفّة $n';
  }

  @override
  String get ivWork => 'العمل';

  @override
  String get ivRest => 'الاستراحة';

  @override
  String get ivRounds => 'الدورات';

  @override
  String ivTotal(String time) {
    return 'المدة كاملة: $time';
  }

  @override
  String ivRoundOf(int round, int rounds) {
    return 'الدورة $round من $rounds';
  }

  @override
  String get ivPhaseWork => 'عمل';

  @override
  String get ivPhaseRest => 'استراحة';

  @override
  String get ivDone => 'انتهى التمرين';

  @override
  String get ivStop => 'أنهِ';

  @override
  String get ivCueRest => 'استراحة';

  @override
  String ivCueRestBody(String time, int round) {
    return 'استراحة $time قبل الدورة $round';
  }

  @override
  String ivCueWork(int round) {
    return 'الدورة $round';
  }

  @override
  String ivCueWorkBody(String time) {
    return 'ابدأ: $time';
  }

  @override
  String ivCueDoneBody(int rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      rounds,
      locale: localeName,
      other: 'أتممت $rounds دورة',
      few: 'أتممت $rounds دورات',
      two: 'أتممت دورتين',
      one: 'أتممت دورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get ivScreenOffHint =>
      'يرنّ الهاتف بضع ثوانٍ عند كل تبديل، ولو أطفأت الشاشة.';
}
