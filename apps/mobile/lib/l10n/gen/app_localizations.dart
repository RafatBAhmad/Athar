import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'أثر'**
  String get appName;

  /// No description provided for @tabToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get tabToday;

  /// No description provided for @tabMushaf.
  ///
  /// In ar, this message translates to:
  /// **'المصحف'**
  String get tabMushaf;

  /// No description provided for @tabTadabbur.
  ///
  /// In ar, this message translates to:
  /// **'التدبر'**
  String get tabTadabbur;

  /// No description provided for @tabBooks.
  ///
  /// In ar, this message translates to:
  /// **'الكتب'**
  String get tabBooks;

  /// No description provided for @tabInsights.
  ///
  /// In ar, this message translates to:
  /// **'أثري'**
  String get tabInsights;

  /// No description provided for @greetingMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير'**
  String get greetingMorning;

  /// No description provided for @greetingEvening.
  ///
  /// In ar, this message translates to:
  /// **'مساء الخير'**
  String get greetingEvening;

  /// No description provided for @greetingWithName.
  ///
  /// In ar, this message translates to:
  /// **'{greeting}، {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @prayerFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In ar, this message translates to:
  /// **'الشروق'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'الظهر'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In ar, this message translates to:
  /// **'العصر'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'المغرب'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In ar, this message translates to:
  /// **'العشاء'**
  String get prayerIsha;

  /// No description provided for @nextPrayerIn.
  ///
  /// In ar, this message translates to:
  /// **'{prayer} بعد {time}'**
  String nextPrayerIn(String prayer, String time);

  /// No description provided for @consistency.
  ///
  /// In ar, this message translates to:
  /// **'الثبات'**
  String get consistency;

  /// No description provided for @streakDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{ابدأ اليوم، ولو بورد صغير} =1{ثابت منذ يوم واحد} =2{ثابت منذ يومين} few{ثابت منذ {count} أيام} other{ثابت منذ {count} يوماً}}'**
  String streakDays(int count);

  /// No description provided for @doneOfPlanned.
  ///
  /// In ar, this message translates to:
  /// **'أنجزت {done} من {planned} أوراد اليوم.'**
  String doneOfPlanned(int done, int planned);

  /// No description provided for @todayAwrad.
  ///
  /// In ar, this message translates to:
  /// **'ورد اليوم'**
  String get todayAwrad;

  /// No description provided for @memorizationPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة الحفظ اليوم'**
  String get memorizationPlan;

  /// No description provided for @planNew.
  ///
  /// In ar, this message translates to:
  /// **'حفظ جديد'**
  String get planNew;

  /// No description provided for @planNear.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة قريبة'**
  String get planNear;

  /// No description provided for @planFar.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة بعيدة'**
  String get planFar;

  /// No description provided for @planEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تبدأ خطة الحفظ بعد'**
  String get planEmpty;

  /// No description provided for @planStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من المصحف'**
  String get planStart;

  /// No description provided for @pagesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا شيء} =1{صفحة} =2{صفحتان} few{{count} صفحات} other{{count} صفحة}}'**
  String pagesCount(int count);

  /// No description provided for @slotBeforeFajr.
  ///
  /// In ar, this message translates to:
  /// **'قبل الفجر'**
  String get slotBeforeFajr;

  /// No description provided for @slotAfter.
  ///
  /// In ar, this message translates to:
  /// **'بعد {prayer}'**
  String slotAfter(String prayer);

  /// No description provided for @slotDuha.
  ///
  /// In ar, this message translates to:
  /// **'الضحى'**
  String get slotDuha;

  /// No description provided for @wirdDoneToast.
  ///
  /// In ar, this message translates to:
  /// **'بارك الله فيك'**
  String get wirdDoneToast;

  /// No description provided for @wirdUndone.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي التعليم'**
  String get wirdUndone;

  /// No description provided for @undo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get undo;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @settingsLocation.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get settingsLocation;

  /// No description provided for @settingsMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة حساب أوقات الصلاة'**
  String get settingsMethod;

  /// No description provided for @settingsMadhab.
  ///
  /// In ar, this message translates to:
  /// **'حساب العصر'**
  String get settingsMadhab;

  /// No description provided for @madhabShafi.
  ///
  /// In ar, this message translates to:
  /// **'الجمهور (الشافعي والمالكي والحنبلي)'**
  String get madhabShafi;

  /// No description provided for @madhabHanafi.
  ///
  /// In ar, this message translates to:
  /// **'الحنفي'**
  String get madhabHanafi;

  /// No description provided for @settingsName.
  ///
  /// In ar, this message translates to:
  /// **'اسمك'**
  String get settingsName;

  /// No description provided for @mushafTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة المصحف'**
  String get mushafTitle;

  /// No description provided for @mushafSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'604 صفحة · كل صف جزء'**
  String get mushafSubtitle;

  /// No description provided for @statMemorized.
  ///
  /// In ar, this message translates to:
  /// **'محفوظ'**
  String get statMemorized;

  /// No description provided for @statJuz.
  ///
  /// In ar, this message translates to:
  /// **'جزء'**
  String get statJuz;

  /// No description provided for @statDue.
  ///
  /// In ar, this message translates to:
  /// **'تستحق المراجعة'**
  String get statDue;

  /// No description provided for @statPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة'**
  String get statPage;

  /// No description provided for @statNext.
  ///
  /// In ar, this message translates to:
  /// **'الحفظ القادم'**
  String get statNext;

  /// No description provided for @legendStrong.
  ///
  /// In ar, this message translates to:
  /// **'قوي'**
  String get legendStrong;

  /// No description provided for @legendFading.
  ///
  /// In ar, this message translates to:
  /// **'يبهت'**
  String get legendFading;

  /// No description provided for @legendNotYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ'**
  String get legendNotYet;

  /// No description provided for @mapHint.
  ///
  /// In ar, this message translates to:
  /// **'المس أي صفحة لتفاصيلها، والمس رقم الجزء لتسجيله كاملاً.'**
  String get mapHint;

  /// No description provided for @pageLabel.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {page}'**
  String pageLabel(int page);

  /// No description provided for @juzLabel.
  ///
  /// In ar, this message translates to:
  /// **'الجزء {juz}'**
  String juzLabel(int juz);

  /// No description provided for @pageAndJuz.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {page} · الجزء {juz}'**
  String pageAndJuz(int page, int juz);

  /// No description provided for @strength.
  ///
  /// In ar, this message translates to:
  /// **'قوة الحفظ'**
  String get strength;

  /// No description provided for @lastReview.
  ///
  /// In ar, this message translates to:
  /// **'آخر مراجعة'**
  String get lastReview;

  /// No description provided for @nextReview.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة القادمة'**
  String get nextReview;

  /// No description provided for @reviewsCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المراجعات'**
  String get reviewsCount;

  /// No description provided for @dueNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get dueNow;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;

  /// No description provided for @inDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{غداً} =2{بعد يومين} few{بعد {count} أيام} other{بعد {count} يوماً}}'**
  String inDays(int count);

  /// No description provided for @daysAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{اليوم} =1{أمس} =2{قبل يومين} few{قبل {count} أيام} other{قبل {count} يوماً}}'**
  String daysAgo(int count);

  /// No description provided for @notMemorized.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحفظ بعد.'**
  String get notMemorized;

  /// No description provided for @openPage.
  ///
  /// In ar, this message translates to:
  /// **'افتح الصفحة'**
  String get openPage;

  /// No description provided for @markMemorized.
  ///
  /// In ar, this message translates to:
  /// **'حفظتها اليوم'**
  String get markMemorized;

  /// No description provided for @recordJuzTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل تحفظ الجزء {juz} من قبل؟'**
  String recordJuzTitle(int juz);

  /// No description provided for @recordJuzBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّله كاملاً حتى تُجدوَل مراجعته بدل حفظه من جديد. اختر مدى ثباته:'**
  String get recordJuzBody;

  /// No description provided for @strengthStrong.
  ///
  /// In ar, this message translates to:
  /// **'ثابت جداً'**
  String get strengthStrong;

  /// No description provided for @strengthMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get strengthMedium;

  /// No description provided for @strengthWeak.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج مراجعة'**
  String get strengthWeak;

  /// No description provided for @recordedJuz.
  ///
  /// In ar, this message translates to:
  /// **'سُجّل الجزء {juz}'**
  String recordedJuz(int juz);

  /// No description provided for @howWasReview.
  ///
  /// In ar, this message translates to:
  /// **'كيف كانت المراجعة؟'**
  String get howWasReview;

  /// No description provided for @gradeAgain.
  ///
  /// In ar, this message translates to:
  /// **'نسيتها'**
  String get gradeAgain;

  /// No description provided for @gradeHard.
  ///
  /// In ar, this message translates to:
  /// **'بصعوبة'**
  String get gradeHard;

  /// No description provided for @gradeGood.
  ///
  /// In ar, this message translates to:
  /// **'جيدة'**
  String get gradeGood;

  /// No description provided for @gradeEasy.
  ///
  /// In ar, this message translates to:
  /// **'متقنة'**
  String get gradeEasy;

  /// No description provided for @reviewLogged.
  ///
  /// In ar, this message translates to:
  /// **'سُجّلت المراجعة. القادمة {when}'**
  String reviewLogged(String when);

  /// No description provided for @memorizedLogged.
  ///
  /// In ar, this message translates to:
  /// **'مبارك، أُضيفت الصفحة لحفظك'**
  String get memorizedLogged;

  /// No description provided for @hideText.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء الآيات'**
  String get hideText;

  /// No description provided for @showText.
  ///
  /// In ar, this message translates to:
  /// **'إظهار الآيات'**
  String get showText;

  /// No description provided for @tapToReveal.
  ///
  /// In ar, this message translates to:
  /// **'المس الآية لإظهارها'**
  String get tapToReveal;

  /// No description provided for @logReview.
  ///
  /// In ar, this message translates to:
  /// **'سجّل مراجعة'**
  String get logReview;

  /// No description provided for @loadingQuran.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحميل المصحف'**
  String get loadingQuran;

  /// No description provided for @planSettings.
  ///
  /// In ar, this message translates to:
  /// **'خطة الحفظ'**
  String get planSettings;

  /// No description provided for @planDirection.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه الحفظ'**
  String get planDirection;

  /// No description provided for @dirBackward.
  ///
  /// In ar, this message translates to:
  /// **'من الناس إلى الفاتحة'**
  String get dirBackward;

  /// No description provided for @dirForward.
  ///
  /// In ar, this message translates to:
  /// **'من الفاتحة إلى الناس'**
  String get dirForward;

  /// No description provided for @planPerDay.
  ///
  /// In ar, this message translates to:
  /// **'صفحات الحفظ الجديد يومياً'**
  String get planPerDay;

  /// No description provided for @planNextPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة القادمة: {page}'**
  String planNextPage(int page);

  /// No description provided for @aboutSources.
  ///
  /// In ar, this message translates to:
  /// **'مصدر النص القرآني'**
  String get aboutSources;

  /// No description provided for @tanzilCredit.
  ///
  /// In ar, this message translates to:
  /// **'نص المصحف من مشروع تنزيل (tanzil.net)، الرسم العثماني، الإصدار 1.1، مستخدم كما هو دون أي تعديل.'**
  String get tanzilCredit;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @insightsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أثري'**
  String get insightsTitle;

  /// No description provided for @last30Days.
  ///
  /// In ar, this message translates to:
  /// **'آخر 30 يوماً'**
  String get last30Days;

  /// No description provided for @scoreStrong.
  ///
  /// In ar, this message translates to:
  /// **'ثبات قوي'**
  String get scoreStrong;

  /// No description provided for @scoreMedium.
  ///
  /// In ar, this message translates to:
  /// **'ثبات متوسط'**
  String get scoreMedium;

  /// No description provided for @scoreStarting.
  ///
  /// In ar, this message translates to:
  /// **'بداية الطريق'**
  String get scoreStarting;

  /// No description provided for @scoreMeaning.
  ///
  /// In ar, this message translates to:
  /// **'يقيس انتظامك لا كثرة عملك.'**
  String get scoreMeaning;

  /// No description provided for @trendUp.
  ///
  /// In ar, this message translates to:
  /// **'أعلى من الشهر الماضي {points, plural, =1{بنقطة واحدة} =2{بنقطتين} few{بـ {points} نقاط} other{بـ {points} نقطة}}.'**
  String trendUp(int points);

  /// No description provided for @trendDown.
  ///
  /// In ar, this message translates to:
  /// **'أقل من الشهر الماضي {points, plural, =1{بنقطة واحدة} =2{بنقطتين} few{بـ {points} نقاط} other{بـ {points} نقطة}}.'**
  String trendDown(int points);

  /// No description provided for @trendSame.
  ///
  /// In ar, this message translates to:
  /// **'مثل الشهر الماضي.'**
  String get trendSame;

  /// No description provided for @yearTitle.
  ///
  /// In ar, this message translates to:
  /// **'سنتك في مربعات'**
  String get yearTitle;

  /// No description provided for @yearSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل مربع يوم'**
  String get yearSubtitle;

  /// No description provided for @less.
  ///
  /// In ar, this message translates to:
  /// **'أقل'**
  String get less;

  /// No description provided for @more.
  ///
  /// In ar, this message translates to:
  /// **'أكثر'**
  String get more;

  /// No description provided for @notEnoughData.
  ///
  /// In ar, this message translates to:
  /// **'تكتمل تحليلاتك بعد أسبوع من الاستخدام. بقي {days, plural, =1{يوم} =2{يومان} few{{days} أيام} other{{days} يوماً}}.'**
  String notEnoughData(int days);

  /// No description provided for @lapseOngoingTitle.
  ///
  /// In ar, this message translates to:
  /// **'عُد بخطوة صغيرة'**
  String get lapseOngoingTitle;

  /// No description provided for @lapseOngoingBody.
  ///
  /// In ar, this message translates to:
  /// **'انقطعت {days, plural, =1{يوماً} =2{يومين} few{{days} أيام} other{{days} يوماً}}. لا بأس، المهم أن تعود. هذه خطة صغيرة:'**
  String lapseOngoingBody(int days);

  /// No description provided for @lapseRecoveredTitle.
  ///
  /// In ar, this message translates to:
  /// **'عُدت بعد فتور'**
  String get lapseRecoveredTitle;

  /// No description provided for @lapseRecoveredBody.
  ///
  /// In ar, this message translates to:
  /// **'انقطعت {days, plural, =1{يوماً} =2{يومين} few{{days} أيام} other{{days} يوماً}} ({from} – {to})، ثم عدت. الحمد لله.'**
  String lapseRecoveredBody(int days, String from, String to);

  /// No description provided for @reentryStep1.
  ///
  /// In ar, this message translates to:
  /// **'الأيام 1–3: {wird} فقط'**
  String reentryStep1(String wird);

  /// No description provided for @reentryStep2.
  ///
  /// In ar, this message translates to:
  /// **'الأيام 4–7: أضف {wird}'**
  String reentryStep2(String wird);

  /// No description provided for @reentryStep3.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع الثاني: العودة لوردك كاملاً'**
  String get reentryStep3;

  /// No description provided for @reentryStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get reentryStart;

  /// No description provided for @rhythmTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاعك اليومي'**
  String get rhythmTitle;

  /// No description provided for @rhythmSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'نسبة ما أنجزته في كل وقت'**
  String get rhythmSubtitle;

  /// No description provided for @windowAfterFajr.
  ///
  /// In ar, this message translates to:
  /// **'بعد الفجر'**
  String get windowAfterFajr;

  /// No description provided for @windowDuha.
  ///
  /// In ar, this message translates to:
  /// **'الضحى'**
  String get windowDuha;

  /// No description provided for @windowAfterDhuhr.
  ///
  /// In ar, this message translates to:
  /// **'بعد الظهر'**
  String get windowAfterDhuhr;

  /// No description provided for @windowAfterAsr.
  ///
  /// In ar, this message translates to:
  /// **'بعد العصر'**
  String get windowAfterAsr;

  /// No description provided for @windowAfterMaghrib.
  ///
  /// In ar, this message translates to:
  /// **'بعد المغرب'**
  String get windowAfterMaghrib;

  /// No description provided for @windowAfterIsha.
  ///
  /// In ar, this message translates to:
  /// **'بعد العشاء'**
  String get windowAfterIsha;

  /// No description provided for @windowSuhoor.
  ///
  /// In ar, this message translates to:
  /// **'السَّحَر'**
  String get windowSuhoor;

  /// No description provided for @notesTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات عنك'**
  String get notesTitle;

  /// No description provided for @noteBestWindow.
  ///
  /// In ar, this message translates to:
  /// **'أقوى أوقاتك {window} ({percent}%).'**
  String noteBestWindow(String window, int percent);

  /// No description provided for @noteWeakWindow.
  ///
  /// In ar, this message translates to:
  /// **'أضعف أوقاتك {window}. جرّب نقل ورد منه إلى وقت أقوى.'**
  String noteWeakWindow(String window);

  /// No description provided for @noteWeakDay.
  ///
  /// In ar, this message translates to:
  /// **'نشاطك يضعف يوم {day}. هل تجعل ورد هذا اليوم أخف؟'**
  String noteWeakDay(String day);

  /// No description provided for @noteRamadan.
  ///
  /// In ar, this message translates to:
  /// **'بقي معك بعد رمضان {percent}% من مستواك فيه. أكثر ما ثبتّ عليه: {wird}.'**
  String noteRamadan(int percent, String wird);

  /// No description provided for @noteBestStreak.
  ///
  /// In ar, this message translates to:
  /// **'أطول ثبات لك: {days, plural, =1{يوم واحد} =2{يومان} few{{days} أيام} other{{days} يوماً}}.'**
  String noteBestStreak(int days);

  /// No description provided for @noNotesYet.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الملاحظات بعد أسابيع من الاستخدام.'**
  String get noNotesYet;

  /// No description provided for @fridayTitle.
  ///
  /// In ar, this message translates to:
  /// **'محاسبة الجمعة'**
  String get fridayTitle;

  /// No description provided for @fridaySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة هادئة لأسبوعك'**
  String get fridaySubtitle;

  /// No description provided for @fridayAwrad.
  ///
  /// In ar, this message translates to:
  /// **'أوراد أنجزتها'**
  String get fridayAwrad;

  /// No description provided for @fridayMemorized.
  ///
  /// In ar, this message translates to:
  /// **'صفحات حفظ جديد'**
  String get fridayMemorized;

  /// No description provided for @fridayReviewed.
  ///
  /// In ar, this message translates to:
  /// **'مراجعات'**
  String get fridayReviewed;

  /// No description provided for @fridayMissed.
  ///
  /// In ar, this message translates to:
  /// **'أكثر ما فاتك'**
  String get fridayMissed;

  /// No description provided for @fridayLastIntention.
  ///
  /// In ar, this message translates to:
  /// **'نيّتك السابقة'**
  String get fridayLastIntention;

  /// No description provided for @fridayIntention.
  ///
  /// In ar, this message translates to:
  /// **'نيّتك للأسبوع القادم'**
  String get fridayIntention;

  /// No description provided for @fridayIntentionHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب نيّتك'**
  String get fridayIntentionHint;

  /// No description provided for @fridaySave.
  ///
  /// In ar, this message translates to:
  /// **'احفظ النية'**
  String get fridaySave;

  /// No description provided for @fridaySaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت نيتك. أعانك الله عليها'**
  String get fridaySaved;

  /// No description provided for @intention1.
  ///
  /// In ar, this message translates to:
  /// **'قيام ثلاث ليالٍ'**
  String get intention1;

  /// No description provided for @intention2.
  ///
  /// In ar, this message translates to:
  /// **'صفحتان حفظ جديد'**
  String get intention2;

  /// No description provided for @intention3.
  ///
  /// In ar, this message translates to:
  /// **'أذكار الصباح والمساء كل يوم'**
  String get intention3;

  /// No description provided for @intention4.
  ///
  /// In ar, this message translates to:
  /// **'صدقة يوم الاثنين'**
  String get intention4;

  /// No description provided for @ofCount.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total}'**
  String ofCount(int done, int total);

  /// No description provided for @timesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مرة} =2{مرتان} few{{count} مرات} other{{count} مرة}}'**
  String timesCount(int count);

  /// No description provided for @alarmTitle.
  ///
  /// In ar, this message translates to:
  /// **'التنبيه'**
  String get alarmTitle;

  /// No description provided for @alarmNone.
  ///
  /// In ar, this message translates to:
  /// **'بدون تنبيه'**
  String get alarmNone;

  /// No description provided for @alarmNotification.
  ///
  /// In ar, this message translates to:
  /// **'إشعار'**
  String get alarmNotification;

  /// No description provided for @alarmNotificationHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار عادي في وقت الورد'**
  String get alarmNotificationHint;

  /// No description provided for @alarmCall.
  ///
  /// In ar, this message translates to:
  /// **'منبّه كالاتصال'**
  String get alarmCall;

  /// No description provided for @alarmCallHint.
  ///
  /// In ar, this message translates to:
  /// **'يرنّ بملء الشاشة حتى لو كان الهاتف مقفلاً، والإجابة تفتح الورد مباشرة'**
  String get alarmCallHint;

  /// No description provided for @alarmPreview.
  ///
  /// In ar, this message translates to:
  /// **'جرّبه الآن'**
  String get alarmPreview;

  /// No description provided for @alarmPreviewSent.
  ///
  /// In ar, this message translates to:
  /// **'سيصلك بعد 5 ثوانٍ. أقفل الشاشة لترى شكله'**
  String get alarmPreviewSent;

  /// No description provided for @alarmDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالإشعارات. فعّلها من إعدادات الهاتف'**
  String get alarmDenied;

  /// No description provided for @alarmBody.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت {title}'**
  String alarmBody(String title);

  /// No description provided for @callKicker.
  ///
  /// In ar, this message translates to:
  /// **'أثر · منبّه ورد'**
  String get callKicker;

  /// No description provided for @callAnswer.
  ///
  /// In ar, this message translates to:
  /// **'أجب'**
  String get callAnswer;

  /// No description provided for @callLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get callLater;

  /// No description provided for @callSnoozed.
  ///
  /// In ar, this message translates to:
  /// **'سيذكّرك بعد 10 دقائق'**
  String get callSnoozed;

  /// No description provided for @focusKicker.
  ///
  /// In ar, this message translates to:
  /// **'حان وقت'**
  String get focusKicker;

  /// No description provided for @focusDone.
  ///
  /// In ar, this message translates to:
  /// **'أنجزته'**
  String get focusDone;

  /// No description provided for @focusOpenReview.
  ///
  /// In ar, this message translates to:
  /// **'افتح صفحة المراجعة'**
  String get focusOpenReview;

  /// No description provided for @focusOpenMushaf.
  ///
  /// In ar, this message translates to:
  /// **'افتح المصحف'**
  String get focusOpenMushaf;

  /// No description provided for @focusBack.
  ///
  /// In ar, this message translates to:
  /// **'ليس الآن'**
  String get focusBack;

  /// No description provided for @welcomeTagline.
  ///
  /// In ar, this message translates to:
  /// **'وردٌ صغير كل يوم، يصنع أثراً كبيراً.'**
  String get welcomeTagline;

  /// No description provided for @welcomePoint1.
  ///
  /// In ar, this message translates to:
  /// **'أوراد مرتبطة بأوقات الصلاة، تتحرك معها طوال السنة'**
  String get welcomePoint1;

  /// No description provided for @welcomePoint2.
  ///
  /// In ar, this message translates to:
  /// **'خريطة حية لحفظك، تذكّرك بما يحتاج مراجعة'**
  String get welcomePoint2;

  /// No description provided for @welcomePoint3.
  ///
  /// In ar, this message translates to:
  /// **'تحليلات تقيس ثباتك، وتعينك على العودة بعد الفتور'**
  String get welcomePoint3;

  /// No description provided for @welcomeStart.
  ///
  /// In ar, this message translates to:
  /// **'لنبدأ'**
  String get welcomeStart;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @back.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get back;

  /// No description provided for @onbAboutYou.
  ///
  /// In ar, this message translates to:
  /// **'عرّفنا بك'**
  String get onbAboutYou;

  /// No description provided for @onbNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسمك (اختياري)'**
  String get onbNameHint;

  /// No description provided for @onbCity.
  ///
  /// In ar, this message translates to:
  /// **'مدينتك، لحساب أوقات الصلاة'**
  String get onbCity;

  /// No description provided for @onbAwradTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر أورادك'**
  String get onbAwradTitle;

  /// No description provided for @onbAwradBody.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بالقليل الذي تستطيع المداومة عليه. يمكنك التعديل لاحقاً. المس الجرس لاختيار التنبيه.'**
  String get onbAwradBody;

  /// No description provided for @onbMemoTitle.
  ///
  /// In ar, this message translates to:
  /// **'وماذا تحفظ الآن؟'**
  String get onbMemoTitle;

  /// No description provided for @onbMemoNone.
  ///
  /// In ar, this message translates to:
  /// **'لم أبدأ بعد'**
  String get onbMemoNone;

  /// No description provided for @onbMemoNoneHint.
  ///
  /// In ar, this message translates to:
  /// **'نبدأ معك من سورة الناس، صفحة كل يوم'**
  String get onbMemoNoneHint;

  /// No description provided for @onbMemoAmma.
  ///
  /// In ar, this message translates to:
  /// **'أحفظ جزء عمّ'**
  String get onbMemoAmma;

  /// No description provided for @onbMemoAmmaHint.
  ///
  /// In ar, this message translates to:
  /// **'نسجله محفوظاً ونجدول مراجعته، ونكمل من جزء تبارك'**
  String get onbMemoAmmaHint;

  /// No description provided for @onbMemoMore.
  ///
  /// In ar, this message translates to:
  /// **'أحفظ أكثر'**
  String get onbMemoMore;

  /// No description provided for @onbMemoMoreHint.
  ///
  /// In ar, this message translates to:
  /// **'سجّل ما تحفظه جزءاً جزءاً من خريطة المصحف'**
  String get onbMemoMoreHint;

  /// No description provided for @onbFinish.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ رحلتك'**
  String get onbFinish;

  /// No description provided for @planDirectionHint.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ الحفظ الجديد من أول صفحة لم تحفظها من هذا الطرف'**
  String get planDirectionHint;

  /// No description provided for @newStartsAt.
  ///
  /// In ar, this message translates to:
  /// **'حفظك الجديد يبدأ من الصفحة {page}، فالحفظ يمضي من الناس أو من الفاتحة'**
  String newStartsAt(int page);

  /// No description provided for @knewPageBefore.
  ///
  /// In ar, this message translates to:
  /// **'أحفظ هذه الصفحة من قبل'**
  String get knewPageBefore;

  /// No description provided for @onbMemoDirTitle.
  ///
  /// In ar, this message translates to:
  /// **'من أين تبدأ الحفظ؟'**
  String get onbMemoDirTitle;

  /// No description provided for @onbFromNas.
  ///
  /// In ar, this message translates to:
  /// **'من سورة الناس'**
  String get onbFromNas;

  /// No description provided for @onbFromNasHint.
  ///
  /// In ar, this message translates to:
  /// **'جزء عمّ أولاً ثم ما قبله، وهي الطريقة الأشيع'**
  String get onbFromNasHint;

  /// No description provided for @onbFromFatiha.
  ///
  /// In ar, this message translates to:
  /// **'من سورة الفاتحة'**
  String get onbFromFatiha;

  /// No description provided for @onbFromFatihaHint.
  ///
  /// In ar, this message translates to:
  /// **'على ترتيب المصحف من البقرة فما بعدها'**
  String get onbFromFatihaHint;

  /// No description provided for @onbMemoNoneHintFwd.
  ///
  /// In ar, this message translates to:
  /// **'نبدأ معك من سورة الفاتحة، صفحة كل يوم'**
  String get onbMemoNoneHintFwd;

  /// No description provided for @onbMemoJuz1.
  ///
  /// In ar, this message translates to:
  /// **'أحفظ الجزء الأول'**
  String get onbMemoJuz1;

  /// No description provided for @onbMemoJuz1Hint.
  ///
  /// In ar, this message translates to:
  /// **'نسجله محفوظاً ونجدول مراجعته، ونكمل من الجزء الثاني'**
  String get onbMemoJuz1Hint;

  /// No description provided for @newNote.
  ///
  /// In ar, this message translates to:
  /// **'تدبّر جديد'**
  String get newNote;

  /// No description provided for @editNote.
  ///
  /// In ar, this message translates to:
  /// **'تعديل التدبر'**
  String get editNote;

  /// No description provided for @tadabburSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تدبّر واحد} =2{تدبّران} few{{count} تدبّرات} other{{count} تدبّراً}} مع الآيات'**
  String tadabburSubtitle(int count);

  /// No description provided for @searchNotes.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في تدبّراتك'**
  String get searchNotes;

  /// No description provided for @themesTitle.
  ///
  /// In ar, this message translates to:
  /// **'خريطة المواضيع'**
  String get themesTitle;

  /// No description provided for @themesHint.
  ///
  /// In ar, this message translates to:
  /// **'الأكبر أكثر تكراراً، والخط يجمع موضوعين التقيا في آية. المس موضوعاً لتصفية التدبرات.'**
  String get themesHint;

  /// No description provided for @allNotes.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allNotes;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا نتائج'**
  String get noResults;

  /// No description provided for @emptyJournalTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ دفتر تدبّرك'**
  String get emptyJournalTitle;

  /// No description provided for @emptyJournalBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر آية استوقفتك، واكتب ما فهمته منها وكيف ستعمل بها، وصنّفها بموضوع. يمكنك أيضاً لمس رقم أي آية وأنت تقرأ في المصحف.'**
  String get emptyJournalBody;

  /// No description provided for @composerSurah.
  ///
  /// In ar, this message translates to:
  /// **'السورة'**
  String get composerSurah;

  /// No description provided for @composerFrom.
  ///
  /// In ar, this message translates to:
  /// **'من آية'**
  String get composerFrom;

  /// No description provided for @composerTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى آية'**
  String get composerTo;

  /// No description provided for @composerHint.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي استوقفك في هذه الآيات؟ وكيف ستعمل بها؟'**
  String get composerHint;

  /// No description provided for @composerTags.
  ///
  /// In ar, this message translates to:
  /// **'المواضيع'**
  String get composerTags;

  /// No description provided for @composerTagsHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف موضوعاً، مثل: الصبر'**
  String get composerTagsHint;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @deleteNote.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteNote;

  /// No description provided for @deleteNoteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذا التدبر من دفترك؟'**
  String get deleteNoteConfirm;

  /// No description provided for @noteSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ تدبّرك'**
  String get noteSaved;

  /// No description provided for @noteDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف التدبر'**
  String get noteDeleted;

  /// No description provided for @openInMushaf.
  ///
  /// In ar, this message translates to:
  /// **'افتحها في المصحف'**
  String get openInMushaf;

  /// No description provided for @relatedNotes.
  ///
  /// In ar, this message translates to:
  /// **'تدبّرات تشاركها الموضوع'**
  String get relatedNotes;

  /// No description provided for @ayahRef.
  ///
  /// In ar, this message translates to:
  /// **'{surah} {ayah}'**
  String ayahRef(String surah, int ayah);

  /// No description provided for @ayahRange.
  ///
  /// In ar, this message translates to:
  /// **'{surah} {from}–{to}'**
  String ayahRange(String surah, int from, int to);

  /// No description provided for @searchSurah.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن سورة'**
  String get searchSurah;

  /// No description provided for @ayatCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{آية} =2{آيتان} few{{count} آيات} other{{count} آية}}'**
  String ayatCount(int count);

  /// No description provided for @reflectOnAyah.
  ///
  /// In ar, this message translates to:
  /// **'تدبّر الآية {ayah}'**
  String reflectOnAyah(int ayah);

  /// No description provided for @notesOnAyah.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{لك تدبّر واحد عليها} =2{لك تدبّران عليها} few{لك {count} تدبّرات عليها} other{لك {count} تدبّراً عليها}}'**
  String notesOnAyah(int count);

  /// No description provided for @writeReflection.
  ///
  /// In ar, this message translates to:
  /// **'اكتب تدبّراً'**
  String get writeReflection;

  /// No description provided for @addBook.
  ///
  /// In ar, this message translates to:
  /// **'أضف كتاباً'**
  String get addBook;

  /// No description provided for @readingNow.
  ///
  /// In ar, this message translates to:
  /// **'أقرأ الآن'**
  String get readingNow;

  /// No description provided for @finishedBooks.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{أتممت كتاباً} =2{أتممت كتابين} few{أتممت {count} كتب} other{أتممت {count} كتاباً}}'**
  String finishedBooks(int count);

  /// No description provided for @setAside.
  ///
  /// In ar, this message translates to:
  /// **'مؤجّلة'**
  String get setAside;

  /// No description provided for @emptyShelfTitle.
  ///
  /// In ar, this message translates to:
  /// **'رفّك فارغ'**
  String get emptyShelfTitle;

  /// No description provided for @emptyShelfBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف الكتاب الذي تقرؤه، وسجّل صفحاتك كل يوم، واحفظ فوائده لتراجعها حتى تثبت. تسجيل القراءة يُتم وِرد القراءة تلقائياً.'**
  String get emptyShelfBody;

  /// No description provided for @pagesThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'صفحة هذا الأسبوع'**
  String get pagesThisWeek;

  /// No description provided for @daysReadThisWeek.
  ///
  /// In ar, this message translates to:
  /// **'أيام قرأت فيها'**
  String get daysReadThisWeek;

  /// No description provided for @pagesThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'صفحة في 30 يوماً'**
  String get pagesThisMonth;

  /// No description provided for @benefitsDue.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فائدة واحدة للمراجعة} =2{فائدتان للمراجعة} few{{count} فوائد للمراجعة} other{{count} فائدة للمراجعة}}'**
  String benefitsDue(int count);

  /// No description provided for @benefitsDueHint.
  ///
  /// In ar, this message translates to:
  /// **'تذكّرها قبل أن تراها، فهكذا تثبت'**
  String get benefitsDueHint;

  /// No description provided for @pagesOf.
  ///
  /// In ar, this message translates to:
  /// **'{read} من {total} صفحة'**
  String pagesOf(int read, int total);

  /// No description provided for @finishIn.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تُتمه غداً} =2{تُتمه بعد يومين} few{تُتمه بعد {count} أيام} other{تُتمه بعد {count} يوماً}}'**
  String finishIn(int count);

  /// No description provided for @bookTitle.
  ///
  /// In ar, this message translates to:
  /// **'عنوان الكتاب'**
  String get bookTitle;

  /// No description provided for @bookAuthor.
  ///
  /// In ar, this message translates to:
  /// **'المؤلف (اختياري)'**
  String get bookAuthor;

  /// No description provided for @bookPages.
  ///
  /// In ar, this message translates to:
  /// **'عدد الصفحات'**
  String get bookPages;

  /// No description provided for @logPagesToday.
  ///
  /// In ar, this message translates to:
  /// **'كم صفحة قرأت اليوم؟'**
  String get logPagesToday;

  /// No description provided for @readingLogged.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{سُجّلت صفحة} =2{سُجّلت صفحتان} few{سُجّلت {count} صفحات} other{سُجّلت {count} صفحة}}'**
  String readingLogged(int count);

  /// No description provided for @pagesLabel.
  ///
  /// In ar, this message translates to:
  /// **'الصفحات'**
  String get pagesLabel;

  /// No description provided for @benefitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفوائد'**
  String get benefitsTitle;

  /// No description provided for @addBenefit.
  ///
  /// In ar, this message translates to:
  /// **'فائدة'**
  String get addBenefit;

  /// No description provided for @benefitsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'سجّل ما استفدته، وسنذكّرك به على فترات متباعدة حتى يثبت.'**
  String get benefitsEmpty;

  /// No description provided for @addBenefitHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتبها بكلماتك. السؤال يساعدك على استرجاعها قبل أن تراها.'**
  String get addBenefitHint;

  /// No description provided for @benefitText.
  ///
  /// In ar, this message translates to:
  /// **'الفائدة'**
  String get benefitText;

  /// No description provided for @benefitQuestion.
  ///
  /// In ar, this message translates to:
  /// **'سؤال تتذكرها به (اختياري)'**
  String get benefitQuestion;

  /// No description provided for @benefitPage.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة (اختياري)'**
  String get benefitPage;

  /// No description provided for @pageN.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {page}'**
  String pageN(int page);

  /// No description provided for @setBookAside.
  ///
  /// In ar, this message translates to:
  /// **'أجّل هذا الكتاب'**
  String get setBookAside;

  /// No description provided for @reviewBenefits.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الفوائد'**
  String get reviewBenefits;

  /// No description provided for @benefitsAllDone.
  ///
  /// In ar, this message translates to:
  /// **'راجعت كل فوائد اليوم'**
  String get benefitsAllDone;

  /// No description provided for @benefitsReviewedCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا شيء مستحق الآن} =1{راجعت فائدة واحدة} =2{راجعت فائدتين} few{راجعت {count} فوائد} other{راجعت {count} فائدة}}'**
  String benefitsReviewedCount(int count);

  /// No description provided for @benefitsLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بقيت فائدة واحدة} =2{بقيت فائدتان} few{بقيت {count} فوائد} other{بقيت {count} فائدة}}'**
  String benefitsLeft(int count);

  /// No description provided for @benefitRecallPrompt.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تذكر من فائدة هذا الموضع؟'**
  String get benefitRecallPrompt;

  /// No description provided for @tapToShowBenefit.
  ///
  /// In ar, this message translates to:
  /// **'تذكّرها أولاً، ثم المس البطاقة'**
  String get tapToShowBenefit;

  /// No description provided for @showBenefit.
  ///
  /// In ar, this message translates to:
  /// **'أظهر الفائدة'**
  String get showBenefit;

  /// No description provided for @forgotIt.
  ///
  /// In ar, this message translates to:
  /// **'نسيتها'**
  String get forgotIt;

  /// No description provided for @rememberedIt.
  ///
  /// In ar, this message translates to:
  /// **'تذكّرتها'**
  String get rememberedIt;

  /// No description provided for @reciteTitle.
  ///
  /// In ar, this message translates to:
  /// **'التسميع'**
  String get reciteTitle;

  /// No description provided for @recitePage.
  ///
  /// In ar, this message translates to:
  /// **'سمّعها'**
  String get recitePage;

  /// No description provided for @recitePageOf.
  ///
  /// In ar, this message translates to:
  /// **'{index} من {total}'**
  String recitePageOf(int index, int total);

  /// No description provided for @reciteHint.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ الآية من حفظك، ثم أظهرها وقيّم قراءتك بصدق'**
  String get reciteHint;

  /// No description provided for @hintWord.
  ///
  /// In ar, this message translates to:
  /// **'كلمة'**
  String get hintWord;

  /// No description provided for @showAyah.
  ///
  /// In ar, this message translates to:
  /// **'أظهر الآية'**
  String get showAyah;

  /// No description provided for @ayahCorrect.
  ///
  /// In ar, this message translates to:
  /// **'صحيحة'**
  String get ayahCorrect;

  /// No description provided for @ayahHesitated.
  ///
  /// In ar, this message translates to:
  /// **'تردّدت'**
  String get ayahHesitated;

  /// No description provided for @ayahMistake.
  ///
  /// In ar, this message translates to:
  /// **'أخطأت'**
  String get ayahMistake;

  /// No description provided for @weakLastTime.
  ///
  /// In ar, this message translates to:
  /// **'تعثّرت في هذه الآية آخر مرة'**
  String get weakLastTime;

  /// No description provided for @pageRecited.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الصفحة {page}'**
  String pageRecited(int page);

  /// No description provided for @mistakesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{بلا أخطاء} =1{خطأ واحد} =2{خطآن} few{{count} أخطاء} other{{count} خطأً}}'**
  String mistakesCount(int count);

  /// No description provided for @hesitationsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{بلا تردّد} =1{تردّد واحد} =2{تردّدان} few{{count} تردّدات} other{{count} تردّداً}}'**
  String hesitationsCount(int count);

  /// No description provided for @nextPageToRecite.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة التالية'**
  String get nextPageToRecite;

  /// No description provided for @finish.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get finish;

  /// No description provided for @yourData.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك'**
  String get yourData;

  /// No description provided for @saveBackup.
  ///
  /// In ar, this message translates to:
  /// **'احفظ نسخة احتياطية'**
  String get saveBackup;

  /// No description provided for @lastBackup.
  ///
  /// In ar, this message translates to:
  /// **'آخر نسخة: {when}'**
  String lastBackup(String when);

  /// No description provided for @noBackupYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تحفظ نسخة بعد. أثرك كله على هذا الهاتف فقط.'**
  String get noBackupYet;

  /// No description provided for @restoreBackup.
  ///
  /// In ar, this message translates to:
  /// **'استعد من نسخة'**
  String get restoreBackup;

  /// No description provided for @restoreBackupHint.
  ///
  /// In ar, this message translates to:
  /// **'تُدمج مع ما على هذا الهاتف، فلا يضيع شيء'**
  String get restoreBackupHint;

  /// No description provided for @backupSaved.
  ///
  /// In ar, this message translates to:
  /// **'جُهّزت النسخة. احفظها في مكان آمن'**
  String get backupSaved;

  /// No description provided for @backupFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ النسخة'**
  String get backupFailed;

  /// No description provided for @backupInvalid.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف ليس نسخة احتياطية من أثر، أو أنه تالف'**
  String get backupInvalid;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة هذه النسخة؟'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'نسخة بتاريخ {date} فيها {count, plural, =0{لا سجلات} =1{سجل واحد} =2{سجلان} few{{count} سجلات} other{{count} سجلاً}}. تُضاف سجلاتها إلى ما على هذا الهاتف، وتُستعاد أورادك وإعداداتك منها.'**
  String restoreConfirmBody(String date, int count);

  /// No description provided for @restore.
  ///
  /// In ar, this message translates to:
  /// **'استعد'**
  String get restore;

  /// No description provided for @restoreDone.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{استُعيدت النسخة، ولم يكن فيها جديد} =1{استُعيدت النسخة: سجل واحد جديد} =2{استُعيدت النسخة: سجلان جديدان} few{استُعيدت النسخة: {count} سجلات جديدة} other{استُعيدت النسخة: {count} سجلاً جديداً}}'**
  String restoreDone(int count);

  /// No description provided for @haveBackup.
  ///
  /// In ar, this message translates to:
  /// **'لديّ نسخة احتياطية'**
  String get haveBackup;

  /// No description provided for @scoreAfter.
  ///
  /// In ar, this message translates to:
  /// **'يظهر مؤشر الثبات بعد {days, plural, =1{يوم} =2{يومين} few{{days} أيام} other{{days} يوماً}}.'**
  String scoreAfter(int days);

  /// No description provided for @consistencyWhatTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما هو الثبات؟'**
  String get consistencyWhatTitle;

  /// No description provided for @consistencyWhatBody.
  ///
  /// In ar, this message translates to:
  /// **'رقم من 0 إلى 100 يقيس مداومتك في آخر 30 يوماً، لا كثرة عملك.\n\nسبعون بالمئة منه: هل حافظت على وِرد واحد على الأقل كل يوم؟ وثلاثون: كم أتممت من أورادك. والأيام القريبة أثقل وزناً من البعيدة.\n\nلذلك وِرد صغير كل يوم يرفعه أكثر من أوراد كثيرة متقطعة.\n\nيظهر بعد أسبوع من الاستخدام، فيوم أو يومان لا يكفيان للحكم.'**
  String get consistencyWhatBody;

  /// No description provided for @ofPlannedToday.
  ///
  /// In ar, this message translates to:
  /// **'من {count} اليوم'**
  String ofPlannedToday(int count);

  /// No description provided for @chooseLocation.
  ///
  /// In ar, this message translates to:
  /// **'اختر مكانك'**
  String get chooseLocation;

  /// No description provided for @changeLocation.
  ///
  /// In ar, this message translates to:
  /// **'المس للتغيير'**
  String get changeLocation;

  /// No description provided for @useMyLocation.
  ///
  /// In ar, this message translates to:
  /// **'حدّد موقعي تلقائياً'**
  String get useMyLocation;

  /// No description provided for @useMyLocationHint.
  ///
  /// In ar, this message translates to:
  /// **'أدق خيار، ويعمل في أي قرية أو مدينة'**
  String get useMyLocationHint;

  /// No description provided for @searchPlace.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مدينة أو قرية'**
  String get searchPlace;

  /// No description provided for @governorate.
  ///
  /// In ar, this message translates to:
  /// **'محافظة {name}'**
  String governorate(String name);

  /// No description provided for @placesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مكان واحد} =2{مكانان} few{{count} أماكن} other{{count} مكاناً}}'**
  String placesCount(int count);

  /// No description provided for @gpsNear.
  ///
  /// In ar, this message translates to:
  /// **'موقعي الحالي · قرب {place}'**
  String gpsNear(String place);

  /// No description provided for @placeNotListed.
  ///
  /// In ar, this message translates to:
  /// **'ليست في القائمة؟ استخدم «حدّد موقعي تلقائياً»، أو اختر أقرب مدينة إليك.'**
  String get placeNotListed;

  /// No description provided for @gpsOff.
  ///
  /// In ar, this message translates to:
  /// **'خدمة الموقع مطفأة في الهاتف. شغّلها ثم حاول مجدداً'**
  String get gpsOff;

  /// No description provided for @gpsDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالوصول إلى الموقع'**
  String get gpsDenied;

  /// No description provided for @gpsDeniedForever.
  ///
  /// In ar, this message translates to:
  /// **'الوصول إلى الموقع ممنوع. فعّله لأثر من إعدادات الهاتف'**
  String get gpsDeniedForever;

  /// No description provided for @gpsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحديد الموقع الآن. حاول مجدداً في مكان مكشوف'**
  String get gpsUnavailable;

  /// No description provided for @placesCredit.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المدن والقرى: countries-states-cities-database، برخصة ODbL'**
  String get placesCredit;

  /// No description provided for @account.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get account;

  /// No description provided for @signInGoogle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول بحساب Google'**
  String get signInGoogle;

  /// No description provided for @signInHint.
  ///
  /// In ar, this message translates to:
  /// **'اختياري. التطبيق يعمل كاملاً بدونه'**
  String get signInHint;

  /// No description provided for @signInFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الدخول. تأكد من الاتصال وحاول مجدداً'**
  String get signInFailed;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'خروج'**
  String get signOut;

  /// No description provided for @adminAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الأذكار'**
  String get adminAdhkar;

  /// No description provided for @adminOnly.
  ///
  /// In ar, this message translates to:
  /// **'يظهر لحساب المطوّر فقط'**
  String get adminOnly;

  /// No description provided for @adminAdhkarHint.
  ///
  /// In ar, this message translates to:
  /// **'ما تحفظه هنا يصل إلى كل المستخدمين عند فتحهم التطبيق. أدخل النص كما في مصدره، واذكر المصدر لكل ذكر.'**
  String get adminAdhkarHint;

  /// No description provided for @adminNewCollection.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة جديدة'**
  String get adminNewCollection;

  /// No description provided for @adminRename.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم'**
  String get adminRename;

  /// No description provided for @adminCollectionTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسم المجموعة'**
  String get adminCollectionTitle;

  /// No description provided for @adminAddDhikr.
  ///
  /// In ar, this message translates to:
  /// **'ذكر جديد'**
  String get adminAddDhikr;

  /// No description provided for @adminEditDhikr.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الذكر'**
  String get adminEditDhikr;

  /// No description provided for @adminNoAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'لا أذكار في هذه المجموعة بعد'**
  String get adminNoAdhkar;

  /// No description provided for @adminDhikrText.
  ///
  /// In ar, this message translates to:
  /// **'نص الذكر'**
  String get adminDhikrText;

  /// No description provided for @adminDhikrRepeat.
  ///
  /// In ar, this message translates to:
  /// **'عدد المرات'**
  String get adminDhikrRepeat;

  /// No description provided for @adminDhikrSource.
  ///
  /// In ar, this message translates to:
  /// **'المصدر (إلزامي)'**
  String get adminDhikrSource;

  /// No description provided for @adminDhikrSourceHint.
  ///
  /// In ar, this message translates to:
  /// **'مثل: حصن المسلم، رقم 75 — أو تخريج الحديث'**
  String get adminDhikrSourceHint;

  /// No description provided for @adminDhikrNote.
  ///
  /// In ar, this message translates to:
  /// **'فضله أو ملاحظة (اختياري، من المصدر نفسه)'**
  String get adminDhikrNote;

  /// No description provided for @adminDeleteConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذا الذكر؟ يختفي من تطبيقات المستخدمين'**
  String get adminDeleteConfirm;

  /// No description provided for @adminSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ ووصل إلى المستخدمين'**
  String get adminSaved;

  /// No description provided for @adminForbidden.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصفحة لحساب المطوّر فقط'**
  String get adminForbidden;

  /// No description provided for @adminFailed.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ: {reason}'**
  String adminFailed(String reason);

  /// No description provided for @adminOffline.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحفظ. تأكد من الاتصال بالإنترنت'**
  String get adminOffline;

  /// No description provided for @adhkarCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لا أذكار} =1{ذكر واحد} =2{ذكران} few{{count} أذكار} other{{count} ذكراً}}'**
  String adhkarCount(int count);

  /// No description provided for @adhkarEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف أذكار هذه المجموعة بعد. ستظهر هنا حين يضيفها فريق أثر من مصادر موثّقة.'**
  String get adhkarEmpty;

  /// No description provided for @previous.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get previous;

  /// No description provided for @dhikrLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بقيت مرة} other{بقي {count}}}'**
  String dhikrLeft(int count);

  /// No description provided for @ofTimes.
  ///
  /// In ar, this message translates to:
  /// **'من {count}'**
  String ofTimes(int count);

  /// No description provided for @adhkarDone.
  ///
  /// In ar, this message translates to:
  /// **'تقبّل الله'**
  String get adhkarDone;

  /// No description provided for @adhkarSaid.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{ذكرت مرة واحدة} =2{ذكرت مرتين} few{ذكرت {count} مرات} other{ذكرت {count} مرة}}'**
  String adhkarSaid(int count);

  /// No description provided for @backToToday.
  ///
  /// In ar, this message translates to:
  /// **'عودة إلى اليوم'**
  String get backToToday;

  /// No description provided for @signInApple.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول بـApple'**
  String get signInApple;

  /// No description provided for @syncNow.
  ///
  /// In ar, this message translates to:
  /// **'زامن الآن'**
  String get syncNow;

  /// No description provided for @syncRunning.
  ///
  /// In ar, this message translates to:
  /// **'تجري المزامنة…'**
  String get syncRunning;

  /// No description provided for @syncFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت المزامنة. سنحاول مجدداً تلقائياً'**
  String get syncFailed;

  /// No description provided for @syncNever.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم مزامنة بعد'**
  String get syncNever;

  /// No description provided for @syncedAt.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة: {when}'**
  String syncedAt(String when);

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف حسابك؟'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In ar, this message translates to:
  /// **'يُحذف حسابك وكل ما زامنته من خادم أثر نهائياً، ولا يمكن استرجاعه. ما على هذا الهاتف يبقى كما هو.'**
  String get deleteAccountBody;

  /// No description provided for @accountDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف حسابك. بياناتك على هذا الهاتف باقية'**
  String get accountDeleted;

  /// No description provided for @settingsAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر والقراءة'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceHint.
  ///
  /// In ar, this message translates to:
  /// **'الألوان وحجم الخط وتباعد الأسطر والتشكيل'**
  String get settingsAppearanceHint;

  /// No description provided for @themeLabel.
  ///
  /// In ar, this message translates to:
  /// **'مظهر التطبيق'**
  String get themeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب الهاتف'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @fontSize.
  ///
  /// In ar, this message translates to:
  /// **'حجم الخط'**
  String get fontSize;

  /// No description provided for @lineSpacing.
  ///
  /// In ar, this message translates to:
  /// **'تباعد الأسطر'**
  String get lineSpacing;

  /// No description provided for @spacingCompact.
  ///
  /// In ar, this message translates to:
  /// **'متقارب'**
  String get spacingCompact;

  /// No description provided for @spacingMedium.
  ///
  /// In ar, this message translates to:
  /// **'متوسط'**
  String get spacingMedium;

  /// No description provided for @spacingRelaxed.
  ///
  /// In ar, this message translates to:
  /// **'مريح'**
  String get spacingRelaxed;

  /// No description provided for @showTashkeel.
  ///
  /// In ar, this message translates to:
  /// **'إظهار التشكيل'**
  String get showTashkeel;

  /// No description provided for @showTashkeelHint.
  ///
  /// In ar, this message translates to:
  /// **'يُخفى من الأذكار فقط، ولا يُمسّ نص القرآن أبداً.'**
  String get showTashkeelHint;

  /// No description provided for @readingPreview.
  ///
  /// In ar, this message translates to:
  /// **'هَكَذَا تَظْهَرُ الْأَذْكَارُ عِنْدَ قِرَاءَتِهَا'**
  String get readingPreview;

  /// No description provided for @hijriAdjust.
  ///
  /// In ar, this message translates to:
  /// **'تعديل التاريخ الهجري'**
  String get hijriAdjust;

  /// No description provided for @hijriAdjustHint.
  ///
  /// In ar, this message translates to:
  /// **'إن اختلف عن رؤية الهلال في بلدك'**
  String get hijriAdjustHint;

  /// No description provided for @hijriNoAdjust.
  ///
  /// In ar, this message translates to:
  /// **'بلا تعديل'**
  String get hijriNoAdjust;

  /// No description provided for @hijriAdjustDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم واحد} =2{يومان} other{{count} أيام}} {direction}'**
  String hijriAdjustDays(int count, String direction);

  /// No description provided for @hijriLater.
  ///
  /// In ar, this message translates to:
  /// **'للأمام'**
  String get hijriLater;

  /// No description provided for @hijriEarlier.
  ///
  /// In ar, this message translates to:
  /// **'للخلف'**
  String get hijriEarlier;

  /// No description provided for @afterPrayerReminder.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بأذكار ما بعد الصلاة'**
  String get afterPrayerReminder;

  /// No description provided for @afterPrayerReminderHint.
  ///
  /// In ar, this message translates to:
  /// **'بعد ربع ساعة من كل أذان'**
  String get afterPrayerReminderHint;

  /// No description provided for @afterPrayerAdhkar.
  ///
  /// In ar, this message translates to:
  /// **'أذكار بعد الصلاة'**
  String get afterPrayerAdhkar;

  /// No description provided for @adhkarLibrary.
  ///
  /// In ar, this message translates to:
  /// **'الأذكار'**
  String get adhkarLibrary;

  /// No description provided for @adhkarLibraryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الأذكار هنا بعد أول اتصال بالإنترنت.'**
  String get adhkarLibraryEmpty;

  /// No description provided for @favorites.
  ///
  /// In ar, this message translates to:
  /// **'المفضلة'**
  String get favorites;

  /// No description provided for @favoritesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'المس النجمة في أي ذكر ليُحفظ هنا.'**
  String get favoritesEmpty;

  /// No description provided for @addFavorite.
  ///
  /// In ar, this message translates to:
  /// **'أضف إلى المفضلة'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In ar, this message translates to:
  /// **'أزل من المفضلة'**
  String get removeFavorite;

  /// No description provided for @tasbih.
  ///
  /// In ar, this message translates to:
  /// **'المسبحة'**
  String get tasbih;

  /// No description provided for @tasbihOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح'**
  String get tasbihOpen;

  /// No description provided for @tasbihOf.
  ///
  /// In ar, this message translates to:
  /// **'من {count}'**
  String tasbihOf(int count);

  /// No description provided for @tasbihRounds.
  ///
  /// In ar, this message translates to:
  /// **'الدورات: {count}'**
  String tasbihRounds(int count);

  /// No description provided for @tasbihToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم: {count}'**
  String tasbihToday(int count);

  /// No description provided for @tasbihUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع عن واحدة'**
  String get tasbihUndo;

  /// No description provided for @tasbihReset.
  ///
  /// In ar, this message translates to:
  /// **'تصفير العدّاد'**
  String get tasbihReset;

  /// No description provided for @tasbihCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد التسبيح'**
  String get tasbihCount;

  /// No description provided for @tasbihSubhanallah.
  ///
  /// In ar, this message translates to:
  /// **'سُبْحَانَ اللَّهِ'**
  String get tasbihSubhanallah;

  /// No description provided for @tasbihAlhamdulillah.
  ///
  /// In ar, this message translates to:
  /// **'الْحَمْدُ لِلَّهِ'**
  String get tasbihAlhamdulillah;

  /// No description provided for @tasbihAllahuakbar.
  ///
  /// In ar, this message translates to:
  /// **'اللَّهُ أَكْبَرُ'**
  String get tasbihAllahuakbar;

  /// No description provided for @tasbihTahlil.
  ///
  /// In ar, this message translates to:
  /// **'لَا إِلَهَ إِلَّا اللَّهُ'**
  String get tasbihTahlil;

  /// No description provided for @tasbihIstighfar.
  ///
  /// In ar, this message translates to:
  /// **'أَسْتَغْفِرُ اللَّهَ'**
  String get tasbihIstighfar;

  /// No description provided for @tasbihSalawat.
  ///
  /// In ar, this message translates to:
  /// **'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ'**
  String get tasbihSalawat;

  /// No description provided for @tasbihHawqala.
  ///
  /// In ar, this message translates to:
  /// **'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ'**
  String get tasbihHawqala;

  /// No description provided for @tasbihFree.
  ///
  /// In ar, this message translates to:
  /// **'ذكر حر'**
  String get tasbihFree;

  /// No description provided for @hijriCalendar.
  ///
  /// In ar, this message translates to:
  /// **'التقويم الهجري'**
  String get hijriCalendar;

  /// No description provided for @hijriMonths.
  ///
  /// In ar, this message translates to:
  /// **'محرم|صفر|ربيع الأول|ربيع الآخر|جمادى الأولى|جمادى الآخرة|رجب|شعبان|رمضان|شوال|ذو القعدة|ذو الحجة'**
  String get hijriMonths;

  /// No description provided for @gregorianMonths.
  ///
  /// In ar, this message translates to:
  /// **'يناير|فبراير|مارس|أبريل|مايو|يونيو|يوليو|أغسطس|سبتمبر|أكتوبر|نوفمبر|ديسمبر'**
  String get gregorianMonths;

  /// No description provided for @weekdaysFromSaturday.
  ///
  /// In ar, this message translates to:
  /// **'سبت|أحد|اثنين|ثلاثاء|أربعاء|خميس|جمعة'**
  String get weekdaysFromSaturday;

  /// No description provided for @hijriDate.
  ///
  /// In ar, this message translates to:
  /// **'{day} {month} {year} هـ'**
  String hijriDate(int day, String month, int year);

  /// No description provided for @nextOccasion.
  ///
  /// In ar, this message translates to:
  /// **'المناسبة القادمة'**
  String get nextOccasion;

  /// No description provided for @thisMonth.
  ///
  /// In ar, this message translates to:
  /// **'في هذا الشهر'**
  String get thisMonth;

  /// No description provided for @noOccasions.
  ///
  /// In ar, this message translates to:
  /// **'لا مناسبات في هذا الشهر سوى الأيام البيض'**
  String get noOccasions;

  /// No description provided for @occHijriNewYear.
  ///
  /// In ar, this message translates to:
  /// **'رأس السنة الهجرية'**
  String get occHijriNewYear;

  /// No description provided for @occTasua.
  ///
  /// In ar, this message translates to:
  /// **'يوم تاسوعاء'**
  String get occTasua;

  /// No description provided for @occAshura.
  ///
  /// In ar, this message translates to:
  /// **'يوم عاشوراء'**
  String get occAshura;

  /// No description provided for @occRamadan.
  ///
  /// In ar, this message translates to:
  /// **'بداية رمضان'**
  String get occRamadan;

  /// No description provided for @occLastTen.
  ///
  /// In ar, this message translates to:
  /// **'العشر الأواخر من رمضان'**
  String get occLastTen;

  /// No description provided for @occEidFitr.
  ///
  /// In ar, this message translates to:
  /// **'عيد الفطر'**
  String get occEidFitr;

  /// No description provided for @occDhulHijjahTen.
  ///
  /// In ar, this message translates to:
  /// **'عشر ذي الحجة'**
  String get occDhulHijjahTen;

  /// No description provided for @occArafah.
  ///
  /// In ar, this message translates to:
  /// **'يوم عرفة'**
  String get occArafah;

  /// No description provided for @occEidAdha.
  ///
  /// In ar, this message translates to:
  /// **'عيد الأضحى'**
  String get occEidAdha;

  /// No description provided for @occTashreeq.
  ///
  /// In ar, this message translates to:
  /// **'أيام التشريق'**
  String get occTashreeq;

  /// No description provided for @whiteDays.
  ///
  /// In ar, this message translates to:
  /// **'الأيام البيض'**
  String get whiteDays;

  /// No description provided for @quickAccess.
  ///
  /// In ar, this message translates to:
  /// **'وصول سريع'**
  String get quickAccess;

  /// No description provided for @repeatHint.
  ///
  /// In ar, this message translates to:
  /// **'المس مع كل تكرار للصفحة'**
  String get repeatHint;

  /// No description provided for @repeatedPage.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لم تكرّرها بعد} =1{كرّرتها مرة واحدة} =2{كرّرتها مرتين} few{كرّرتها {count} مرات} other{كرّرتها {count} مرة}}'**
  String repeatedPage(int count);

  /// No description provided for @repeatLess.
  ///
  /// In ar, this message translates to:
  /// **'أنقص واحدة'**
  String get repeatLess;

  /// No description provided for @memorizedRepetitions.
  ///
  /// In ar, this message translates to:
  /// **'التكرار عند الحفظ'**
  String get memorizedRepetitions;

  /// No description provided for @memorizedAfter.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{سُجّل الحفظ بعد تكرار واحد} =2{سُجّل الحفظ بعد تكرارين} few{سُجّل الحفظ بعد {count} تكرارات} other{سُجّل الحفظ بعد {count} تكراراً}}'**
  String memorizedAfter(int count);

  /// No description provided for @circlesTitle.
  ///
  /// In ar, this message translates to:
  /// **'حلقات القراءة'**
  String get circlesTitle;

  /// No description provided for @circlesHint.
  ///
  /// In ar, this message translates to:
  /// **'اقرأ كتاباً مع أصحابك: أنشئ حلقة لكتاب من رفّك وشارك كودها، فيرى كل عضو أين وصل الآخرون.'**
  String get circlesHint;

  /// No description provided for @circlesSignIn.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول من الإعدادات لتنشئ حلقة أو تنضم إليها.'**
  String get circlesSignIn;

  /// No description provided for @circlesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لست في أي حلقة بعد. أنشئ حلقة من صفحة أي كتاب في رفّك، أو انضم بكود.'**
  String get circlesEmpty;

  /// No description provided for @joinCircle.
  ///
  /// In ar, this message translates to:
  /// **'انضم بكود'**
  String get joinCircle;

  /// No description provided for @circleCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الحلقة'**
  String get circleCode;

  /// No description provided for @yourNameInCircle.
  ///
  /// In ar, this message translates to:
  /// **'اسمك في الحلقة'**
  String get yourNameInCircle;

  /// No description provided for @yourNameInCircleHint.
  ///
  /// In ar, this message translates to:
  /// **'يراه أعضاء الحلقة فقط، لا بريدك'**
  String get yourNameInCircleHint;

  /// No description provided for @join.
  ///
  /// In ar, this message translates to:
  /// **'انضم'**
  String get join;

  /// No description provided for @createCircle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حلقة قراءة لهذا الكتاب'**
  String get createCircle;

  /// No description provided for @openCircle.
  ///
  /// In ar, this message translates to:
  /// **'افتح حلقة هذا الكتاب'**
  String get openCircle;

  /// No description provided for @circleName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحلقة'**
  String get circleName;

  /// No description provided for @circleDefaultName.
  ///
  /// In ar, this message translates to:
  /// **'حلقة {book}'**
  String circleDefaultName(String book);

  /// No description provided for @create.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ'**
  String get create;

  /// No description provided for @circleNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حلقة بهذا الكود'**
  String get circleNotFound;

  /// No description provided for @circleError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. حاول لاحقاً.'**
  String get circleError;

  /// No description provided for @circleShare.
  ///
  /// In ar, this message translates to:
  /// **'شارك الدعوة'**
  String get circleShare;

  /// No description provided for @circleCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ الكود'**
  String get circleCopied;

  /// No description provided for @circleInvite.
  ///
  /// In ar, this message translates to:
  /// **'انضم إلى حلقة قراءة «{book}» في تطبيق أثر: الكتب ← حلقات القراءة ← انضم بكود، واكتب {code}\n{link}'**
  String circleInvite(String book, String code, String link);

  /// No description provided for @circleLeader.
  ///
  /// In ar, this message translates to:
  /// **'قائد الحلقة'**
  String get circleLeader;

  /// No description provided for @circleMembers.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{عضو واحد} =2{عضوان} few{{count} أعضاء} other{{count} عضواً}}'**
  String circleMembers(int count);

  /// No description provided for @circleYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get circleYou;

  /// No description provided for @circleAverage.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الحلقة: {count} صفحة'**
  String circleAverage(int count);

  /// No description provided for @circleAutoProgress.
  ///
  /// In ar, this message translates to:
  /// **'يتحدّث موضعك تلقائياً كلما سجّلت قراءة من هذا الكتاب في رفّك.'**
  String get circleAutoProgress;

  /// No description provided for @leaveCircle.
  ///
  /// In ar, this message translates to:
  /// **'اخرج من الحلقة'**
  String get leaveCircle;

  /// No description provided for @leaveCircleConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تخرج من الحلقة، ويبقى الكتاب وقراءتك على رفّك.'**
  String get leaveCircleConfirm;

  /// No description provided for @endCircle.
  ///
  /// In ar, this message translates to:
  /// **'أنهِ الحلقة'**
  String get endCircle;

  /// No description provided for @endCircleConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي الحلقة لكل أعضائها ولا يمكن استرجاعها.'**
  String get endCircleConfirm;

  /// No description provided for @removeMember.
  ///
  /// In ar, this message translates to:
  /// **'أخرجه من الحلقة'**
  String get removeMember;

  /// No description provided for @removeMemberConfirm.
  ///
  /// In ar, this message translates to:
  /// **'إخراج {name} من الحلقة؟'**
  String removeMemberConfirm(String name);

  /// No description provided for @prayerAlarms.
  ///
  /// In ar, this message translates to:
  /// **'منبّه الصلوات'**
  String get prayerAlarms;

  /// No description provided for @prayerAlarmsHint.
  ///
  /// In ar, this message translates to:
  /// **'إشعار أو اتصال عند الأذان أو قبله'**
  String get prayerAlarmsHint;

  /// No description provided for @prayerAlarmsBody.
  ///
  /// In ar, this message translates to:
  /// **'يرنّ الاتصال بملء الشاشة حتى والهاتف مقفل. الأوقات تتبع مدينتك وطريقة الحساب كل يوم.'**
  String get prayerAlarmsBody;

  /// No description provided for @prayerAlarmTitle.
  ///
  /// In ar, this message translates to:
  /// **'صلاة {prayer}'**
  String prayerAlarmTitle(String prayer);

  /// No description provided for @prayerAlarmSoon.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بقيت دقيقة على {title}} =2{بقيت دقيقتان على {title}} few{بقيت {count} دقائق على {title}} other{بقيت {count} دقيقة على {title}}}'**
  String prayerAlarmSoon(int count, String title);

  /// No description provided for @atAdhan.
  ///
  /// In ar, this message translates to:
  /// **'عند الأذان'**
  String get atAdhan;

  /// No description provided for @beforeAdhan.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قبل الأذان بدقيقة} =2{قبل الأذان بدقيقتين} few{قبل الأذان بـ{count} دقائق} other{قبل الأذان بـ{count} دقيقة}}'**
  String beforeAdhan(int count);

  /// No description provided for @prayerAlarmsOn.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{منبّه لصلاة واحدة} =2{منبّه لصلاتين} few{منبّه لـ{count} صلوات} other{منبّه لـ{count} صلاة}}'**
  String prayerAlarmsOn(int count);

  /// No description provided for @manageAwrad.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الأوراد'**
  String get manageAwrad;

  /// No description provided for @manageAwradHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف ورداً، أو عدّل اسم ورد ووقته وتنبيهه، أو أخفِه.'**
  String get manageAwradHint;

  /// No description provided for @newWird.
  ///
  /// In ar, this message translates to:
  /// **'ورد جديد'**
  String get newWird;

  /// No description provided for @editWird.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الورد'**
  String get editWird;

  /// No description provided for @wirdTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسم الورد'**
  String get wirdTitle;

  /// No description provided for @wirdDetail.
  ///
  /// In ar, this message translates to:
  /// **'تفصيل (اختياري)'**
  String get wirdDetail;

  /// No description provided for @wirdDetailHint.
  ///
  /// In ar, this message translates to:
  /// **'مثل: ركعتان، أو حزب واحد'**
  String get wirdDetailHint;

  /// No description provided for @wirdPrayer.
  ///
  /// In ar, this message translates to:
  /// **'مرتبط بـ'**
  String get wirdPrayer;

  /// No description provided for @wirdWhen.
  ///
  /// In ar, this message translates to:
  /// **'متى'**
  String get wirdWhen;

  /// No description provided for @wirdAtTime.
  ///
  /// In ar, this message translates to:
  /// **'عند الوقت'**
  String get wirdAtTime;

  /// No description provided for @wirdAfterBy.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بعده بدقيقة} =2{بعده بدقيقتين} few{بعده بـ{count} دقائق} other{بعده بـ{count} دقيقة}}'**
  String wirdAfterBy(int count);

  /// No description provided for @wirdBeforeBy.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قبله بدقيقة} =2{قبله بدقيقتين} few{قبله بـ{count} دقائق} other{قبله بـ{count} دقيقة}}'**
  String wirdBeforeBy(int count);

  /// No description provided for @prayerNextFajr.
  ///
  /// In ar, this message translates to:
  /// **'الفجر التالي (السَّحَر)'**
  String get prayerNextFajr;

  /// No description provided for @hideWird.
  ///
  /// In ar, this message translates to:
  /// **'أخفِ الورد'**
  String get hideWird;

  /// No description provided for @hiddenAwrad.
  ///
  /// In ar, this message translates to:
  /// **'الأوراد المخفية'**
  String get hiddenAwrad;

  /// No description provided for @hiddenAwradHint.
  ///
  /// In ar, this message translates to:
  /// **'لا تظهر في يومك ولا تُحسب في ثباتك، ويبقى سجلّها. المسها لإظهارها.'**
  String get hiddenAwradHint;

  /// No description provided for @showWird.
  ///
  /// In ar, this message translates to:
  /// **'أظهره'**
  String get showWird;

  /// No description provided for @wirdSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظ الورد'**
  String get wirdSaved;

  /// No description provided for @wirdHidden.
  ///
  /// In ar, this message translates to:
  /// **'أُخفي الورد'**
  String get wirdHidden;

  /// No description provided for @fullScreenOff.
  ///
  /// In ar, this message translates to:
  /// **'الاتصال لن يظهر فوق قفل الشاشة'**
  String get fullScreenOff;

  /// No description provided for @fullScreenOffBody.
  ///
  /// In ar, this message translates to:
  /// **'يرنّ المنبّه لكن الشاشة لا تُفتح حتى تسمح لأثر بالتنبيهات بملء الشاشة.'**
  String get fullScreenOffBody;

  /// No description provided for @fullScreenAllow.
  ///
  /// In ar, this message translates to:
  /// **'اسمح الآن'**
  String get fullScreenAllow;

  /// No description provided for @ringsAt.
  ///
  /// In ar, this message translates to:
  /// **'يرنّ {time}'**
  String ringsAt(String time);

  /// No description provided for @clockTools.
  ///
  /// In ar, this message translates to:
  /// **'المنبّه والمؤقت'**
  String get clockTools;

  /// No description provided for @tabAlarms.
  ///
  /// In ar, this message translates to:
  /// **'المنبّه'**
  String get tabAlarms;

  /// No description provided for @tabStopwatch.
  ///
  /// In ar, this message translates to:
  /// **'ساعة الإيقاف'**
  String get tabStopwatch;

  /// No description provided for @tabIntervals.
  ///
  /// In ar, this message translates to:
  /// **'مؤقت التمارين'**
  String get tabIntervals;

  /// No description provided for @clockAlarmDefault.
  ///
  /// In ar, this message translates to:
  /// **'منبّه'**
  String get clockAlarmDefault;

  /// No description provided for @clockAlarmBody.
  ///
  /// In ar, this message translates to:
  /// **'الساعة {time}'**
  String clockAlarmBody(String time);

  /// No description provided for @newAlarm.
  ///
  /// In ar, this message translates to:
  /// **'منبّه جديد'**
  String get newAlarm;

  /// No description provided for @editAlarm.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المنبّه'**
  String get editAlarm;

  /// No description provided for @alarmLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المنبّه (اختياري)'**
  String get alarmLabel;

  /// No description provided for @alarmOnce.
  ///
  /// In ar, this message translates to:
  /// **'مرة واحدة'**
  String get alarmOnce;

  /// No description provided for @alarmRepeats.
  ///
  /// In ar, this message translates to:
  /// **'يتكرر'**
  String get alarmRepeats;

  /// No description provided for @everyDay.
  ///
  /// In ar, this message translates to:
  /// **'كل يوم'**
  String get everyDay;

  /// No description provided for @deleteAlarm.
  ///
  /// In ar, this message translates to:
  /// **'احذف المنبّه'**
  String get deleteAlarm;

  /// No description provided for @noClockAlarms.
  ///
  /// In ar, this message translates to:
  /// **'لا منبّهات بعد. أضف منبّهاً لأي ساعة تريدها، مرة واحدة أو في أيام تختارها.'**
  String get noClockAlarms;

  /// No description provided for @ringsToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get ringsToday;

  /// No description provided for @ringsTomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غداً'**
  String get ringsTomorrow;

  /// No description provided for @alarmOffLabel.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get alarmOffLabel;

  /// No description provided for @swStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get swStart;

  /// No description provided for @swPause.
  ///
  /// In ar, this message translates to:
  /// **'أوقف'**
  String get swPause;

  /// No description provided for @swResume.
  ///
  /// In ar, this message translates to:
  /// **'تابع'**
  String get swResume;

  /// No description provided for @swReset.
  ///
  /// In ar, this message translates to:
  /// **'صفّر'**
  String get swReset;

  /// No description provided for @swLap.
  ///
  /// In ar, this message translates to:
  /// **'لفّة'**
  String get swLap;

  /// No description provided for @swLapN.
  ///
  /// In ar, this message translates to:
  /// **'لفّة {n}'**
  String swLapN(int n);

  /// No description provided for @ivWork.
  ///
  /// In ar, this message translates to:
  /// **'العمل'**
  String get ivWork;

  /// No description provided for @ivRest.
  ///
  /// In ar, this message translates to:
  /// **'الاستراحة'**
  String get ivRest;

  /// No description provided for @ivRounds.
  ///
  /// In ar, this message translates to:
  /// **'الدورات'**
  String get ivRounds;

  /// No description provided for @ivTotal.
  ///
  /// In ar, this message translates to:
  /// **'المدة كاملة: {time}'**
  String ivTotal(String time);

  /// No description provided for @ivRoundOf.
  ///
  /// In ar, this message translates to:
  /// **'الدورة {round} من {rounds}'**
  String ivRoundOf(int round, int rounds);

  /// No description provided for @ivPhaseWork.
  ///
  /// In ar, this message translates to:
  /// **'عمل'**
  String get ivPhaseWork;

  /// No description provided for @ivPhaseRest.
  ///
  /// In ar, this message translates to:
  /// **'استراحة'**
  String get ivPhaseRest;

  /// No description provided for @ivDone.
  ///
  /// In ar, this message translates to:
  /// **'انتهى التمرين'**
  String get ivDone;

  /// No description provided for @ivStop.
  ///
  /// In ar, this message translates to:
  /// **'أنهِ'**
  String get ivStop;

  /// No description provided for @ivCueRest.
  ///
  /// In ar, this message translates to:
  /// **'استراحة'**
  String get ivCueRest;

  /// No description provided for @ivCueRestBody.
  ///
  /// In ar, this message translates to:
  /// **'استراحة {time} قبل الدورة {round}'**
  String ivCueRestBody(String time, int round);

  /// No description provided for @ivCueWork.
  ///
  /// In ar, this message translates to:
  /// **'الدورة {round}'**
  String ivCueWork(int round);

  /// No description provided for @ivCueWorkBody.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ: {time}'**
  String ivCueWorkBody(String time);

  /// No description provided for @ivCueDoneBody.
  ///
  /// In ar, this message translates to:
  /// **'{rounds, plural, =1{أتممت دورة واحدة} =2{أتممت دورتين} few{أتممت {rounds} دورات} other{أتممت {rounds} دورة}}'**
  String ivCueDoneBody(int rounds);

  /// No description provided for @ivScreenOffHint.
  ///
  /// In ar, this message translates to:
  /// **'يرنّ الهاتف بضع ثوانٍ عند كل تبديل، ولو أطفأت الشاشة.'**
  String get ivScreenOffHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
