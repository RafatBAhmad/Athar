import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/repositories/settings_repository.dart';
import '../../domain/adhkar/adhkar.dart';
import '../../domain/events/act_event.dart';
import '../../domain/shared/arabic.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/account_providers.dart';

/// Reads a collection with a counter. Finishing it records the session and
/// completes [wirdId], if given.
class AdhkarReaderScreen extends ConsumerStatefulWidget {
  const AdhkarReaderScreen({super.key, required this.collection, this.wirdId});
  final String collection;
  final String? wirdId;

  @override
  ConsumerState<AdhkarReaderScreen> createState() => _AdhkarReaderScreenState();
}

class _AdhkarReaderScreenState extends ConsumerState<AdhkarReaderScreen> {
  AdhkarSession? _session;
  bool _recorded = false;

  Future<void> _finish(AdhkarSession s) async {
    if (_recorded) return;
    _recorded = true;
    HapticFeedback.mediumImpact();
    final store = ref.read(eventStoreProvider);
    final day = ref.read(worshipDayProvider).date;
    await store.append(DhikrSessionCompleted(setId: widget.collection, count: s.said), day: day);
    if (widget.wirdId case final id?) await store.append(WirdCompleted(wirdId: id), day: day);
  }

  void _tap() {
    final s = _session!;
    HapticFeedback.selectionClick();
    final finished = s.tap();
    setState(() {});
    if (finished) _finish(s);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final content = ref.watch(adhkarProvider).value ?? AdhkarContent.empty;
    final favorites = ref.watch(favoriteAdhkarProvider);
    final isFavorites = widget.collection == favoritesCollection;
    final items = isFavorites ? content.byIds(favorites) : content.itemsOf(widget.collection);
    final title = isFavorites ? l.favorites : content.collection(widget.collection)?.title ?? '';
    if (_session == null && items.isNotEmpty) _session = AdhkarSession(items);
    final s = _session;
    final current = s == null || s.done ? null : s.items[s.index];
    final starred = current != null && favorites.contains(current.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          if (current != null)
            IconButton(
              tooltip: starred ? l.removeFavorite : l.addFavorite,
              onPressed: () => ref.read(favoriteAdhkarProvider.notifier).toggle(current.id),
              icon: Icon(starred ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: starred ? AppColors.dawn : null),
            ),
          if (s != null && !s.done)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Center(child: Text('${s.index + 1}/${s.items.length}', style: AppText.muted(13))),
            ),
        ],
      ),
      body: s == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l.adhkarEmpty, textAlign: TextAlign.center, style: AppText.muted(14)),
              ),
            )
          : s.done
              ? _Done(said: s.said)
              : _Card(
                  session: s,
                  reading: ref.watch(readingSettingsProvider),
                  onTap: _tap,
                  onJump: (i) => setState(() => s.jumpTo(i)),
                ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.session, required this.reading, required this.onTap, required this.onJump});
  final AdhkarSession session;
  final ReadingSettings reading;
  final VoidCallback onTap;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = session;
    final d = s.items[s.index];
    final left = s.leftOf(s.index);
    return Column(children: [
      LinearProgressIndicator(
        value: s.index / s.items.length,
        minHeight: 3,
        backgroundColor: AppColors.panel2,
        color: AppColors.dawn,
      ),
      Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // The Quran font: adhkar are fully vowelled, and some are ayat in Uthmani script.
              Text(
                reading.showTashkeel ? d.text : withoutTashkeel(d.text),
                textAlign: TextAlign.center,
                style: AppText.quran(reading.fontSize, height: reading.spacing.height),
              ),
              const SizedBox(height: 18),
              if (d.note.isNotEmpty) ...[
                Text(d.note, textAlign: TextAlign.center, style: AppText.muted(13.5)),
                const SizedBox(height: 10),
              ],
              Text(d.source, textAlign: TextAlign.center, style: AppText.body(12, color: AppColors.dawn)),
            ]),
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + MediaQuery.paddingOf(context).bottom),
        child: Row(children: [
          IconButton(
            tooltip: l.previous,
            onPressed: s.index > 0 ? () => onJump(s.index - 1) : null,
            icon: const Icon(Icons.chevron_right_rounded, size: 32),
          ),
          Expanded(
            child: Center(
              child: Semantics(
                button: true,
                label: l.dhikrLeft(left),
                child: GestureDetector(
                  onTap: onTap,
                  child: Container(
                    width: 108,
                    height: 108,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.dawn.withValues(alpha: 0.14),
                      border: Border.all(color: AppColors.dawn, width: 2),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('$left', style: AppText.display(36, w: FontWeight.w700, color: AppColors.dawn)),
                      if (d.repeat > 1) Text(l.ofTimes(d.repeat), style: AppText.muted(11)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l.next,
            onPressed: s.index < s.items.length - 1 ? () => onJump(s.index + 1) : null,
            icon: const Icon(Icons.chevron_left_rounded, size: 32),
          ),
        ]),
      ),
    ]);
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.said});
  final int said;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.check_circle_rounded, size: 64, color: AppColors.sage),
          const SizedBox(height: 14),
          Text(l.adhkarDone, style: AppText.display(24)),
          const SizedBox(height: 6),
          Text(l.adhkarSaid(said), style: AppText.muted(14)),
          const SizedBox(height: 24),
          FilledButton(onPressed: () => context.go('/today'), child: Text(l.backToToday)),
        ]),
      ),
    );
  }
}
