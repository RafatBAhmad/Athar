import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/shared/local_date.dart';

const _monthNames = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

/// Colours for activity levels 0–4, from empty to first light.
List<Color> get yearLevelColors => [
      for (final t in const [0.0, 0.3, 0.55, 0.8, 1.0]) Color.lerp(AppColors.panel2, AppColors.glow, t)!,
    ];

/// A year of days as week columns, newest on the left (read right to left).
class YearMap extends StatelessWidget {
  const YearMap({super.key, required this.days});

  /// Oldest first; the first day is a Saturday.
  final List<(LocalDate, int)> days;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cols = (days.length / 7).ceil();
      const gap = 1.5;
      final cell = (c.maxWidth - gap * (cols - 1)) / cols;
      const labelH = 14.0;
      return Semantics(
        label: 'خريطة نشاط السنة',
        child: CustomPaint(
          size: Size(c.maxWidth, labelH + 7 * (cell + gap)),
          painter: _YearPainter(days, cell, gap, labelH),
        ),
      );
    });
  }
}

class _YearPainter extends CustomPainter {
  _YearPainter(this.days, this.cell, this.gap, this.labelH);
  final List<(LocalDate, int)> days;
  final double cell;
  final double gap;
  final double labelH;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final radius = Radius.circular(math.max(1, cell * 0.22));
    var lastMonth = -1;
    var lastLabelX = double.infinity;
    for (var i = 0; i < days.length; i++) {
      final (date, level) = days[i];
      final col = i ~/ 7, row = i % 7;
      final x = size.width - (col + 1) * (cell + gap) + gap;
      final y = labelH + row * (cell + gap);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, cell, cell), radius),
        paint..color = yearLevelColors[level],
      );
      if (row == 0 && date.month != lastMonth) {
        lastMonth = date.month;
        final tp = TextPainter(
          text: TextSpan(text: _monthNames[date.month - 1], style: AppText.muted(9)),
          textDirection: TextDirection.rtl,
        )..layout();
        final lx = x + cell - tp.width;
        if (lastLabelX - (lx + tp.width) > 10) {
          tp.paint(canvas, Offset(lx, 0));
          lastLabelX = lx;
        }
      }
    }
  }

  @override
  bool shouldRepaint(_YearPainter old) => old.days != days || old.cell != cell;
}
