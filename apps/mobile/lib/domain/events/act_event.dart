/// The immutable record of something the user did.
///
/// Events are only ever appended. Corrections are new events
/// (for example [WirdUncompleted] after [WirdCompleted]).
library;

import 'dart:convert';

import '../shared/local_date.dart';

/// Envelope shared by every event. The [payload] carries the typed body.
class ActEvent {
  const ActEvent({
    required this.id,
    required this.payload,
    required this.occurredAt,
    required this.recordedAt,
    required this.localDate,
    required this.deviceId,
  });

  /// UUID v7: time-ordered and globally unique, the merge key for sync.
  final String id;
  final EventPayload payload;

  /// When the act happened, in UTC.
  final DateTime occurredAt;

  /// When this device wrote the event, in UTC.
  final DateTime recordedAt;

  /// The user's calendar day when the act happened, fixed at write time.
  final LocalDate localDate;
  final String deviceId;

  String get type => payload.type;
  int get version => payload.version;

  Map<String, Object?> toJson() => {
        'id': id,
        'type': type,
        'v': version,
        'payload': payload.toJson(),
        'occurredAt': occurredAt.toUtc().millisecondsSinceEpoch,
        'recordedAt': recordedAt.toUtc().millisecondsSinceEpoch,
        'localDate': localDate.toString(),
        'deviceId': deviceId,
      };

  factory ActEvent.fromJson(Map<String, Object?> json) => ActEvent(
        id: json['id']! as String,
        payload: EventPayload.decode(
          json['type']! as String,
          (json['v'] as int?) ?? 1,
          (json['payload']! as Map).cast<String, Object?>(),
        ),
        occurredAt: DateTime.fromMillisecondsSinceEpoch(
            json['occurredAt']! as int,
            isUtc: true),
        recordedAt: DateTime.fromMillisecondsSinceEpoch(
            json['recordedAt']! as int,
            isUtc: true),
        localDate: LocalDate.parse(json['localDate']! as String),
        deviceId: json['deviceId']! as String,
      );

  String encode() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) => other is ActEvent && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

List<String> _strings(Object? v) => [for (final x in (v as List?) ?? const []) x as String];

/// Typed body of an event. Add new kinds here and to [decode].
sealed class EventPayload {
  const EventPayload();

  String get type;

  /// Schema version of this payload. Bump it and add an upcaster in
  /// [decode] when a payload's shape changes.
  int get version => 1;

  Map<String, Object?> toJson();

  static EventPayload decode(String type, int version, Map<String, Object?> j) {
    switch (type) {
      case WirdCompleted.kType:
        return WirdCompleted(wirdId: j['wirdId']! as String);
      case WirdUncompleted.kType:
        return WirdUncompleted(wirdId: j['wirdId']! as String);
      case PageMemorized.kType:
        return PageMemorized(
          page: j['page']! as int,
          stabilityDays: (j['stabilityDays'] as num?)?.toDouble(),
          repetitions: j['repetitions'] as int?,
        );
      case PageReviewed.kType:
        return PageReviewed(
          page: j['page']! as int,
          grade: ReviewGrade.values.byName(j['grade']! as String),
          mistakes: (j['mistakes'] as int?) ?? 0,
          hesitations: (j['hesitations'] as int?) ?? 0,
          weakAyat: [for (final x in (j['weakAyat'] as List?) ?? const []) x as int],
          detailed: j['weakAyat'] != null,
        );
      case DhikrSessionCompleted.kType:
        return DhikrSessionCompleted(
          setId: j['setId']! as String,
          count: j['count']! as int,
        );
      case ReadingLogged.kType:
        return ReadingLogged(
          bookId: j['bookId']! as String,
          pages: j['pages']! as int,
        );
      case IntentionSet.kType:
        return IntentionSet(text: j['text']! as String);
      case NoteWritten.kType:
        return NoteWritten(
          noteId: j['noteId']! as String,
          surah: j['surah']! as int,
          ayahFrom: j['ayahFrom']! as int,
          ayahTo: j['ayahTo']! as int,
          text: j['text']! as String,
          tags: _strings(j['tags']),
        );
      case NoteEdited.kType:
        return NoteEdited(
          noteId: j['noteId']! as String,
          text: j['text']! as String,
          tags: _strings(j['tags']),
        );
      case NoteDeleted.kType:
        return NoteDeleted(noteId: j['noteId']! as String);
      case BookAdded.kType:
        return BookAdded(
          bookId: j['bookId']! as String,
          title: j['title']! as String,
          author: (j['author'] as String?) ?? '',
          totalPages: j['totalPages']! as int,
        );
      case BookArchived.kType:
        return BookArchived(bookId: j['bookId']! as String);
      case BenefitAdded.kType:
        return BenefitAdded(
          benefitId: j['benefitId']! as String,
          bookId: j['bookId']! as String,
          text: j['text']! as String,
          question: j['question'] as String?,
          page: j['page'] as int?,
        );
      case BenefitReviewed.kType:
        return BenefitReviewed(
          benefitId: j['benefitId']! as String,
          remembered: j['remembered']! as bool,
        );
      default:
        return UnknownPayload(type: type, raw: j);
    }
  }
}

/// A wird was done on the event's [ActEvent.localDate].
final class WirdCompleted extends EventPayload {
  const WirdCompleted({required this.wirdId});
  static const kType = 'wird.completed';
  final String wirdId;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'wirdId': wirdId};
}

/// Cancels a [WirdCompleted] for the same wird and day.
final class WirdUncompleted extends EventPayload {
  const WirdUncompleted({required this.wirdId});
  static const kType = 'wird.uncompleted';
  final String wirdId;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'wirdId': wirdId};
}

