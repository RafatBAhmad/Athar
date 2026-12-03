import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/event_store.dart';
import '../../domain/adhkar/tasbih.dart';
import '../../domain/events/act_event.dart';
import '../../domain/shared/local_date.dart';
import '../../l10n/gen/app_localizations.dart';

String tasbihPhraseLabel(AppLocalizations l, TasbihPhrase p) => switch (p) {
      TasbihPhrase.subhanallah => l.tasbihSubhanallah,
      TasbihPhrase.alhamdulillah => l.tasbihAlhamdulillah,
      TasbihPhrase.allahuakbar => l.tasbihAllahuakbar,
      TasbihPhrase.tahlil => l.tasbihTahlil,
      TasbihPhrase.istighfar => l.tasbihIstighfar,
      TasbihPhrase.salawat => l.tasbihSalawat,
      TasbihPhrase.hawqala => l.tasbihHawqala,
      TasbihPhrase.free => l.tasbihFree,
    };

/// A counter for dhikr. Every completed round, and whatever is left when
/// the user switches phrase, resets or leaves, goes into the event log, so
/// tasbih keeps the day and shows in the weekly review.
class TasbihScreen extends ConsumerStatefulWidget {
  const TasbihScreen({super.key});

  @override
  ConsumerState<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends ConsumerState<TasbihScreen> {
  final _counter = TasbihCounter();
  var _phrase = TasbihPhrase.subhanallah;
  // Read now: leaving the screen records the unfinished count, and providers
  // cannot be read while it closes.
  late final EventStore _store;
  late LocalDate _day;

  @override
  void initState() {
    super.initState();
    _store = ref.read(eventStoreProvider);
    _day = ref.read(worshipDayProvider).date;
  }

  void _record(int count) {
    if (count <= 0) return;
    _store.append(DhikrSessionCompleted(setId: tasbihSetId(_phrase), count: count), day: _day);
  }

  void _tap() {
    _day = ref.read(worshipDayProvider).date;
    final target = _counter.target;
    if (_counter.tap()) {
      HapticFeedback.heavyImpact();
      _record(target!);
    } else {
      HapticFeedback.selectionClick();
    }
    setState(() {});
  }

  void _choosePhrase(TasbihPhrase p) {
    if (p == _phrase) return;
    _record(_counter.take());
    setState(() {
      _phrase = p;
      _counter.rounds = 0;
    });
  }

  void _reset() {
    _record(_counter.take());
    setState(() => _counter.rounds = 0);
  }

  @override
  void dispose() {
    _record(_counter.take());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final events = ref.watch(recentEventsProvider).value ?? const [];
    final today = tasbihOn(events, ref.watch(worshipDayProvider).date) + _counter.count;
    final target = _counter.target;
    return Scaffold(
      appBar: AppBar(title: Text(l.tasbih)),
      body: Column(children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: [
              for (final p in TasbihPhrase.values)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(tasbihPhraseLabel(l, p)),
                    selected: p == _phrase,
                    onSelected: (_) => _choosePhrase(p),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.panel,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.dawn.withValues(alpha: 0.5)),
            ),
            child: Text(tasbihPhraseLabel(l, _phrase), textAlign: TextAlign.center, style: AppText.quran(28, height: 1.6)),
          ),
        ),
        Expanded(
          child: Center(
            child: Semantics(
              button: true,
              label: l.tasbihCount,
              value: '${_counter.count}',
              child: GestureDetector(
                onTap: _tap,
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    margin: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.dawn.withValues(alpha: 0.12),
                      border: Border.all(color: AppColors.dawn, width: 3),
                    ),
                    child: Stack(alignment: Alignment.center, children: [
                      if (target != null)
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: CircularProgressIndicator(
                              value: _counter.count / target,
                              strokeWidth: 4,
                              color: AppColors.dawn,
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                        ),
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        Text('${_counter.count}',
                            style: AppText.display(64, w: FontWeight.w700, color: AppColors.dawn)),
                        if (target != null) Text(l.tasbihOf(target), style: AppText.muted(14)),
                      ]),
                    ]),
                  ),
                ),
              ),
            ),
          ),
        ),
        Text('${l.tasbihRounds(_counter.rounds)} · ${l.tasbihToday(today)}', style: AppText.muted(13)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final t in tasbihTargets)
              ChoiceChip(
                label: Text(t == null ? l.tasbihOpen : '$t'),
                selected: t == target,
                onSelected: (_) {
                  _record(t == null || _counter.count < t ? 0 : _counter.take());
                  setState(() => _counter.setTarget(t));
                },
              ),
          ],
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.paddingOf(context).bottom),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton.filledTonal(
              tooltip: l.tasbihUndo,
              onPressed: _counter.count > 0 ? () => setState(_counter.undo) : null,
              icon: const Icon(Icons.undo_rounded),
            ),
            const SizedBox(width: 16),
            IconButton.filledTonal(
              tooltip: l.tasbihReset,
              onPressed: _counter.count > 0 || _counter.rounds > 0 ? _reset : null,
              icon: const Icon(Icons.restart_alt_rounded),
            ),
          ]),
        ),
      ]),
    );
  }
}
