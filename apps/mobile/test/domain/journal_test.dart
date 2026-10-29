import 'package:athar/domain/events/act_event.dart';
import 'package:athar/domain/shared/local_date.dart';
import 'package:athar/domain/tadabbur/journal.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime.utc(2026, 10, 1, 5);
var _n = 0;
ActEvent ev(EventPayload p, {int minutes = 0}) {
  final at = t0.add(Duration(minutes: minutes));
  return ActEvent(
      id: '${_n++}', payload: p, occurredAt: at, recordedAt: at,
      localDate: LocalDate.fromDateTime(at), deviceId: 'a');
}

NoteWritten note(String id, {int surah = 2, int from = 1, int to = 1, String text = 'x', List<String> tags = const []}) =>
    NoteWritten(noteId: id, surah: surah, ayahFrom: from, ayahTo: to, text: text, tags: tags);

void main() {
  test('note events round-trip through JSON', () {
    for (final p in <EventPayload>[
      note('n1', surah: 94, from: 5, to: 6, text: 'يسران', tags: ['الصبر']),
      const NoteEdited(noteId: 'n1', text: 'y', tags: ['أمل']),
      const NoteDeleted(noteId: 'n1'),
    ]) {
      final back = ActEvent.fromJson(ev(p).toJson()).payload;
      expect(back.runtimeType, p.runtimeType);
      expect(back.toJson(), p.toJson());
    }
  });

  test('edits replace text and tags; deletion hides the note', () {
    final notes = replayNotes([
      ev(note('a', text: 'first', tags: ['صبر'])),
      ev(note('b', text: 'other'), minutes: 1),
      ev(const NoteEdited(noteId: 'a', text: 'second', tags: ['شكر']), minutes: 2),
      ev(const NoteDeleted(noteId: 'b'), minutes: 3),
      ev(const NoteEdited(noteId: 'ghost', text: 'z'), minutes: 4),
    ]);
    expect(notes.map((n) => n.id), ['a']);
    expect(notes.single.text, 'second');
    expect(notes.single.tags, ['شكر']);
    expect(notes.single.editedAt, isNot(notes.single.writtenAt));
  });

  test('notes on ayat that do not exist are ignored', () {
    final notes = replayNotes([
      ev(note('ok', surah: 1, from: 1, to: 7)),
      ev(note('past-end', surah: 1, from: 7, to: 8)),
      ev(note('reversed', surah: 2, from: 5, to: 4)),
      ev(note('no-surah', surah: 115)),
    ]);
    expect(notes.map((n) => n.id), ['ok']);
    expect(notes.single.covers(1, 4), isTrue);
    expect(notes.single.covers(2, 4), isFalse);
  });

  test('newest notes come first', () {
    final notes = replayNotes([ev(note('old')), ev(note('new'), minutes: 5)]);
    expect(notes.map((n) => n.id), ['new', 'old']);
  });

  test('tags are cleaned and deduplicated across spelling variants', () {
    expect(normalizeTags(['#الصبر', ' الصبـــر ', 'رحمة  الله', '', 'الرحمة', 'الرحمه']),
        ['الصبر', 'رحمة الله', 'الرحمة']);
  });

  test('search ignores harakat, alef forms and ta marbuta', () {
    final notes = replayNotes([
      ev(note('a', text: 'إِنَّ مَعَ العسر يسراً، فالرحمة قريبة', tags: ['أمل'])),
      ev(note('b', text: 'عن الشكر', tags: ['نعمة']), minutes: 1),
    ]);
    expect(searchNotes(notes, 'الرحمه').map((n) => n.id), ['a']);
    expect(searchNotes(notes, 'ان العسر').map((n) => n.id), ['a']);
    expect(searchNotes(notes, 'امل').map((n) => n.id), ['a']);
    expect(searchNotes(notes, 'نعمه').map((n) => n.id), ['b']);
    expect(searchNotes(notes, '  ').length, 2);
    expect(searchNotes(notes, 'غائب'), isEmpty);
  });

  test('tag counts and the links between themes', () {
    final notes = replayNotes([
      ev(note('a', tags: ['صبر', 'يقين'])),
      ev(note('b', tags: ['صبر', 'يقين', 'دعاء']), minutes: 1),
      ev(note('c', tags: ['دعاء']), minutes: 2),
    ]);
    expect(tagCounts(notes), [('دعاء', 2), ('صبر', 2), ('يقين', 2)]);
    final links = tagLinks(notes);
    expect(links.first, ('صبر', 'يقين', 2));
    expect(links, hasLength(3));
  });

  test('related notes share a theme, most shared first', () {
    final notes = replayNotes([
      ev(note('a', tags: ['صبر', 'يقين'])),
      ev(note('b', tags: ['صبر']), minutes: 1),
      ev(note('c', tags: ['صبر', 'يقين']), minutes: 2),
      ev(note('d', tags: ['شكر']), minutes: 3),
    ]);
    final a = notes.firstWhere((n) => n.id == 'a');
    expect(relatedNotes(notes, a).map((n) => n.id), ['c', 'b']);
  });
}
