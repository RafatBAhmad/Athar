import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/memorization/mushaf.dart';
import '../../domain/memorization/page_memory.dart';
import 'strength_colors.dart';

/// The whole mushaf at a glance: one row per juz, one cell per page,
/// right to left. Painted in one pass for 604 cells.
class MushafMap extends StatelessWidget {
  const MushafMap({
    super.key,
    required this.memory,
    required this.now,
    required this.onPage,
    required this.onJuz,
    this.selected,
    this.nextNew,
  });

  final Map<int, PageMemory> memory;
  final DateTime now;
  final ValueChanged<int> onPage;
  final ValueChanged<int> onJuz;
  final int? selected;
  final int? nextNew;

  static const _labelWidth = 22.0;
  static const _gap = 2.0;
  static final _maxCols = [for (var j = 1; j <= 30; j++) Mushaf.pagesOf(j).length].reduce(math.max);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final cell = (c.maxWidth - _labelWidth - 6 - _gap * (_maxCols - 1)) / _maxCols;
      final height = 30 * (cell + _gap);
      final layout = _Layout(c.maxWidth, cell);
      return GestureDetector(
        onTapUp: (d) {
          final hit = layout.hit(d.localPosition);
          if (hit == null) return;
          hit.$2 ? onJuz(hit.$1) : onPage(hit.$1);
        },
        child: Semantics(
          label: 'خريطة المصحف',
          child: CustomPaint(
            size: Size(c.maxWidth, height),
            painter: _MapPainter(layout, memory, now, selected, nextNew),
          ),
        ),
      );
    });
  }
}

class _Layout {
  _Layout(this.width, this.cell);
  final double width;
  final double cell;
  double get step => cell + MushafMap._gap;

  /// Cell rect for column [col] (0 = first page of the juz) in [row].
  Rect rect(int row, int col) {
    final right = width - MushafMap._labelWidth - 6 - col * step;
    return Rect.fromLTWH(right - cell, row * step, cell, cell);
  }

  /// (page, false) for a page cell, (juz, true) for a juz label.
  (int, bool)? hit(Offset p) {
    final row = (p.dy / step).floor();
    if (row < 0 || row >= 30) return null;
    if (p.dx >= width - MushafMap._labelWidth - 6) return (row + 1, true);
    final col = ((width - MushafMap._labelWidth - 6 - p.dx) / step).floor();
    final pages = Mushaf.pagesOf(row + 1);
    if (col < 0 || col >= pages.length) return null;
    return (pages[col], false);
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.layout, this.memory, this.now, this.selected, this.nextNew);
  final _Layout layout;
  final Map<int, PageMemory> memory;
  final DateTime now;
  final int? selected;
  final int? nextNew;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(layout.cell * 0.22);
    final glow = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final fill = Paint();
    final labelStyle = AppText.muted(math.min(10, layout.cell * 0.9));
    for (var row = 0; row < 30; row++) {
      final tp = TextPainter(
        text: TextSpan(text: '${row + 1}', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width - MushafMap._labelWidth / 2 - tp.width / 2,
          row * layout.step + (layout.cell - tp.height) / 2));
      final pages = Mushaf.pagesOf(row + 1);
      for (var col = 0; col < pages.length; col++) {
        final page = pages[col];
        final r = layout.rect(row, col);
        final rr = RRect.fromRectAndRadius(r, radius);
        final m = memory[page];
        if (m != null) {
          final recall = m.retrievability(now);
          final color = StrengthColors.forRecall(recall);
          if (recall > 0.95) {
            canvas.drawRRect(rr, glow..color = AppColors.glow.withValues(alpha: 0.45));
          }
          canvas.drawRRect(rr, fill..color = color);
        } else {
          canvas.drawRRect(rr, fill..color = StrengthColors.empty);
        }
        if (page == nextNew) {
          canvas.drawRRect(rr.deflate(0.5), Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = AppColors.dawn);
        }
        if (page == selected) {
          canvas.drawRRect(rr.inflate(1.5), Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = AppColors.text);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.memory != memory || old.now != now || old.selected != selected || old.nextNew != nextNew;
}