/// A mushaf page (1–604) was memorized.
///
/// [stabilityDays] is set when the user records pages they already knew
/// before using the app, so well-known pages are not all due tomorrow.
final class PageMemorized extends EventPayload {
  const PageMemorized({required this.page, this.stabilityDays, this.repetitions});
  static const kType = 'page.memorized';
  final int page;
  final double? stabilityDays;

  /// How many times the user repeated the page while memorizing it, if counted.
  final int? repetitions;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() =>
      {'page': page, 'stabilityDays': ?stabilityDays, 'repetitions': ?repetitions};
}

/// How well a page was recalled during a review.
enum ReviewGrade { again, hard, good, easy }

/// A memorized page was reviewed.
///
/// A recitation session checks the page ayah by ayah: it is [detailed], and
/// [weakAyat] lists the ayat (global indexes, 0–6235) recited with a mistake
/// or a hesitation. A quick grade from the reader carries no ayah detail.
final class PageReviewed extends EventPayload {
  const PageReviewed({
    required this.page,
    required this.grade,
    this.mistakes = 0,
    this.hesitations = 0,
    this.weakAyat = const [],
    this.detailed = false,
  });
  static const kType = 'page.reviewed';
  final int page;
  final ReviewGrade grade;
  final int mistakes;
  final int hesitations;
  final List<int> weakAyat;
  final bool detailed;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {
        'page': page,
        'grade': grade.name,
        'mistakes': mistakes,
        if (detailed) ...{'hesitations': hesitations, 'weakAyat': weakAyat},
      };
}

/// A dhikr set (for example the evening adhkar) was finished.
final class DhikrSessionCompleted extends EventPayload {
  const DhikrSessionCompleted({required this.setId, required this.count});
  static const kType = 'dhikr.session';
  final String setId;
  final int count;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'setId': setId, 'count': count};
}

/// Pages read in a book.
final class ReadingLogged extends EventPayload {
  const ReadingLogged({required this.bookId, required this.pages});
  static const kType = 'reading.logged';
  final String bookId;
  final int pages;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'bookId': bookId, 'pages': pages};
}

/// The user's intention for the coming week, set during the Friday review.
final class IntentionSet extends EventPayload {
  const IntentionSet({required this.text});
  static const kType = 'intention.set';
  final String text;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'text': text};
}

/// A reflection (تدبر) on an ayah or a range of ayat in one surah.
final class NoteWritten extends EventPayload {
  const NoteWritten({
    required this.noteId,
    required this.surah,
    required this.ayahFrom,
    required this.ayahTo,
    required this.text,
    this.tags = const [],
  });
  static const kType = 'note.written';
  final String noteId;
  final int surah;
  final int ayahFrom;
  final int ayahTo;
  final String text;
  final List<String> tags;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {
        'noteId': noteId,
        'surah': surah,
        'ayahFrom': ayahFrom,
        'ayahTo': ayahTo,
        'text': text,
        'tags': tags,
      };
}

/// Replaces the text and tags of a [NoteWritten]. The original stays in the log.
final class NoteEdited extends EventPayload {
  const NoteEdited({required this.noteId, required this.text, this.tags = const []});
  static const kType = 'note.edited';
  final String noteId;
  final String text;
  final List<String> tags;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'noteId': noteId, 'text': text, 'tags': tags};
}

/// Hides a note from the journal. Compensating: nothing is erased.
final class NoteDeleted extends EventPayload {
  const NoteDeleted({required this.noteId});
  static const kType = 'note.deleted';
  final String noteId;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'noteId': noteId};
}

/// A book the user starts reading.
final class BookAdded extends EventPayload {
  const BookAdded({required this.bookId, required this.title, this.author = '', required this.totalPages});
  static const kType = 'book.added';
  final String bookId;
  final String title;
  final String author;
  final int totalPages;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() =>
      {'bookId': bookId, 'title': title, 'author': author, 'totalPages': totalPages};
}

/// Sets a book aside without finishing it. Its reading history stays.
final class BookArchived extends EventPayload {
  const BookArchived({required this.bookId});
  static const kType = 'book.archived';
  final String bookId;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'bookId': bookId};
}

/// A benefit (فائدة) the user took from a book, to be reviewed with spacing.
/// [question] is an optional prompt shown before the answer.
final class BenefitAdded extends EventPayload {
  const BenefitAdded({
    required this.benefitId,
    required this.bookId,
    required this.text,
    this.question,
    this.page,
  });
  static const kType = 'benefit.added';
  final String benefitId;
  final String bookId;
  final String text;
  final String? question;
  final int? page;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {
        'benefitId': benefitId,
        'bookId': bookId,
        'text': text,
        'question': ?question,
        'page': ?page,
      };
}

/// A benefit was reviewed: the user remembered it or not.
final class BenefitReviewed extends EventPayload {
  const BenefitReviewed({required this.benefitId, required this.remembered});
  static const kType = 'benefit.reviewed';
  final String benefitId;
  final bool remembered;
  @override
  String get type => kType;
  @override
  Map<String, Object?> toJson() => {'benefitId': benefitId, 'remembered': remembered};
}

/// An event written by a newer app version. Kept as-is so it survives
/// round trips and sync, and is ignored by projections that do not know it.
final class UnknownPayload extends EventPayload {
  const UnknownPayload({required this.type, required this.raw});
  @override
  final String type;
  final Map<String, Object?> raw;
  @override
  Map<String, Object?> toJson() => raw;
}
