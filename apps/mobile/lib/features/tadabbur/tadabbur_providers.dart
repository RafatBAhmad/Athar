import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../domain/events/act_event.dart';
import '../../domain/tadabbur/journal.dart';

/// The whole journal, newest first.
final notesProvider = StreamProvider<List<Note>>((ref) => ref
    .watch(eventStoreProvider)
    .watchTypes({NoteWritten.kType, NoteEdited.kType, NoteDeleted.kType})
    .map(replayNotes));

/// Writes journal changes as events. Nothing is ever overwritten.
class NoteActions {
  NoteActions(this._ref);
  final Ref _ref;
  static const _uuid = Uuid();

  Future<void> _append(EventPayload p) =>
      _ref.read(eventStoreProvider).append(p, day: _ref.read(worshipDayProvider).date);

  Future<void> write({
    required int surah,
    required int ayahFrom,
    required int ayahTo,
    required String text,
    required List<String> tags,
  }) =>
      _append(NoteWritten(
        noteId: _uuid.v7(),
        surah: surah,
        ayahFrom: ayahFrom,
        ayahTo: ayahTo,
        text: text.trim(),
        tags: normalizeTags(tags),
      ));

  Future<void> edit(String noteId, {required String text, required List<String> tags}) =>
      _append(NoteEdited(noteId: noteId, text: text.trim(), tags: normalizeTags(tags)));

  Future<void> delete(String noteId) => _append(NoteDeleted(noteId: noteId));
}

final noteActionsProvider = Provider(NoteActions.new);
