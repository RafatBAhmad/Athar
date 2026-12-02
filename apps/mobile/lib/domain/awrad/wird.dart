import '../events/act_event.dart';
import '../prayer/prayer_times.dart';
import '../shared/local_date.dart';

/// What kind of act a wird is. Drives its icon and which screen opens it.
enum WirdKind { adhkar, quran, prayer, review, reading, custom }

/// How the app reminds the user of a wird.
enum AlarmStyle {
  none,

  /// A normal notification.
  notification,

  /// A full-screen alarm that rings like an incoming call.
  call,
}

/// A recurring daily act the user commits to, anchored to a prayer.
class Wird {
  const Wird({
    required this.id,
    required this.title,
    required this.anchor,
    required this.kind,
    this.detail = '',
    this.order = 0,
    this.archived = false,
    this.alarm = AlarmStyle.none,
  });

  final String id;
  final String title;
  final String detail;
  final PrayerAnchor anchor;
  final WirdKind kind;

  /// Tie-breaker when two awrad resolve to the same time.
  final int order;
  final bool archived;
  final AlarmStyle alarm;

  Wird copyWith({
    String? title,
    String? detail,
    PrayerAnchor? anchor,
    bool? archived,
    AlarmStyle? alarm,
  }) =>
      Wird(
        id: id,
        title: title ?? this.title,
        detail: detail ?? this.detail,
        anchor: anchor ?? this.anchor,
        kind: kind,
        order: order,
        archived: archived ?? this.archived,
        alarm: alarm ?? this.alarm,
      );
}

/// Added in schema 5, so phones set up before it get it too.
const wakeAdhkar = Wird(
    id: 'adhkar-istiqaz',
    title: 'أذكار الاستيقاظ',
    anchor: PrayerAnchor(PrayerName.fajr, 0),
    kind: WirdKind.adhkar,
    order: 0);

/// Added in schema 4, so phones set up before it get it too.
const sleepAdhkar = Wird(
    id: 'adhkar-nawm',
    title: 'أذكار النوم',
    anchor: PrayerAnchor(PrayerName.isha, 60),
    kind: WirdKind.adhkar,
    order: 7);

/// The starter set a new user gets. Every item is editable.
const defaultAwrad = <Wird>[
  wakeAdhkar,
  Wird(
      id: 'adhkar-sabah',
      title: 'أذكار الصباح',
      anchor: PrayerAnchor(PrayerName.fajr, 10),
      kind: WirdKind.adhkar,
      order: 1),
  Wird(
      id: 'quran-daily',
      title: 'ورد القرآن',
      detail: 'حزب واحد',
      anchor: PrayerAnchor(PrayerName.fajr, 20),
      kind: WirdKind.quran,
      order: 2),
  Wird(
      id: 'duha',
      title: 'صلاة الضحى',
      detail: 'ركعتان',
      anchor: PrayerAnchor(PrayerName.sunrise, 20),
      kind: WirdKind.prayer,
      order: 3),
  Wird(
      id: 'review-near',
      title: 'المراجعة القريبة',
      detail: 'حسب خطة الحفظ',
      anchor: PrayerAnchor(PrayerName.asr, 10),
      kind: WirdKind.review,
      order: 4),
  Wird(
      id: 'adhkar-masa',
      title: 'أذكار المساء',
      anchor: PrayerAnchor(PrayerName.asr, 30),
      kind: WirdKind.adhkar,
      order: 5),
  Wird(
      id: 'reading',
      title: 'قراءة 10 صفحات',
      detail: 'من كتاب تختاره',
      anchor: PrayerAnchor(PrayerName.isha, 30),
      kind: WirdKind.reading,
      order: 6),
  sleepAdhkar,
  Wird(
      id: 'qiyam',
      title: 'قيام الليل',
      detail: 'ركعتان على الأقل',
      anchor: PrayerAnchor(PrayerName.nextFajr, -60),
      kind: WirdKind.prayer,
      order: 8),
];

/// Where a new wird goes in the list: after every other.
int nextWirdOrder(Iterable<Wird> awrad) => awrad.isEmpty ? 0 : awrad.map((w) => w.order).reduce((a, b) => a > b ? a : b) + 1;

/// A wird placed on today's timeline.
class ScheduledWird {
  const ScheduledWird({required this.wird, required this.at, required this.done});
  final Wird wird;
  final DateTime at;
  final bool done;
}

/// Orders the active awrad by their resolved time on [day].
List<ScheduledWird> scheduleDay(
  List<Wird> awrad,
  PrayerDay day,
  Set<String> doneIds,
) {
  final list = [
    for (final w in awrad)
      if (!w.archived)
        ScheduledWird(wird: w, at: w.anchor.resolve(day), done: doneIds.contains(w.id)),
  ];
  list.sort((a, b) {
    final c = a.at.compareTo(b.at);
    return c != 0 ? c : a.wird.order.compareTo(b.wird.order);
  });
  return list;
}

/// Which awrad are done on each worship day, folding completions and undos
/// in the order they were recorded.
Map<LocalDate, Set<String>> completedByDay(Iterable<ActEvent> events) {
  final sorted = events.toList()..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  final out = <LocalDate, Set<String>>{};
  for (final e in sorted) {
    switch (e.payload) {
      case WirdCompleted(:final wirdId):
        out.putIfAbsent(e.localDate, () => <String>{}).add(wirdId);
      case WirdUncompleted(:final wirdId):
        out[e.localDate]?.remove(wirdId);
      default:
        break;
    }
  }
  return out;
}
