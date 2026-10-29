import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_data/quran_data.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/tadabbur/journal.dart';
import '../../l10n/gen/app_localizations.dart';
import '../mushaf/strength_colors.dart';
import 'note_composer_screen.dart';
import 'tadabbur_providers.dart';

/// "Surah from–to", e.g. "الشرح 5–6".
String ayahLabel(AppLocalizations l, Note n) => n.ayahFrom == n.ayahTo
    ? l.ayahRef(QuranIndex.surah(n.surah).name, n.ayahFrom)
    : l.ayahRange(QuranIndex.surah(n.surah).name, n.ayahFrom, n.ayahTo);

/// The tadabbur journal: reflections tied to ayat, searchable, grouped by
/// the themes the user gives them.
class TadabburScreen extends ConsumerStatefulWidget {
  const TadabburScreen({super.key});

  @override
  ConsumerState<TadabburScreen> createState() => _TadabburScreenState();
}

class _TadabburScreenState extends ConsumerState<TadabburScreen> {
  final _search = TextEditingController();
  String? _tag;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final notes = ref.watch(notesProvider).value ?? const <Note>[];
    final quran = ref.watch(quranTextProvider).value;
    final now = ref.watch(clockProvider)();
    final counts = tagCounts(notes);
    var shown = searchNotes(notes, _search.text);
    if (_tag != null) shown = [for (final n in shown) if (n.tags.contains(_tag)) n];

    return Scaffold(
      appBar: AppBar(title: Text(l.tabTadabbur)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/note/new'),
        icon: const Icon(Icons.edit_rounded),
        label: Text(l.newNote),
      ),
      body: notes.isEmpty
          ? _Empty()
          : ListView(padding: const EdgeInsets.fromLTRB(16, 0, 16, 96), children: [
              Text(l.tadabburSubtitle(notes.length), style: AppText.muted(12)),
              const SizedBox(height: 10),
              TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l.searchNotes,
                  prefixIcon: const Icon(Icons.search_rounded),
                  isDense: true,
                  filled: true,
                  fillColor: AppColors.panel2,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              if (counts.length >= 2) ...[
                const SizedBox(height: 12),
                Panel(
                  title: l.themesTitle,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(l.themesHint, style: AppText.muted(12)),
                    ThemesGraph(
                      counts: counts,
                      links: tagLinks(notes),
                      selected: _tag,
                      onTag: (t) => setState(() => _tag = _tag == t ? null : t),
                    ),
                  ]),
                ),
              ],
              if (counts.isNotEmpty) ...[
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    ChoiceChip(
                      label: Text(l.allNotes),
                      selected: _tag == null,
                      onSelected: (_) => setState(() => _tag = null),
                    ),
                    for (final (t, c) in counts) ...[
                      const SizedBox(width: 6),
                      ChoiceChip(
                        label: Text('$t · $c'),
                        selected: _tag == t,
                        onSelected: (_) => setState(() => _tag = _tag == t ? null : t),
                      ),
                    ],
                  ]),
                ),
              ],
              const SizedBox(height: 12),
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(l.noResults, textAlign: TextAlign.center, style: AppText.muted(13)),
                ),
              for (final n in shown) ...[
                NoteCard(note: n, quran: quran, now: now, onTap: () => showNoteSheet(context, n.id)),
                const SizedBox(height: 10),
              ],
            ]),
    );
  }
}

class _Empty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.auto_stories_rounded, size: 44, color: AppColors.dawn.withValues(alpha: 0.8)),
          const SizedBox(height: 14),
          Text(l.emptyJournalTitle, style: AppText.display(20)),
          const SizedBox(height: 8),
          Text(l.emptyJournalBody, textAlign: TextAlign.center, style: AppText.muted(13.5)),
        ]),
      ),
    );
  }
}

/// A reflection with its ayat, shortened.
class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, required this.quran, required this.now, required this.onTap});
  final Note note;
  final DateTime now;
  final QuranText? quran;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: AppColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Icon(Icons.format_quote_rounded, size: 18, color: AppColors.dawn.withValues(alpha: 0.9)),
              const SizedBox(width: 6),
              Expanded(child: Text(ayahLabel(l, note), style: AppText.body(13, color: AppColors.dawn))),
              Text(agoDays(l, note.writtenAt.toLocal(), now), style: AppText.muted(11.5)),
            ]),
            if (quran != null) ...[
              const SizedBox(height: 8),
              AyatText(quran: quran!, surah: note.surah, from: note.ayahFrom, to: note.ayahTo, maxLines: 2, size: 18),
            ],
            const SizedBox(height: 8),
            Text(note.text, maxLines: 4, overflow: TextOverflow.ellipsis, style: AppText.body(14.5)),
            if (note.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 4, children: [
                for (final t in note.tags) _TagPill(t),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill(this.tag);
  final String tag;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.sage.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text('#$tag', style: AppText.body(12, color: AppColors.sage)),
      );
}

/// The whole reflection: its ayat, the text, related reflections, and
/// edit, delete and open-in-mushaf actions.
Future<void> showNoteSheet(BuildContext context, String noteId) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      builder: (_) => _NoteSheet(noteId: noteId),
    );

