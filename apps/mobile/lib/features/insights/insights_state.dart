import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/insights/insights.dart';

final insightsProvider = Provider<AsyncValue<InsightsReport>>((ref) {
  final events = ref.watch(yearEventsProvider);
  final awrad = ref.watch(awradProvider);
  if (!events.hasValue || !awrad.hasValue) {
    return events.hasError
        ? AsyncError(events.error!, events.stackTrace!)
        : const AsyncLoading();
  }
  return AsyncData(const InsightsModel().build(
    events: events.requireValue,
    awrad: awrad.requireValue,
    today: ref.watch(worshipDayProvider).date,
  ));
});

final weekReviewProvider = Provider<WeekReview?>((ref) {
  final events = ref.watch(yearEventsProvider).value;
  final awrad = ref.watch(awradProvider).value;
  if (events == null || awrad == null) return null;
  return WeekReview.build(events: events, awrad: awrad, today: ref.watch(worshipDayProvider).date);
});
