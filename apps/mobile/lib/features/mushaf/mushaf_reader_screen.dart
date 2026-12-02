import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_data/quran_data.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/events/act_event.dart';
import '../../domain/memorization/mushaf.dart';
import '../../domain/memorization/page_memory.dart';
import '../../domain/tadabbur/journal.dart';
import '../../l10n/gen/app_localizations.dart';
import '../tadabbur/tadabbur_providers.dart';
import '../tadabbur/tadabbur_screen.dart';
import 'strength_colors.dart';

/// Reads the mushaf page by page and records memorization and reviews.
class MushafReaderScreen extends ConsumerStatefulWidget {
  const MushafReaderScreen({super.key, required this.initialPage});
  final int initialPage;

  @override
  ConsumerState<MushafReaderScreen> createState() => _MushafReaderScreenState();
}

class _MushafReaderScreenState extends ConsumerState<MushafReaderScreen> {
  late final PageController _controller = PageController(initialPage: widget.initialPage - 1);
  late int _page = widget.initialPage;
  bool _hidden = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = ref.watch(quranTextProvider);
    final notes = ref.watch(notesProvider).value ?? const <Note>[];
    final weak = ref.watch(weakAyatProvider).value ?? const <int, Set<int>>{};
    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(Mushaf.surahNamesOn(_page).join(' · '), style: AppText.display(18)),
          Text(l.pageAndJuz(_page, Mushaf.juzOf(_page)), style: AppText.muted(12)),
        ]),
        actions: [
          IconButton(
            tooltip: _hidden ? l.showText : l.hideText,
            icon: Icon(_hidden ? Icons.visibility_rounded : Icons.visibility_off_rounded),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ],
      ),
      // In the bottom slot, so snackbars float above the buttons.
      bottomNavigationBar: text.hasValue ? _ActionBar(page: _page) : null,
      body: switch (text) {
        AsyncData(:final value) => PageView.builder(
            controller: _controller,
            itemCount: Mushaf.pageCount,
            onPageChanged: (i) => setState(() => _page = i + 1),
            itemBuilder: (_, i) => _PageBody(
              key: ValueKey(i + 1),
              page: i + 1,
              text: value,
              hidden: _hidden,
              notes: notes,
              weak: weak[i + 1] ?? const {},
              onAyah: (surah, ayah) => _showAyahSheet(context, surah, ayah, value),
            ),
          ),
        AsyncError(:final error) => Center(child: Text('$error', style: AppText.muted(13))),
        _ => Center(child: Text(l.loadingQuran, style: AppText.muted(13))),
      },
    );
  }
}

/// Reflect on an ayah, or reopen what was written on it.
void _showAyahSheet(BuildContext context, int surah, int ayah, QuranText quran) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (context) => Consumer(builder: (context, ref, _) {
      final l = AppLocalizations.of(context);
      final notes = [
        for (final n in ref.watch(notesProvider).value ?? const <Note>[])
          if (n.covers(surah, ayah)) n
      ];
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
          Text(l.reflectOnAyah(ayah), style: AppText.display(18)),
          Text(QuranIndex.surah(surah).name, style: AppText.muted(12.5)),
          const SizedBox(height: 14),
          FilledButton.icon(
            icon: const Icon(Icons.edit_rounded),
            label: Text(l.writeReflection),
            onPressed: () {
              Navigator.pop(context);
              context.push('/note/new?surah=$surah&ayah=$ayah');
            },
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l.notesOnAyah(notes.length), style: AppText.muted(13)),
            const SizedBox(height: 8),
            for (final n in notes) ...[
              NoteCard(
                note: n,
                quran: quran,
                now: ref.watch(clockProvider)(),
                onTap: () {
                  Navigator.pop(context);
                  showNoteSheet(context, n.id);
                },
              ),
              const SizedBox(height: 8),
            ],
          ],
        ]),
      );
    }),
  );
}

/// One page: surah banners, the basmala on its own line, and the ayat as
/// continuous text with numbered markers.
class _PageBody extends StatefulWidget {
  const _PageBody({
    super.key,
    required this.page,
    required this.text,
    required this.hidden,
    required this.notes,
    required this.weak,
    required this.onAyah,
  });
  final int page;
  final QuranText text;
  final bool hidden;
  final List<Note> notes;

