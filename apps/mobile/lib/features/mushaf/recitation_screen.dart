import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quran_data/quran_data.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/events/act_event.dart';
import '../../domain/memorization/mushaf.dart';
import '../../domain/memorization/recitation.dart';
import '../../l10n/gen/app_localizations.dart';
import 'mushaf_reader_screen.dart';
import 'strength_colors.dart';

/// Recites [pages] from memory, one after another, ayah by ayah. Each page
/// is recorded as a review with the ayat it stumbled on.
class RecitationScreen extends ConsumerStatefulWidget {
  const RecitationScreen({super.key, required this.pages});
  final List<int> pages;

  @override
  ConsumerState<RecitationScreen> createState() => _RecitationScreenState();
}

class _RecitationScreenState extends ConsumerState<RecitationScreen> {
  final _scroll = ScrollController();
  int _index = 0;
  PageRecitation? _r;
  bool _saved = false;

  int get _page => widget.pages[_index];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Applies [change] and keeps the ayah being recited in view.
  void _act(void Function(PageRecitation r) change) {
    final r = _r!;
    setState(() => change(r));
    if (r.done && !_saved) {
      _saved = true;
      HapticFeedback.mediumImpact();
      ref.read(memorizationActionsProvider).recited(r);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  void _nextPage() => setState(() {
        _index++;
        _r = null;
        _saved = false;
      });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final quran = ref.watch(quranTextProvider).value;
    if (quran != null) _r ??= PageRecitation.of(_page, quran);
    final r = _r;
    final weak = ref.watch(weakAyatProvider).value?[_page] ?? const <int>{};

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.reciteTitle, style: AppText.display(18)),
          Text(
            widget.pages.length == 1
                ? l.pageAndJuz(_page, Mushaf.juzOf(_page))
                : '${l.pageAndJuz(_page, Mushaf.juzOf(_page))} · ${l.recitePageOf(_index + 1, widget.pages.length)}',
            style: AppText.muted(12),
          ),
        ]),
      ),
      bottomNavigationBar: r == null
          ? null
          : r.done
              ? _Summary(
                  recitation: r,
                  hasNext: _index + 1 < widget.pages.length,
                  onNext: _nextPage,
                )
              : _Controls(recitation: r, onAct: _act),
      body: r == null || quran == null
          ? Center(child: Text(l.loadingQuran, style: AppText.muted(13)))
          : Column(children: [
              LinearProgressIndicator(
                value: r.current / r.ayat.length,
                minHeight: 3,
                backgroundColor: AppColors.panel2,
                color: AppColors.dawn,
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                  child: _RecitedText(recitation: r, quran: quran, weakBefore: weak),
                ),
              ),
            ]),
    );
  }
}

/// The page so far: recited ayat coloured by how they went, the current
/// ayah up to the words shown, and nothing of what comes after.
class _RecitedText extends StatelessWidget {
  const _RecitedText({required this.recitation, required this.quran, required this.weakBefore});
  final PageRecitation recitation;
  final QuranText quran;
  final Set<int> weakBefore;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = recitation;
    final base = AppText.quran(23);
    final blocks = <Widget>[];
    var spans = <InlineSpan>[];

    void flush() {
      if (spans.isEmpty) return;
      blocks.add(Text.rich(TextSpan(children: spans), textAlign: TextAlign.justify));
      spans = [];
    }

    final last = r.done ? r.ayat.length - 1 : r.current;
    for (var k = 0; k <= last; k++) {
      final index = r.ayat[k];
      final ref = QuranIndex.refAt(index);
      final (surah, ayah) = ref;
      if (ayah == 1) {
        flush();
        blocks.add(SurahBanner(name: QuranIndex.surah(surah).name));
        if (quran.splitBasmala(ref) case (final basmala, _)) {
          blocks.add(Text(basmala, textAlign: TextAlign.center, style: base));
        }
      }
      final words = r.words[k];
      final isCurrent = !r.done && k == r.current;
      final shown = isCurrent ? r.shownWords : words.length;
      final color = switch (r.results[index]) {
        AyahResult.mistake => AppColors.rose,
        AyahResult.hesitated => AppColors.dawn,
        _ => isCurrent ? AppColors.glow : AppColors.quranInk,
      };
      spans.add(TextSpan(text: words.take(shown).join(' '), style: base.copyWith(color: color)));
      if (isCurrent && !r.revealed) {
        spans.add(TextSpan(text: ' … ', style: base.copyWith(color: AppColors.muted)));
      } else {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: AyahMarker(ayah, weak: weakBefore.contains(index)),
        ));
      }
      spans.add(const TextSpan(text: ' '));
    }
    flush();

    final current = r.done ? null : r.ayat[r.current];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (r.current == 0 && !r.revealed)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(l.reciteHint, textAlign: TextAlign.center, style: AppText.muted(12.5)),
        ),
      ...blocks,
      if (current != null && weakBefore.contains(current))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.flag_rounded, size: 16, color: AppColors.rose),
            const SizedBox(width: 6),
            Text(l.weakLastTime, style: AppText.body(12.5, color: AppColors.rose)),
          ]),
        ),
    ]);
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.recitation, required this.onAct});
  final PageRecitation recitation;
  final void Function(void Function(PageRecitation r)) onAct;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final r = recitation;
    return Container(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.panel,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: r.revealed
          ? Row(children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.rose),
                  onPressed: () => onAct((r) => r.mark(AyahResult.mistake)),
                  child: Text(l.ayahMistake),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => onAct((r) => r.mark(AyahResult.hesitated)),
                  child: Text(l.ayahHesitated),
                ),
              ),
              // After a hint the best an ayah can be is a hesitation.
              if (!r.hinted) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => onAct((r) => r.mark(AyahResult.correct)),
                    child: Text(l.ayahCorrect),
                  ),
                ),
              ],
            ])
          : Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                  onPressed: () => onAct((r) => r.hint()),
                  label: Text(l.hintWord),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: FilledButton(onPressed: () => onAct((r) => r.reveal()), child: Text(l.showAyah)),
              ),
            ]),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.recitation, required this.hasNext, required this.onNext});
  final PageRecitation recitation;
  final bool hasNext;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final r = recitation;
    final memory = ref.watch(pageMemoryProvider).value?[r.page];
    final now = ref.watch(clockProvider)();
    final (label, color) = switch (r.grade) {
      ReviewGrade.easy => (l.gradeEasy, AppColors.sage),
      ReviewGrade.good => (l.gradeGood, AppColors.sage),
      ReviewGrade.hard => (l.gradeHard, AppColors.dawn),
      ReviewGrade.again => (l.gradeAgain, AppColors.rose),
    };
    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 12 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.panel,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(l.pageRecited(r.page), style: AppText.display(17))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(label, style: AppText.body(13, color: color, w: FontWeight.w500)),
          ),
        ]),
        const SizedBox(height: 6),
        Text(
          '${l.mistakesCount(r.mistakes)} · ${l.hesitationsCount(r.hesitations)}',
          style: AppText.muted(13),
        ),
        if (memory != null)
          Text('${l.nextReview}: ${nextReviewLabel(l, memory, now)}', style: AppText.muted(13)),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: hasNext ? onNext : () => Navigator.pop(context),
          child: Text(hasNext ? l.nextPageToRecite : l.finish),
        ),
      ]),
    );
  }
}
