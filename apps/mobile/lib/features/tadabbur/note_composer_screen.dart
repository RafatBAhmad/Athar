import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_data/quran_data.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/tadabbur/journal.dart';
import '../../l10n/gen/app_localizations.dart';
import 'tadabbur_providers.dart';

/// Writes a new reflection, or edits one when [noteId] is given. An edit
/// keeps the ayat and changes the text and themes.
class NoteComposerScreen extends ConsumerStatefulWidget {
  const NoteComposerScreen({super.key, this.surah = 1, this.ayah = 1, this.noteId});
  final int surah;
  final int ayah;
  final String? noteId;

  @override
  ConsumerState<NoteComposerScreen> createState() => _NoteComposerScreenState();
}

class _NoteComposerScreenState extends ConsumerState<NoteComposerScreen> {
  final _text = TextEditingController();
  final _tagInput = TextEditingController();
  final _tags = <String>[];
  late int _surah = widget.surah.clamp(1, QuranIndex.surahCount);
  late int _from = widget.ayah.clamp(1, QuranIndex.surah(_surah).ayahCount);
  late int _to = _from;
  bool _loaded = false;
  bool _saving = false;

  bool get _editing => widget.noteId != null;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    _tagInput.dispose();
    super.dispose();
  }

  /// Fills the form from the note being edited, once it has loaded.
  void _loadExisting(List<Note> notes) {
    if (_loaded || !_editing) return;
    final n = notes.where((n) => n.id == widget.noteId).firstOrNull;
    if (n == null) return;
    _loaded = true;
    _surah = n.surah;
    _from = n.ayahFrom;
    _to = n.ayahTo;
    _text.text = n.text;
    _tags.addAll(n.tags);
  }

  void _addTag(String raw) {
    final t = normalizeTag(raw.replaceAll('،', '').replaceAll(',', ''));
    setState(() {
      if (t.isNotEmpty && !_tags.map(foldArabic).contains(foldArabic(t))) _tags.add(t);
      _tagInput.clear();
    });
  }

  Future<void> _save() async {
    if (_tagInput.text.trim().isNotEmpty) _addTag(_tagInput.text);
    setState(() => _saving = true);
    final actions = ref.read(noteActionsProvider);
    if (_editing) {
      await actions.edit(widget.noteId!, text: _text.text, tags: _tags);
    } else {
      await actions.write(surah: _surah, ayahFrom: _from, ayahTo: _to, text: _text.text, tags: _tags);
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    context.pop();
    messenger.showSnackBar(SnackBar(content: Text(l.noteSaved)));
  }

  Future<void> _pickSurah() async {
    final picked = await showSurahPicker(context);
    if (picked != null) {
      setState(() {
        _surah = picked;
        _from = 1;
        _to = 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final notes = ref.watch(notesProvider).value ?? const <Note>[];
    _loadExisting(notes);
    final quran = ref.watch(quranTextProvider).value;
    final count = QuranIndex.surah(_surah).ayahCount;
    final suggestions = [
      for (final (t, _) in tagCounts(notes))
        if (!_tags.contains(t)) t
    ].take(8);

    DropdownButtonFormField<int> ayahField(String label, int value, int min, ValueChanged<int> onChanged) =>
        DropdownButtonFormField<int>(
          initialValue: value,
          isExpanded: true,
          menuMaxHeight: 320,
          decoration: _decoration(label),
          items: [for (var a = min; a <= count; a++) DropdownMenuItem(value: a, child: Text('$a'))],
          onChanged: _editing ? null : (v) => onChanged(v!),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(_editing ? l.editNote : l.newNote),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton(
              onPressed: _saving || _text.text.trim().isEmpty ? null : _save,
              child: Text(l.save),
            ),
          ),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
        Row(children: [
          Expanded(
            flex: 3,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: _editing ? null : _pickSurah,
              child: InputDecorator(
                decoration: _decoration(l.composerSurah),
                child: Text(QuranIndex.surah(_surah).name, style: AppText.body(15)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: ayahField(l.composerFrom, _from, 1, (v) => setState(() {
                  _from = v;
                  if (_to < v) _to = v;
                })),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            // Keyed so the field resets when "from" moves past it.
            child: KeyedSubtree(
              key: ValueKey('to-$_surah-$_from'),
              child: ayahField(l.composerTo, _to, _from, (v) => setState(() => _to = v)),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        if (quran != null)
          Panel(child: AyatText(quran: quran, surah: _surah, from: _from, to: _to)),
        const SizedBox(height: 14),
        TextField(
          controller: _text,
          minLines: 5,
          maxLines: 12,
          textCapitalization: TextCapitalization.sentences,
          decoration: _decoration(null).copyWith(hintText: l.composerHint),
        ),
        const SizedBox(height: 16),
        Text(l.composerTags, style: AppText.muted(13)),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final t in _tags)
            InputChip(label: Text(t), onDeleted: () => setState(() => _tags.remove(t))),
        ]),
        const SizedBox(height: 6),
        TextField(
          controller: _tagInput,
          textInputAction: TextInputAction.done,
          onSubmitted: _addTag,
          onChanged: (v) {
            if (v.endsWith('،') || v.endsWith(',')) _addTag(v);
          },
          decoration: _decoration(null).copyWith(
            hintText: l.composerTagsHint,
            prefixIcon: const Icon(Icons.tag_rounded, size: 20),
          ),
        ),
        if (suggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final t in suggestions)
              ActionChip(
                avatar: const Icon(Icons.add_rounded, size: 16),
                label: Text(t),
                onPressed: () => _addTag(t),
              ),
          ]),
        ],
      ]),
    );
  }

  InputDecoration _decoration(String? label) => InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.panel2,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      );
}

