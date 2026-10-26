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

  /// No description provided for @comingSoonTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيد البناء'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonMushaf.
  ///
  /// In ar, this message translates to:
  /// **'خريطة المصحف الحية، والتسميع، ومحرك المراجعة.'**
  String get comingSoonMushaf;

  /// No description provided for @comingSoonTadabbur.
  ///
  /// In ar, this message translates to:
  /// **'دفتر التدبر المربوط بالآيات، وخريطة المواضيع، والتفاسير الموثقة.'**
  String get comingSoonTadabbur;

  /// No description provided for @comingSoonBooks.
  ///
  /// In ar, this message translates to:
  /// **'تتبع القراءة وبطاقات الفوائد.'**
  String get comingSoonBooks;

  /// No description provided for @comingSoonInsights.
  ///
  /// In ar, this message translates to:
  /// **'خريطة السنة، والإيقاع اليومي، وخطة العودة بعد الفتور، ومحاسبة الجمعة.'**
  String get comingSoonInsights;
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
