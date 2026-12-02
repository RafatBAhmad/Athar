import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/hijri/hijri.dart';
import '../../domain/shared/local_date.dart';
import '../../l10n/gen/app_localizations.dart';

/// The Umm al-Qura calendar, shifted by the user's adjustment.
final hijriCalendarProvider = Provider((ref) => HijriCalendarModel(offset: ref.watch(hijriOffsetProvider)));

/// Today's Hijri date, by the calendar day on the phone.
final hijriTodayProvider = Provider<HijriDate>((ref) {
  final now = ref.watch(nowProvider).value ?? ref.watch(clockProvider)();
  return ref.watch(hijriCalendarProvider).of(LocalDate.fromDateTime(now));
});

String hijriMonthName(AppLocalizations l, int month) => l.hijriMonths.split('|')[month - 1];

String gregorianMonthName(AppLocalizations l, int month) => l.gregorianMonths.split('|')[month - 1];

/// e.g. "22 جمادى الآخرة 1448 هـ".
String hijriDateLabel(AppLocalizations l, HijriDate h) => l.hijriDate(h.day, hijriMonthName(l, h.month), h.year);

String occasionLabel(AppLocalizations l, Occasion o) => switch (o) {
      Occasion.hijriNewYear => l.occHijriNewYear,
      Occasion.tasua => l.occTasua,
      Occasion.ashura => l.occAshura,
      Occasion.ramadan => l.occRamadan,
      Occasion.lastTen => l.occLastTen,
      Occasion.eidFitr => l.occEidFitr,
      Occasion.dhulHijjahTen => l.occDhulHijjahTen,
      Occasion.arafah => l.occArafah,
      Occasion.eidAdha => l.occEidAdha,
      Occasion.tashreeq => l.occTashreeq,
    };