  /// Global indexes of ayat the user stumbled on last time.
  final Set<int> weak;
  final void Function(int surah, int ayah) onAyah;

  @override
  State<_PageBody> createState() => _PageBodyState();
}

class _PageBodyState extends State<_PageBody> {
  final _revealed = <int>{};
  final _recognizers = <int, TapGestureRecognizer>{};

  @override
  void didUpdateWidget(_PageBody old) {
    super.didUpdateWidget(old);
    if (old.hidden != widget.hidden) _revealed.clear();
  }

  @override
  void dispose() {
    for (final r in _recognizers.values) {
      r.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _tap(int i) => _recognizers.putIfAbsent(
      i, () => TapGestureRecognizer()..onTap = () => setState(() => _revealed.add(i)));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final (first, last) = QuranIndex.pageRange(widget.page);
    final blocks = <Widget>[];
    var spans = <InlineSpan>[];
    final quran = AppText.quran(23);

    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(children: spans), textAlign: TextAlign.justify));
      spans = [];
    }

    for (var i = first; i <= last; i++) {
      final ref = QuranIndex.refAt(i);
      final (surah, ayah) = ref;
      var body = widget.text.atIndex(i);
      if (ayah == 1) {
        flush();
        blocks.add(SurahBanner(name: QuranIndex.surah(surah).name));
        final split = widget.text.splitBasmala(ref);
        if (split != null) {
          blocks.add(Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(split.$1, textAlign: TextAlign.center, style: quran),
          ));
          body = split.$2;
        }
      }
      final concealed = widget.hidden && !_revealed.contains(i);
      spans
        ..add(TextSpan(
          text: body,
          recognizer: widget.hidden ? _tap(i) : null,
          style: concealed
              ? quran.copyWith(color: Colors.transparent, background: Paint()..color = AppColors.panel2)
              : quran,
        ))
        ..add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: GestureDetector(
            onTap: () => widget.onAyah(surah, ayah),
            child: AyahMarker(
              ayah,
              noted: widget.notes.any((n) => n.covers(surah, ayah)),
              weak: widget.weak.contains(i),
            ),
          ),
        ))
        ..add(const TextSpan(text: ' '));
    }
    flush();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (widget.hidden)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l.tapToReveal, textAlign: TextAlign.center, style: AppText.muted(12)),
          ),
        ...blocks,
        const SizedBox(height: 12),
        Text('${widget.page}', textAlign: TextAlign.center, style: AppText.muted(13)),
      ]),
    );
  }
}

class SurahBanner extends StatelessWidget {
  const SurahBanner({super.key, required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.dawn.withValues(alpha: 0.45)),
          color: AppColors.dawn.withValues(alpha: 0.06),
        ),
        child: Text('سورة $name', textAlign: TextAlign.center, style: AppText.display(16, color: AppColors.dawn)),
      );
}

/// An ayah's number in a ring. Sage when the user reflected on it, rose
/// when they stumbled on it in their last recitation.
class AyahMarker extends StatelessWidget {
  const AyahMarker(this.number, {super.key, this.noted = false, this.weak = false});
  final int number;

  /// The user has a reflection on this ayah.
  final bool noted;

  /// The ayah was recited with a mistake or a hesitation last time.
  final bool weak;

  Color get _color => weak ? AppColors.rose : noted ? AppColors.sage : AppColors.dawn;

  static String _arabicDigits(int n) =>
      n.toString().split('').map((d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d)]).join();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: noted ? AppColors.sage.withValues(alpha: 0.16) : null,
          border: Border.all(color: weak || noted ? _color : _color.withValues(alpha: 0.7), width: weak ? 1.8 : 1.2),
        ),
        child: Text(_arabicDigits(number), style: AppText.body(11.5, color: _color)),
      );
}

/// Memorize a new page, or grade a review of a memorized one.
class _ActionBar extends ConsumerWidget {
  const _ActionBar({required this.page});
  final int page;

