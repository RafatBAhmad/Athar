import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/awrad/wird.dart';
import '../../domain/adhkar/adhkar.dart';
import '../../l10n/gen/app_localizations.dart';
import '../account/account_providers.dart';
import '../adhkar/adhkar_reader_screen.dart';
import '../today/today_screen.dart';
import '../today/today_state.dart';

/// One wird, front and centre: where an answered alarm lands.
class WirdFocusScreen extends ConsumerWidget {
  const WirdFocusScreen({super.key, required this.wirdId});
  final String wirdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final wird = ref.watch(awradProvider).value?.where((w) => w.id == wirdId).firstOrNull;
    final plan = ref.watch(todayStateProvider).value?.plan;
    if (wird == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    // Answering an adhkar alarm opens the adhkar themselves.
    final collection = adhkarCollectionFor(wird.id);
    if (collection != null && (ref.watch(adhkarProvider).value?.itemsOf(collection).isNotEmpty ?? false)) {
      return AdhkarReaderScreen(collection: collection, wirdId: wird.id);
    }
    final reviewPage = [...?plan?.near, ...?plan?.far].firstOrNull;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Spacer(),
            Text(l.focusKicker, textAlign: TextAlign.center, style: AppText.muted(14)),
            Text(wird.title, textAlign: TextAlign.center, style: AppText.display(34)),
            Text(slotLabel(l, wird.anchor), textAlign: TextAlign.center, style: AppText.body(15, color: AppColors.dawn)),
            if (wird.detail.isNotEmpty && wird.detail != slotLabel(l, wird.anchor)) ...[
              const SizedBox(height: 6),
              Text(wird.detail, textAlign: TextAlign.center, style: AppText.muted(13)),
            ],
            const Spacer(),
            if (wird.kind == WirdKind.review && reviewPage != null) ...[
              OutlinedButton(
                onPressed: () => context.push('/page/$reviewPage'),
                child: Text(l.focusOpenReview),
              ),
              const SizedBox(height: 8),
            ],
            if (wird.kind == WirdKind.quran) ...[
              OutlinedButton(onPressed: () => context.go('/mushaf'), child: Text(l.focusOpenMushaf)),
              const SizedBox(height: 8),
            ],
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () async {
                await ref.read(todayActionsProvider).setDone(wird, true);
                if (context.mounted) context.go('/today');
              },
              child: Text(l.focusDone),
            ),
            const SizedBox(height: 8),
            TextButton(onPressed: () => context.go('/today'), child: Text(l.focusBack)),
          ]),
        ),
      ),
    );
  }
}