class _NoteSheet extends ConsumerWidget {
  const _NoteSheet({required this.noteId});
  final String noteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final notes = ref.watch(notesProvider).value ?? const <Note>[];
    final note = notes.where((n) => n.id == noteId).firstOrNull;
    final quran = ref.watch(quranTextProvider).value;
    if (note == null) return const SizedBox(height: 120);
    final related = relatedNotes(notes, note);

    Future<void> delete() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.deleteNoteConfirm),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.deleteNote)),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      await ref.read(noteActionsProvider).delete(note.id);
      messenger.showSnackBar(SnackBar(content: Text(l.noteDeleted)));
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(ayahLabel(l, note), style: AppText.display(18, color: AppColors.dawn)),
          const SizedBox(height: 10),
          if (quran != null)
            Panel(child: AyatText(quran: quran, surah: note.surah, from: note.ayahFrom, to: note.ayahTo)),
          const SizedBox(height: 14),
          SelectableText(note.text, style: AppText.body(15.5)),
          if (note.tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 4, children: [for (final t in note.tags) _TagPill(t)]),
          ],
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(l.openInMushaf),
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/page/${QuranIndex.pageOf((note.surah, note.ayahFrom))}');
                },
              ),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              tooltip: l.editNote,
              icon: const Icon(Icons.edit_rounded),
              onPressed: () {
                Navigator.pop(context);
                context.push('/note/${note.id}/edit');
              },
            ),
            const SizedBox(width: 4),
            IconButton.outlined(
              tooltip: l.deleteNote,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: delete,
            ),
          ]),
          if (related.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(l.relatedNotes, style: AppText.display(15)),
            const SizedBox(height: 8),
            for (final r in related) ...[
              NoteCard(
                note: r,
                quran: quran,
                now: ref.watch(clockProvider)(),
                onTap: () {
                  Navigator.pop(context);
                  showNoteSheet(context, r.id);
                },
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

/// The user's themes as a small network: bigger circles are used more,
/// thicker lines join themes that meet on the same ayah.
class ThemesGraph extends StatelessWidget {
  const ThemesGraph({
    super.key,
    required this.counts,
    required this.links,
    required this.selected,
    required this.onTag,
    this.maxNodes = 8,
  });

  final List<(String, int)> counts;
  final List<(String, String, int)> links;
  final String? selected;
  final ValueChanged<String> onTag;
  final int maxNodes;

  @override
  Widget build(BuildContext context) {
    final nodes = counts.take(maxNodes).toList();
    return LayoutBuilder(builder: (context, c) {
      final size = Size(c.maxWidth, 220);
      final layout = _layout(nodes, size);
      return GestureDetector(
        onTapUp: (d) {
          for (final (tag, center, r) in layout) {
            if ((d.localPosition - center).distance <= r + 10) return onTag(tag);
          }
        },
        child: CustomPaint(
          size: size,
          painter: _GraphPainter(
            layout: layout,
            links: links,
            selected: selected,
            textDirection: Directionality.of(context),
          ),
        ),
      );
    });
  }

  /// Places the most used theme in the middle and the rest on a ring.
  static List<(String, Offset, double)> _layout(List<(String, int)> nodes, Size size) {
    if (nodes.isEmpty) return const [];
    final maxCount = nodes.first.$2;
    double radius(int count) => 14 + 14 * math.sqrt(count / maxCount);
    final center = size.center(Offset.zero);
    final ring = math.min(size.width / 2 - 48, size.height / 2 - 34);
    final out = <(String, Offset, double)>[(nodes.first.$1, center, radius(nodes.first.$2))];
    final rest = nodes.length - 1;
    for (var i = 0; i < rest; i++) {
      final angle = -math.pi / 2 + 2 * math.pi * i / rest;
      final p = center + Offset(math.cos(angle) * ring * 1.35, math.sin(angle) * ring);
      out.add((nodes[i + 1].$1, p, radius(nodes[i + 1].$2)));
    }
    return out;
  }
}

class _GraphPainter extends CustomPainter {
  _GraphPainter({required this.layout, required this.links, required this.selected, required this.textDirection});

  final List<(String, Offset, double)> layout;
  final List<(String, String, int)> links;
  final String? selected;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final at = {for (final (t, p, _) in layout) t: p};
    final maxW = links.isEmpty ? 1 : links.first.$3;
    for (final (a, b, w) in links) {
      final pa = at[a], pb = at[b];
      if (pa == null || pb == null) continue;
      final lit = selected == null || selected == a || selected == b;
      canvas.drawLine(
        pa,
        pb,
        Paint()
          ..color = AppColors.dawn.withValues(alpha: lit ? 0.25 + 0.4 * w / maxW : 0.08)
          ..strokeWidth = 1 + 3 * w / maxW,
      );
    }
    for (final (tag, p, r) in layout) {
      final on = selected == tag;
      final dim = selected != null && !on;
      canvas.drawCircle(p, r, Paint()..color = (on ? AppColors.dawn : AppColors.panel2).withValues(alpha: dim ? 0.5 : 1));
      canvas.drawCircle(
        p,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = AppColors.dawn.withValues(alpha: dim ? 0.3 : 0.9),
      );
      final tp = TextPainter(
        text: TextSpan(
          text: tag,
          style: AppText.body(12, color: on ? AppColors.onDawn : (dim ? AppColors.muted : AppColors.text)),
        ),
        textDirection: textDirection,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: 96);
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_GraphPainter old) => old.selected != selected || old.layout.length != layout.length || old.links != links;
}
