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
  String get comingSoonTitle => 'قيد البناء';

  @override
  String get comingSoonMushaf =>
      'خريطة المصحف الحية، والتسميع، ومحرك المراجعة.';

  @override
  String get comingSoonTadabbur =>
      'دفتر التدبر المربوط بالآيات، وخريطة المواضيع، والتفاسير الموثقة.';

  @override
  String get comingSoonBooks => 'تتبع القراءة وبطاقات الفوائد.';

  @override
  String get comingSoonInsights =>
      'خريطة السنة، والإيقاع اليومي، وخطة العودة بعد الفتور، ومحاسبة الجمعة.';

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
  String get startPlanHere => 'ابدأ خطة الحفظ من هنا';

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
}
