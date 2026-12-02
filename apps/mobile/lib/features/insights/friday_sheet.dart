import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'insights_state.dart';

/// The weekly self-review: what was kept, what slipped, and an intention.
Future<void> showFridaySheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _FridaySheet(),
    );

class _FridaySheet extends ConsumerStatefulWidget {
  const _FridaySheet();

  @override
  ConsumerState<_FridaySheet> createState() => _FridaySheetState();
}

class _FridaySheetState extends ConsumerState<_FridaySheet> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final w = ref.watch(weekReviewProvider);
    final awrad = ref.watch(awradProvider).value ?? const [];
    if (w == null) return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    final missedTitle = awrad.where((a) => a.id == w.mostMissedWirdId).map((a) => a.title).firstOrNull;
    final presets = [l.intention1, l.intention2, l.intention3, l.intention4];

    Widget row(String k, String v, {Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text(k, style: AppText.muted(13))),
            Text(v, style: AppText.body(13.5, w: FontWeight.w500, color: color ?? AppColors.text)),
          ]),
        );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.fridaySubtitle, style: AppText.muted(12)),
            Text(l.fridayTitle, style: AppText.display(20)),
            const SizedBox(height: 12),
            row(l.fridayAwrad, l.ofCount(w.awradDone, w.awradPlanned)),
            row(l.fridayMemorized, '${w.pagesMemorized}'),
            row(l.fridayReviewed, '${w.pagesReviewed}'),
            if (w.tasbih > 0) row(l.tasbih, '${w.tasbih}'),
            if (missedTitle != null && w.mostMissedCount > 0)
              row(l.fridayMissed, '$missedTitle · ${l.timesCount(w.mostMissedCount)}', color: AppColors.rose),
            if (w.lastIntention != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.panel2, borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.fridayLastIntention, style: AppText.muted(12)),
                  Text(w.lastIntention!, style: AppText.body(14, w: FontWeight.w500)),
                ]),
              ),
            ],
            const SizedBox(height: 14),
            Text(l.fridayIntention, style: AppText.muted(13)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final p in presets)
                ChoiceChip(
                  label: Text(p),
                  selected: _controller.text == p,
                  onSelected: (_) => setState(() => _controller.text = p),
                ),
            ]),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l.fridayIntentionHint,
                filled: true,
                fillColor: AppColors.panel2,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _controller.text.trim().isEmpty
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      await ref.read(intentionActionProvider)(_controller.text.trim());
                      navigator.pop();
                      messenger.showSnackBar(SnackBar(content: Text(l.fridaySaved)));
                    },
              child: Text(l.fridaySave),
            ),
          ],
        ),
      ),
    );
  }
}
