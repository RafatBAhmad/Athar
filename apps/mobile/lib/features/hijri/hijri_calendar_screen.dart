import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/hijri/hijri.dart';
import '../../domain/shared/local_date.dart';
import '../../l10n/gen/app_localizations.dart';
import 'hijri_labels.dart';

/// A Hijri month at a time, with the Gregorian days beneath, the next
/// occasion and the month's occasions.
class HijriCalendarScreen extends ConsumerStatefulWidget {
  const HijriCalendarScreen({super.key});

  @override
  ConsumerState<HijriCalendarScreen> createState() => _HijriCalendarScreenState();
}

class _HijriCalendarScreenState extends ConsumerState<HijriCalendarScreen> {
  /// Months away from the current one.
  int _shift = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cal = ref.watch(hijriCalendarProvider);
    final now = ref.watch(nowProvider).value ?? ref.watch(clockProvider)();
    final today = LocalDate.fromDateTime(now);
    final h = cal.of(today);
    final (year, month) = cal.addMonths(h.year, h.month, _shift);
    final length = cal.daysInMonth(year, month);
    final first = cal.dayOf(HijriDate(year, month, 1));
    final last = first.addDays(length - 1);
    final next = nextOccasion(today, cal);
    final weekdays = l.weekdaysFromSaturday.split('|');
    // Saturday is the first column.
    final lead = (first.weekday + 1) % 7;
    final gregorian = first.month == last.month
        ? '${gregorianMonthName(l, first.month)} ${first.year}'
        : first.year == last.year
            ? '${gregorianMonthName(l, first.month)} – ${gregorianMonthName(l, last.month)} ${last.year}'
            : '${gregorianMonthName(l, first.month)} ${first.year} – ${gregorianMonthName(l, last.month)} ${last.year}';

    return Scaffold(
      appBar: AppBar(title: Text(l.hijriCalendar)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (next != null)
            Panel(
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.nextOccasion, style: AppText.muted(12.5)),
                    const SizedBox(height: 4),
                    Text(occasionLabel(l, next.occasion), style: AppText.display(20)),
                    Text(hijriDateLabel(l, cal.of(next.date)), style: AppText.muted(12.5)),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.dawn.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    next.date == today ? l.today : l.inDays(next.date.daysSince(today)),
                    style: AppText.body(13, w: FontWeight.w600, color: AppColors.dawn),
                  ),
                ),
              ]),
            ),
          const SizedBox(height: 16),
          Row(children: [
            IconButton(
              tooltip: l.previous,
              onPressed: () => setState(() => _shift--),
              icon: const Icon(Icons.chevron_right_rounded, size: 30),
            ),
            Expanded(
              child: Column(children: [
                Text('${hijriMonthName(l, month)} $year', style: AppText.display(20)),
                Text(gregorian, style: AppText.muted(12.5)),
              ]),
            ),
            IconButton(
              tooltip: l.next,
              onPressed: () => setState(() => _shift++),
              icon: const Icon(Icons.chevron_left_rounded, size: 30),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            for (final d in weekdays)
              Expanded(child: Text(d, textAlign: TextAlign.center, style: AppText.muted(11.5))),
          ]),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.82,
            children: [
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (var d = 1; d <= length; d++)
                _DayCell(
                  hijri: HijriDate(year, month, d),
                  gregorian: first.addDays(d - 1),
                  isToday: first.addDays(d - 1) == today,
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l.thisMonth, style: AppText.display(16)),
          const SizedBox(height: 8),
          ..._occasionsOfMonth(l, cal, year, month),
        ],
      ),
    );
  }

  List<Widget> _occasionsOfMonth(AppLocalizations l, HijriCalendarModel cal, int year, int month) {
    final list = [for (final o in Occasion.values) if (o.month == month) o];
    return [
      if (list.isEmpty) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(l.noOccasions, style: AppText.muted(13))),
      for (final o in list)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Icon(Icons.circle, size: 8, color: AppColors.dawn),
            const SizedBox(width: 10),
            Expanded(child: Text(occasionLabel(l, o), style: AppText.body(14))),
            Text(hijriDateLabel(l, HijriDate(year, month, o.day)), style: AppText.muted(12.5)),
          ]),
        ),
      Row(children: [
        Icon(Icons.circle, size: 8, color: AppColors.sage),
        const SizedBox(width: 10),
        Expanded(child: Text(l.whiteDays, style: AppText.body(14))),
        Text('13 – 15 ${hijriMonthName(l, month)}', style: AppText.muted(12.5)),
      ]),
    ];
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.hijri, required this.gregorian, required this.isToday});
  final HijriDate hijri;
  final LocalDate gregorian;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final occasion = occasionsOn(hijri).isNotEmpty;
    final white = isWhiteDay(hijri);
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: isToday ? AppColors.dawn.withValues(alpha: 0.16) : null,
        border: isToday ? Border.all(color: AppColors.dawn) : null,
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('${hijri.day}',
            style: AppText.display(17, color: occasion ? AppColors.dawn : AppColors.text)),
        Text('${gregorian.day}', style: AppText.muted(10.5)),
        const SizedBox(height: 2),
        Container(
          width: 5,
          height: 5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: occasion ? AppColors.dawn : white ? AppColors.sage : Colors.transparent,
          ),
        ),
      ]),
    );
  }
}
