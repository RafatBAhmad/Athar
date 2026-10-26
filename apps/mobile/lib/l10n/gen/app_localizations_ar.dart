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
}