  static final _compact = ButtonStyle(
    padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 4, vertical: 10)),
  );

  static Widget _label(String s) => FittedBox(fit: BoxFit.scaleDown, child: Text(s, maxLines: 1));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final all = ref.watch(pageMemoryProvider).value ?? const <int, PageMemory>{};
    final memory = all[page];
    final next = nextNewPage(all, ref.watch(memorizationSettingsProvider).direction);
    final now = ref.watch(clockProvider)();
    final actions = ref.read(memorizationActionsProvider);
    final messenger = ScaffoldMessenger.of(context);

    Future<void> review(ReviewGrade g) async {
      HapticFeedback.lightImpact();
      await actions.review(page, g);
      final m = memory == null ? null : const MemoryModel().review(memory, g, now.toUtc());
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(l.reviewLogged(m == null ? '' : relativeDays(l, now, m.dueAt.toLocal())))));
    }

    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(
        color: AppColors.panel,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: memory == null && page == next
          ? _MemorizeNew(page: page)
          : memory == null
          // New memorization only moves on from An-Nas or Al-Fatiha, so a page
          // elsewhere can only be recorded as already known.
          ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(l.newStartsAt(next!), // this page is unmemorized, so next exists
                  textAlign: TextAlign.center, style: AppText.muted(12.5)),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.history_edu_rounded),
                label: Text(l.knewPageBefore),
                onPressed: () async {
                  HapticFeedback.mediumImpact();
                  await actions.recordKnown([page], PriorStrength.medium);
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l.memorizedLogged)));
                },
              ),
            ])
          : Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Text(l.howWasReview, style: AppText.muted(12.5))),
                TextButton.icon(
                  style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                  icon: const Icon(Icons.record_voice_over_rounded, size: 18),
                  label: Text(l.recitePage),
                  onPressed: () => context.push('/recite/$page'),
                ),
                const SizedBox(width: 4),
                Text('${(memory.retrievability(now) * 100).round()}%',
                    style: AppText.body(12.5, color: StrengthColors.forRecall(memory.retrievability(now).clamp(0.85, 1)))),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                for (final (g, label) in [
                  (ReviewGrade.again, l.gradeAgain),
                  (ReviewGrade.hard, l.gradeHard),
                  (ReviewGrade.good, l.gradeGood),
                  (ReviewGrade.easy, l.gradeEasy),
                ]) ...[
                  Expanded(
                    child: g == ReviewGrade.good
                        ? FilledButton(style: _compact, onPressed: () => review(g), child: _label(label))
                        : OutlinedButton(style: _compact, onPressed: () => review(g), child: _label(label)),
                  ),
                  if (g != ReviewGrade.easy) const SizedBox(width: 6),
                ],
              ]),
            ]),
    );
  }
}

/// Counts the repetitions while a new page is being memorized, then records
/// it. The count is kept per page until then, so leaving the page loses nothing.
class _MemorizeNew extends ConsumerStatefulWidget {
  const _MemorizeNew({required this.page});
  final int page;

  @override
  ConsumerState<_MemorizeNew> createState() => _MemorizeNewState();
}

class _MemorizeNewState extends ConsumerState<_MemorizeNew> {
  String get _key => 'memo.reps.${widget.page}';
  int get _count => ref.read(sharedPreferencesProvider).getInt(_key) ?? 0;

  Future<void> _set(int n) async {
    await ref.read(sharedPreferencesProvider).setInt(_key, n < 0 ? 0 : n);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final n = _count;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        IconButton(
          tooltip: l.repeatLess,
          onPressed: n > 0 ? () => _set(n - 1) : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        Expanded(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
            onPressed: () {
              HapticFeedback.selectionClick();
              _set(n + 1);
            },
            child: Column(children: [
              Text(l.repeatedPage(n), style: AppText.body(14, w: FontWeight.w600)),
              Text(l.repeatHint, style: AppText.muted(11.5)),
            ]),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      FilledButton.icon(
        icon: const Icon(Icons.auto_awesome_rounded),
        label: Text(l.markMemorized),
        onPressed: () async {
          HapticFeedback.mediumImpact();
          await ref.read(memorizationActionsProvider).memorizeNew(widget.page, repetitions: n);
          await ref.read(sharedPreferencesProvider).remove(_key);
          messenger
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(n > 0 ? l.memorizedAfter(n) : l.memorizedLogged)));
        },
      ),
    ]);
  }
}