/// Ayat [from]..[to] of [surah], verbatim from the verified text, each
/// followed by its number.
class AyatText extends StatelessWidget {
  const AyatText({
    super.key,
    required this.quran,
    required this.surah,
    required this.from,
    required this.to,
    this.maxLines,
    this.size = 21,
  });

  final QuranText quran;
  final int surah;
  final int from;
  final int to;
  final int? maxLines;
  final double size;

  static String _digits(int n) =>
      n.toString().split('').map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

  @override
  Widget build(BuildContext context) {
    final parts = <String>[];
    for (var a = from; a <= to; a++) {
      final ref = (surah, a);
      final body = quran.splitBasmala(ref)?.$2 ?? quran.ayah(ref);
      parts.add('$body ﴿${_digits(a)}﴾');
    }
    return Text(
      parts.join(' '),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      textAlign: TextAlign.justify,
      style: AppText.quran(size),
    );
  }
}

/// A searchable list of the 114 surahs. Returns the chosen surah number.
Future<int?> showSurahPicker(BuildContext context) => showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      builder: (_) => const FractionallySizedBox(heightFactor: 0.85, child: _SurahPicker()),
    );

class _SurahPicker extends StatefulWidget {
  const _SurahPicker();

  @override
  State<_SurahPicker> createState() => _SurahPickerState();
}

class _SurahPickerState extends State<_SurahPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final q = foldArabic(_q.trim());
    final list = [
      for (final s in QuranIndex.surahs)
        if (q.isEmpty ||
            foldArabic(s.name).contains(q) ||
            s.transliteration.toLowerCase().contains(q) ||
            '${s.number}' == q)
          s
    ];
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: TextField(
          autofocus: false,
          onChanged: (v) => setState(() => _q = v),
          decoration: InputDecoration(
            hintText: l.searchSurah,
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: AppColors.panel2,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      ),
      Expanded(
        child: ListView.builder(
          itemCount: list.length,
          itemBuilder: (_, i) {
            final s = list[i];
            return ListTile(
              leading: SizedBox(width: 32, child: Text('${s.number}', style: AppText.muted(13))),
              title: Text(s.name, style: AppText.body(15)),
              trailing: Text(l.ayatCount(s.ayahCount), style: AppText.muted(12)),
              onTap: () => Navigator.pop(context, s.number),
            );
          },
        ),
      ),
    ]);
  }
}
