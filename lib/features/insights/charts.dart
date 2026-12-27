import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../domain/month_rules.dart';
import '../../ui/palette.dart';

/// One plain bar from the left. All bars of a list share one scale.
class ShareBar extends StatelessWidget {
  const ShareBar({required this.share, this.isOutline = false, super.key});

  /// From 0 to 1.
  final double share;

  /// For spending that nobody logged.
  final bool isOutline;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, size) => Align(
          alignment: Alignment.centerLeft,
          child: Container(
            // Never so short that it seems to be missing.
            width: math.max(size.maxWidth * share.clamp(0, 1), 3),
            height: 8,
            decoration: BoxDecoration(
              color: isOutline ? null : palette.ink,
              border: isOutline ? Border.all(color: palette.ink) : null,
              borderRadius: const BorderRadius.horizontal(
                right: Radius.circular(4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Everyday spending adding up from day to day, this month over the month
/// before. The names and amounts are in the text below it.
class PaceChart extends StatelessWidget {
  const PaceChart({
    required this.now,
    required this.period,
    required this.through,
    required this.before,
    required this.beforePeriod,
    required this.beforeDays,
    super.key,
  });

  final MonthSummary now;
  final Period period;

  /// The last day to draw of this month.
  final Day through;

  /// Null when there is nothing fair to compare with.
  final MonthSummary? before;
  final Period beforePeriod;

  /// The day of the month before that is compared with.
  final int? beforeDays;

  @override
  Widget build(BuildContext context) {
    List<int> line(MonthSummary summary, Period period, int days) => [
      for (var i = 0; i < days; i++)
        summary.everydayThrough(period.start.addDays(i)),
    ];
    return ExcludeSemantics(
      child: CustomPaint(
        size: const Size(double.infinity, 140),
        painter: _PacePainter(
          now: line(now, period, through.daysSince(period.start) + 1),
          before: switch (before) {
            final summary? => line(summary, beforePeriod, beforePeriod.length),
            null => const [],
          },
          days: math.max(
            period.length,
            before == null ? 0 : beforePeriod.length,
          ),
          mark: beforeDays,
          palette: Palette.of(context),
        ),
      ),
    );
  }
}

class _PacePainter extends CustomPainter {
  const _PacePainter({
    required this.now,
    required this.before,
    required this.days,
    required this.mark,
    required this.palette,
  });

  final List<int> now;
  final List<int> before;
  final int days;
  final int? mark;
  final Palette palette;

  static const _edge = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    var low = 0;
    var high = 1;
    for (final value in [...now, ...before]) {
      low = math.min(low, value);
      high = math.max(high, value);
    }
    double x(int day) => _edge + (size.width - 2 * _edge) * day / days;
    double y(int value) =>
        size.height -
        _edge -
        (size.height - 2 * _edge) * (value - low) / (high - low);

    canvas.drawLine(
      Offset(0, y(0)),
      Offset(size.width, y(0)),
      Paint()
        ..color = palette.line
        ..strokeWidth = 1,
    );

    // Steps, because money goes on a day and not little by little.
    void draw(List<int> line, Color color, double width) {
      if (line.isEmpty) return;
      final path = Path()..moveTo(x(0), y(0));
      for (final (index, value) in line.indexed) {
        path
          ..lineTo(x(index), y(value))
          ..lineTo(x(index + 1), y(value));
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    draw(before, palette.muted, 1.5);
    draw(now, palette.ink, 2.5);
    if (mark case final day? when day <= before.length) {
      final center = Offset(x(day), y(before[day - 1]));
      canvas
        ..drawCircle(center, 5, Paint()..color = palette.background)
        ..drawCircle(
          center,
          4,
          Paint()
            ..color = palette.muted
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    }
    if (now.isNotEmpty) {
      final end = Offset(x(now.length), y(now.last));
      canvas
        ..drawCircle(end, 6, Paint()..color = palette.background)
        ..drawCircle(end, 4, Paint()..color = palette.ink);
    }
  }

  @override
  bool shouldRepaint(_PacePainter old) => true;
}

/// A short piece of a line, to name it.
class LineSample extends StatelessWidget {
  const LineSample({required this.isNow, super.key});

  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    return Container(
      width: 20,
      height: isNow ? 3 : 1.5,
      color: isNow ? palette.ink : palette.muted,
    );
  }
}

/// One amount for each month. Null leaves a gap, because nothing saved is not
/// the same as nothing spent.
class MonthColumns extends StatelessWidget {
  const MonthColumns({
    required this.amounts,
    required this.areFull,
    required this.color,
    required this.low,
    required this.high,
    super.key,
  });

  final List<int?> amounts;

  /// Months that are not the whole story are only outlined.
  final List<bool> areFull;
  final Color color;

  /// The same for all groups, so that they can be compared.
  final int low;
  final int high;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(double.infinity, 64),
      painter: _ColumnsPainter(
        amounts: amounts,
        areFull: areFull,
        color: color,
        low: low,
        high: high,
        palette: Palette.of(context),
      ),
    ),
  );
}

class _ColumnsPainter extends CustomPainter {
  const _ColumnsPainter({
    required this.amounts,
    required this.areFull,
    required this.color,
    required this.low,
    required this.high,
    required this.palette,
  });

  final List<int?> amounts;
  final List<bool> areFull;
  final Color color;
  final int low;
  final int high;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final range = math.max(high - low, 1);
    double y(int value) =>
        size.height - 1 - (size.height - 2) * (value - low) / range;
    final slot = size.width / amounts.length;
    final width = math.min(slot - 12, 24.0);
    final zero = y(0);
    canvas.drawLine(
      Offset(0, zero),
      Offset(size.width, zero),
      Paint()
        ..color = palette.line
        ..strokeWidth = 1,
    );
    for (final (index, amount) in amounts.indexed) {
      final middle = slot * (index + 0.5);
      if (amount == null) {
        canvas.drawLine(
          Offset(middle - 4, zero),
          Offset(middle + 4, zero),
          Paint()
            ..color = palette.muted
            ..strokeWidth = 2,
        );
        continue;
      }
      if (amount == 0) continue;
      final end = y(amount);
      // Never so short that it seems to be missing.
      final height = math.max((end - zero).abs(), 3.0);
      const round = Radius.circular(4);
      final top = amount > 0 ? zero - height : zero;
      final shape = RRect.fromRectAndCorners(
        Rect.fromLTWH(middle - width / 2, top, width, height),
        topLeft: amount > 0 ? round : Radius.zero,
        topRight: amount > 0 ? round : Radius.zero,
        bottomLeft: amount < 0 ? round : Radius.zero,
        bottomRight: amount < 0 ? round : Radius.zero,
      );
      canvas.drawRRect(
        areFull[index] ? shape : shape.deflate(0.75),
        Paint()
          ..color = color
          ..style = areFull[index] ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(_ColumnsPainter old) => true;
}
