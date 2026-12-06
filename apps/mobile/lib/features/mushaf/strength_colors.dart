import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/memorization/page_memory.dart';
import '../../l10n/gen/app_localizations.dart';

/// Memorized pages glow like lamps: gold when firm, ember as they fade.
abstract final class StrengthColors {
  static const ember = Color(0xFF4A3220);
  static const copper = Color(0xFFB97B3C);
  /// An unmemorized page: a faint cell that suits either theme.
  static Color get empty => AppColors.text.withValues(alpha: 0.06);

  /// Maps firmness (0–1, see [PageMemory.firmness]) onto ember → copper → glow.
  static Color forFirmness(double f) {
    final t = f.clamp(0.0, 1.0);
    return t < 0.5
        ? Color.lerp(ember, copper, t * 2)!
        : Color.lerp(copper, AppColors.glow, (t - 0.5) * 2)!;
  }
}

String relativeDays(AppLocalizations l, DateTime from, DateTime to) {
  final days = DateUtils.dateOnly(to).difference(DateUtils.dateOnly(from)).inDays;
  if (days > 0) return l.inDays(days);
  return days == 0 ? l.today : l.dueNow;
}

String agoDays(AppLocalizations l, DateTime then, DateTime now) =>
    l.daysAgo(DateUtils.dateOnly(now).difference(DateUtils.dateOnly(then)).inDays);

String nextReviewLabel(AppLocalizations l, PageMemory m, DateTime now) =>
    m.isDue(now) ? l.dueNow : relativeDays(l, now, m.dueAt);
