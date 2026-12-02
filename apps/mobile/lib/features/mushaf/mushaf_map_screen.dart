import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/panel.dart';
import '../../domain/memorization/mushaf.dart';
import '../../domain/memorization/page_memory.dart';
import '../../l10n/gen/app_localizations.dart';
import 'mushaf_map.dart';
import 'plan_sheet.dart';
import 'strength_colors.dart';

class MushafMapScreen extends ConsumerStatefulWidget {
  const MushafMapScreen({super.key});

  @override
  ConsumerState<MushafMapScreen> createState() => _MushafMapScreenState();
}

class _MushafMapScreenState extends ConsumerState<MushafMapScreen> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final memory = ref.watch(pageMemoryProvider).value ?? const <int, PageMemory>{};
    final now = ref.watch(nowProvider).value ?? ref.watch(clockProvider)();
    final plan = ref.watch(memorizationSettingsProvider);
    final next = nextNewPage(memory, plan.direction);
    final due = memory.values.where((m) => m.isDue(now)).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.mushafTitle),
        actions: [
          IconButton(
            tooltip: l.planSettings,
            icon: const Icon(Icons.event_note_rounded),
            onPressed: () => showPlanSheet(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(l.mushafSubtitle, style: AppText.muted(12)),
          const SizedBox(height: 10),
          Row(children: [
            _Stat(label: l.statMemorized, value: (memory.length / 20).toStringAsFixed(1), unit: l.statJuz),
            const SizedBox(width: 8),
            _Stat(label: l.statDue, value: '$due', unit: l.statPage),
            const SizedBox(width: 8),
            _Stat(label: l.statNext, value: next == null ? '—' : '$next', unit: ''),
          ]),
          const SizedBox(height: 14),
          MushafMap(
            memory: memory,
            now: now,
            selected: _selected,
            nextNew: next,
            onPage: (p) async {
              setState(() => _selected = p);
              await showPageSheet(context, p);
              if (mounted) setState(() => _selected = null);
            },
            onJuz: (j) => showRecordJuzSheet(context, j),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Text(l.legendStrong, style: AppText.muted(11)),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(7),
                  gradient: LinearGradient(
                    colors: [AppColors.glow, StrengthColors.copper, StrengthColors.ember],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(l.legendFading, style: AppText.muted(11)),
            const SizedBox(width: 12),
            Container(width: 11, height: 11, decoration: BoxDecoration(color: StrengthColors.empty, borderRadius: BorderRadius.circular(3), border: Border.all(color: AppColors.line))),
            const SizedBox(width: 6),
            Text(l.legendNotYet, style: AppText.muted(11)),
          ]),
          const SizedBox(height: 8),
          Text(l.mapHint, style: AppText.muted(12)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.unit});
  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Panel(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: AppText.muted(11)),
            Text.rich(TextSpan(children: [
              TextSpan(text: value, style: AppText.display(19)),
              if (unit.isNotEmpty) TextSpan(text: ' $unit', style: AppText.muted(11)),
            ])),
          ]),
        ),
      );
}

/// Details and actions for one page.
Future<void> showPageSheet(BuildContext context, int page) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (_) => _PageSheet(page: page),
  );
}

class _PageSheet extends ConsumerWidget {
  const _PageSheet({required this.page});
  final int page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final m = ref.watch(pageMemoryProvider).value?[page];
    final now = ref.watch(clockProvider)();
    final names = Mushaf.surahNamesOn(page).join(' · ');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.pageAndJuz(page, Mushaf.juzOf(page)), style: AppText.muted(12)),
            Text(names, style: AppText.display(19)),
            const SizedBox(height: 14),
            if (m != null) ...[
              Row(children: [
                Expanded(child: Text(l.strength, style: AppText.muted(13))),
                Text('${(m.retrievability(now) * 100).round()}%',
                    style: AppText.display(22, color: StrengthColors.forRecall(m.retrievability(now).clamp(0.85, 1)))),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: m.retrievability(now),
                  minHeight: 7,
                  backgroundColor: AppColors.panel2,
                  color: AppColors.dawn,
                ),
              ),
              const SizedBox(height: 12),
              _kv(l.lastReview, agoDays(l, m.lastReviewed.toLocal(), now)),
              _kv(l.nextReview, nextReviewLabel(l, m, now)),
              _kv(l.reviewsCount, '${m.reviews}'),
              if (m.repetitions case final n?) _kv(l.memorizedRepetitions, l.timesCount(n)),
            ] else
              Text(l.notMemorized, style: AppText.muted(13)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/page/$page');
              },
              child: Text(l.openPage),
            ),
            if (m != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.record_voice_over_rounded, size: 18),
                label: Text(l.recitePage),
                onPressed: () {
                  Navigator.pop(context);
                  context.push('/recite/$page');
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(k, style: AppText.muted(13))),
          Text(v, style: AppText.body(13, w: FontWeight.w500)),
        ]),
      );
}

/// Records a whole juz the user already knows.
Future<void> showRecordJuzSheet(BuildContext context, int juz) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (sheetContext) => Consumer(builder: (context, ref, _) {
      final l = AppLocalizations.of(context);
      Future<void> record(PriorStrength s) async {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(sheetContext);
        await ref.read(memorizationActionsProvider).recordKnown(Mushaf.pagesOf(juz), s);
        messenger.showSnackBar(SnackBar(content: Text(l.recordedJuz(juz))));
      }

      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.recordJuzTitle(juz), style: AppText.display(19)),
              const SizedBox(height: 6),
              Text(l.recordJuzBody, style: AppText.muted(13)),
              const SizedBox(height: 14),
              FilledButton(onPressed: () => record(PriorStrength.strong), child: Text(l.strengthStrong)),
              const SizedBox(height: 8),
              FilledButton.tonal(onPressed: () => record(PriorStrength.medium), child: Text(l.strengthMedium)),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: () => record(PriorStrength.weak), child: Text(l.strengthWeak)),
            ],
          ),
        ),
      );
    }),
  );
}
