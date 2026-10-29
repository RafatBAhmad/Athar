import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/memorization/page_memory.dart';
import '../../l10n/gen/app_localizations.dart';

/// Direction and pace of new memorization.
Future<void> showPlanSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.panel,
    showDragHandle: true,
    builder: (_) => Consumer(builder: (context, ref, _) {
      final l = AppLocalizations.of(context);
      final plan = ref.watch(memorizationSettingsProvider);
      final memory = ref.watch(pageMemoryProvider).value ?? const {};
      final next = nextNewPage(memory, plan.direction);
      final notifier = ref.read(memorizationSettingsProvider.notifier);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.planSettings, style: AppText.display(19)),
              const SizedBox(height: 14),
              Text(l.planDirection, style: AppText.muted(13)),
              const SizedBox(height: 6),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: -1, label: Text(l.dirBackward)),
                  ButtonSegment(value: 1, label: Text(l.dirForward)),
                ],
                selected: {plan.direction},
                showSelectedIcon: false,
                onSelectionChanged: (s) => notifier.update(plan.copyWith(direction: s.first)),
              ),
              const SizedBox(height: 6),
              Text(l.planDirectionHint, style: AppText.muted(12)),
              const SizedBox(height: 14),
              Text(l.planPerDay, style: AppText.muted(13)),
              const SizedBox(height: 6),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 1, label: Text('1')),
                  ButtonSegment(value: 2, label: Text('2')),
                  ButtonSegment(value: 3, label: Text('3')),
                ],
                selected: {plan.pagesPerDay},
                showSelectedIcon: false,
                onSelectionChanged: (s) => notifier.update(plan.copyWith(pagesPerDay: s.first)),
              ),
              if (next != null) ...[
                const SizedBox(height: 14),
                Text(l.planNextPage(next), style: AppText.body(14, w: FontWeight.w500)),
              ],
            ],
          ),
        ),
      );
    }),
  );
}
