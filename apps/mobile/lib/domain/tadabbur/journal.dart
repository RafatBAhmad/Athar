import 'package:quran_data/quran_data.dart';

import '../events/act_event.dart';

/// One reflection in the tadabbur journal, as it stands after all edits.
class Note {
  const Note({
    required this.id,
    required this.surah,
    required this.ayahFrom,
    required this.ayahTo,
    required this.text,
    required this.tags,
    required this.writtenAt,
    required this.editedAt,
  });

  final String id;
  final int surah;
  final int ayahFrom;
  final int ayahTo;
  final String text;
  final List<String> tags;
  final DateTime writtenAt;

  /// Equals [writtenAt] until the note is edited.
  final DateTime editedAt;

  bool covers(int surah, int ayah) =>
      surah == this.surah && ayah >= ayahFrom && ayah <= ayahTo;

  Note _edit(String text, List<String> tags, DateTime at) => Note(
        id: id,
        surah: surah,
        ayahFrom: ayahFrom,
        ayahTo: ayahTo,
        text: text,
        tags: tags,
        writtenAt: writtenAt,
        editedAt: at,
      );
}

/// Whether ayat [from]..[to] exist in [surah].
bool isValidRange(int surah, int from, int to) =>
    surah >= 1 &&
    surah <= QuranIndex.surahCount &&
    from >= 1 &&
    from <= to &&
    to <= QuranIndex.surah(surah).ayahCount;

/// Folds note events into the journal, newest first. Edits and deletions
/// for unknown notes are ignored, so a partial sync never crashes.
List<Note> replayNotes(Iterable<ActEvent> events) {
  final sorted = events.toList()..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  final notes = <String, Note>{};
  for (final e in sorted) {
    switch (e.payload) {
      case NoteWritten(:final noteId, :final surah, :final ayahFrom, :final ayahTo, :final text, :final tags)
          when isValidRange(surah, ayahFrom, ayahTo):
        notes[noteId] = Note(
          id: noteId,
          surah: surah,
          ayahFrom: ayahFrom,
          ayahTo: ayahTo,
          text: text,
          tags: normalizeTags(tags),
          writtenAt: e.occurredAt,
          editedAt: e.occurredAt,
        );
      case NoteEdited(:final noteId, :final text, :final tags):
        final n = notes[noteId];
        if (n != null) notes[noteId] = n._edit(text, normalizeTags(tags), e.occurredAt);
      case NoteDeleted(:final noteId):
        notes.remove(noteId);
      default:
        break;
    }
  }
  return notes.values.toList()..sort((a, b) => b.writtenAt.compareTo(a.writtenAt));
}

/// A tag as the user means it: no `#`, no tatweel, single spaces.
String normalizeTag(String raw) => raw
    .replaceAll('#', '')
    .replaceAll('ـ', '')
    .trim()
    .replaceAll(RegExp(r'\s+'), ' ');

/// Normalized, non-empty and without duplicates, in the order given.
List<String> normalizeTags(Iterable<String> raw) {
  final seen = <String>{};
  return [
    for (final t in raw.map(normalizeTag))
      if (t.isNotEmpty && seen.add(foldArabic(t))) t
  ];
}

final _harakat = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');

/// Folds Arabic spelling variants so a search finds what the user meant:
/// drops harakat and tatweel, and unifies alef, ya and ta marbuta forms.
String foldArabic(String s) => s
    .replaceAll(_harakat, '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .toLowerCase();

/// Notes whose text or tags contain every word of [query].
List<Note> searchNotes(List<Note> notes, String query) {
  final words = foldArabic(query).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return notes;
  return [
    for (final n in notes)
      if (words.every(foldArabic('${n.text} ${n.tags.join(' ')}').contains)) n
  ];
}

/// Tags by how many notes use them, most used first; ties alphabetically.
List<(String tag, int count)> tagCounts(List<Note> notes) {
  final counts = <String, int>{};
  for (final n in notes) {
    for (final t in n.tags) {
      counts[t] = (counts[t] ?? 0) + 1;
    }
  }
  return [for (final e in counts.entries) (e.key, e.value)]
    ..sort((a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : a.$1.compareTo(b.$1));
}

/// How often two tags appear on the same note: the edges of the themes graph.
/// Each pair appears once, with its tags in alphabetical order.
List<(String a, String b, int weight)> tagLinks(List<Note> notes) {
  final w = <(String, String), int>{};
  for (final n in notes) {
    final tags = n.tags.toList()..sort();
    for (var i = 0; i < tags.length; i++) {
      for (var j = i + 1; j < tags.length; j++) {
        w[(tags[i], tags[j])] = (w[(tags[i], tags[j])] ?? 0) + 1;
      }
    }
  }
  return [for (final e in w.entries) (e.key.$1, e.key.$2, e.value)]
    ..sort((x, y) => y.$3.compareTo(x.$3));
}

/// Other notes that share a tag with [note], most shared tags first, then
/// newest. This is how one ayah leads the user to another.
List<Note> relatedNotes(List<Note> notes, Note note, {int limit = 5}) {
  final mine = note.tags.toSet();
  final scored = [
    for (final n in notes)
      if (n.id != note.id)
        (n, n.tags.where(mine.contains).length)
  ].where((x) => x.$2 > 0).toList()
    ..sort((a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : b.$1.writtenAt.compareTo(a.$1.writtenAt));
  return [for (final x in scored.take(limit)) x.$1];
}
