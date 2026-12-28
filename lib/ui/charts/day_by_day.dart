import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../domain/insight_rules.dart';
import '../../l10n/app_localizations.dart';
import '../dates.dart';
import '../drawing.dart';
import '../large_text.dart';
import '../money_format.dart';
import '../money_text.dart';
import '../palette.dart';
import '../text_styles.dart';
import 'chart_parts.dart';
import '../balanced_text.dart';

/// Everyday spending adding up from day to day, this month over the month
/// before, with the exact amounts in a sentence below.
///
/// Only finished days are compared, and nothing is when that would not be fair.
/// With large text it is a table.
class DayByDay extends StatelessWidget {
  const DayByDay({
    required this.month,
    required this.before,
    required this.today,
    required this.firstLogged,
    required this.format,
    this.asTable = false,
    super.key,
  });

  final InsightMonth month;
  final InsightMonth before;
  final Day today;

  /// The very first day with any spending.
  final Day? firstLogged;
  final MoneyFormat format;
  final bool asTable;

  @override
  Widget build(BuildContext context) {
    if (format.isHidden) return const HiddenChart();
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final pace = Pace.of(
      month,
      before: before,
      today: today,
      firstLogged: firstLogged,
    );
    final isComparing = pace.reason == null;
    final isFinished = month.period.end <= today;
    final name = shortMonthName(context, month.period);
    final beforeName = shortMonthName(context, before.period);
    final amount = format(pace.amount);
    final amountBefore = pace.beforeAmount == null
        ? null
        : format(pace.beforeAmount!);

    final sentence = !isComparing
        ? (isFinished ? texts.paceLine(name, amount) : texts.paceSoFar(amount))
        : [
            pace.days == month.period.length
                ? texts.chartAllDays(pace.days, amount)
                : texts.chartFirstDays(pace.days, amount),
            // Only the days that were really compared are named.
            pace.beforeDays == pace.days
                ? texts.chartMonthHad(beforeName, amountBefore!)
                : texts.chartMonthHadIn(
                    beforeName,
                    amountBefore!,
                    pace.beforeDays!,
                  ),
          ].join(' ');

    // Without a comparison, what was spent today counts as well.
    final days = isComparing || isFinished
        ? pace.days
        : today.daysSince(month.period.start) + 1;

    Widget note(String text) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Balanced(child: Text(text, style: styles.rowDetail)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ChartTitle(
          texts.chartEveryday,
          beside: Text(texts.chartNoBills, style: styles.rowDetail),
        ),
        const SizedBox(height: 6),
        if (asTable || hasLargeText(context))
          for (final day in {
            for (final day in const [7, 14, 21, 28])
              if (day < pace.days) day,
          })
            ChartRow(
              texts.paceFirst(day, name),
              format(_through(month, day)),
              note: isComparing && day <= before.period.length
                  ? texts.paceLine(beforeName, format(_through(before, day)))
                  : null,
            )
        else
          ExcludeSemantics(
            child: CustomPaint(
              size: Size(
                double.infinity,
                _plot + Lettering.of(context).lineOf(styles.chart),
              ),
              painter: _DayPainter(
                now: _line(month, days),
                before: isComparing
                    ? _line(before, before.period.length)
                    : const [],
                days: math.max(
                  month.period.length,
                  isComparing ? before.period.length : 0,
                ),
                isGoingOn: !isFinished,
                name: name,
                beforeName: beforeName,
                numbers: NumberFormat.decimalPattern(
                  Localizations.localeOf(context).toString(),
                ),
                letters: Lettering.of(context),
                palette: palette,
                styles: styles,
              ),
            ),
          ),
        const SizedBox(height: 5),
        Balanced(
          child: MoneyText(
            sentence,
            strong: [amount, ?amountBefore],
            style: styles.bodySoft,
          ),
        ),
        if (pace.reason == NoPace.startedPartway)
          note(texts.pacePartway(beforeName)),
        if (month.summary.untracked > 0 ||
            (isComparing && before.summary.untracked > 0))
          note(texts.paceNoUntracked),
        if (month.hasGoalPurchases || (isComparing && before.hasGoalPurchases))
          note(texts.paceNoGoals),
      ],
    );
  }

  static int _through(InsightMonth month, int day) =>
      month.summary.everydayThrough(month.period.start.addDays(day - 1));

  static List<int> _line(InsightMonth month, int days) => [
    for (var day = 1; day <= days; day++) _through(month, day),
  ];
}

/// The height of the chart without the days below it.
const _plot = 80.0;

class _DayPainter extends CustomPainter {
  const _DayPainter({
    required this.now,
    required this.before,
    required this.days,
    required this.isGoingOn,
    required this.name,
    required this.beforeName,
    required this.numbers,
    required this.letters,
    required this.palette,
    required this.styles,
  });

  /// What was spent up to and including each day.
  final List<int> now;
  final List<int> before;

  /// How many days there is room for.
  final int days;

  /// More days are to come after the last one of [now].
  final bool isGoingOn;
  final String name;
  final String beforeName;
  final NumberFormat numbers;
  final Lettering letters;
  final Palette palette;
  final TextStyles styles;

  static const _side = 4.0;
  static const _top = 8.0;
  static const _bottom = 76.0;

  /// Everything is worked out from left to right. Where people read the other
  /// way, the whole picture is turned, but not its words.
  @override
  void paint(Canvas canvas, Size size) {
    var low = 0;
    var high = 1;
    for (final value in [...now, ...before]) {
      low = math.min(low, value);
      high = math.max(high, value);
    }
    final step = (size.width - 2 * _side) / math.max(days - 1, 1);
    double x(num day) => _side + (day - 1) * step;
    double y(int value) =>
        _bottom - (_bottom - _top) * (value - low) / (high - low);

    // Steps, because money goes on a day and not little by little.
    List<Offset> corners(List<int> line, double end) => [
      for (final (i, value) in line.indexed) ...[
        if (i > 0) Offset(x(i + 1), y(line[i - 1])),
        Offset(x(i + 1), y(value)),
      ],
      if (line.isNotEmpty) Offset(end, y(line.last)),
    ];
    final nowEnd = now.isEmpty
        ? 0.0
        : math.min(x(now.length + (isGoingOn ? 0.5 : 0)), size.width - _side);
    final nowCorners = corners(now, nowEnd);
    final beforeCorners = corners(
      before,
      before.isEmpty ? 0 : x(before.length),
    );
    final end = nowCorners.isEmpty ? null : nowCorners.last;

    canvas.save();
    if (letters.isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final ground = y(0) + 1.5;
    canvas.drawLine(
      Offset(0, ground),
      Offset(size.width, ground),
      Paint()..color = palette.line,
    );
    if (end != null) {
      canvas.drawPath(
        Path()..addPolygon([
          Offset(nowCorners.first.dx, ground - 0.5),
          ...nowCorners,
          Offset(end.dx, ground - 0.5),
        ], true),
        Paint()..color = palette.need.withValues(alpha: 0.18),
      );
    }
    if (beforeCorners.isNotEmpty) {
      drawDashes(
        canvas,
        Path()..addPolygon(beforeCorners, false),
        palette.quiet,
        on: 5,
        off: 4,
      );
    }
    if (end != null) {
      canvas
        ..drawPath(
          Path()..addPolygon(nowCorners, false),
          Paint()
            ..color = palette.need
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeJoin = StrokeJoin.round,
        )
        ..drawCircle(end, 6.5, Paint()..color = palette.cardEnd)
        ..drawCircle(end, 4.5, Paint()..color = palette.need);
    }
    canvas.restore();

    void write(String text, TextStyle style, Rect at) => letters.paint(
      canvas,
      text,
      style,
      Offset(letters.isRightToLeft ? size.width - at.right : at.left, at.top),
    );

    final line = letters.lineOf(styles.chart);
    final nowWidth = letters.widthOf(name, styles.chartNow);
    final beforeWidth = letters.widthOf(beforeName, styles.chart);
    final taken = [
      ..._sides(nowCorners),
      ..._sides(beforeCorners),
      if (end != null) Rect.fromCircle(center: end, radius: 7),
      if (low < 0) Rect.fromLTWH(0, ground - 1, size.width, 2),
    ];
    Rect? nameAt;
    if (end != null && before.isNotEmpty) {
      nameAt = _clearest(
        [
          for (final (dx, dy) in [
            (-12 - nowWidth, 0.0),
            (12.0, 0.0),
            (-12 - nowWidth, -8.0),
            (-12 - nowWidth, line + 14),
            // Right below the last day, where steep steps leave no other room.
            (-nowWidth, line + 10),
            (12.0, line + 4),
            (-12 - nowWidth, line + 4),
            (-nowWidth / 2, -8.0),
          ])
            Rect.fromLTWH(end.dx + dx, end.dy + dy - line, nowWidth, line),
        ],
        taken,
        size.width,
      );
      write(name, styles.chartNow, nameAt);
    }
    if (beforeCorners.isNotEmpty) {
      final at = _clearest(
        [
          for (final part in const [1.0, 0.85, 0.7, 0.55, 0.4]) ...[
            for (final isBelow in const [true, false])
              () {
                final day = (before.length * part).round();
                final right = part == 1 ? size.width : x(day);
                final height = y(before[math.max(day, 1) - 1]);
                return Rect.fromLTWH(
                  right - beforeWidth,
                  isBelow ? height + 6 : height - line - 2,
                  beforeWidth,
                  line,
                );
              }(),
          ],
        ],
        [...taken, ?nameAt],
        size.width,
      );
      write(beforeName, styles.chart, at);
    }

    // The days: first, last, and the one that this month has come to. That one
    // matters most, so the others make room for it.
    Rect dayAt(String text, TextStyle style, double centre) {
      final width = letters.widthOf(text, style);
      return Rect.fromLTWH(
        (centre - width / 2)
            .clamp(0, math.max<double>(size.width - width, 0))
            .toDouble(),
        _plot,
        width,
        line,
      );
    }

    final current = numbers.format(now.length);
    final currentAt = end == null
        ? Rect.zero
        : dayAt(current, styles.chartNow, end.dx);
    if (end != null) write(current, styles.chartNow, currentAt);
    for (final (day, centre) in [(1, 0.0), (days, size.width)]) {
      final text = numbers.format(day);
      final at = dayAt(text, styles.chart, centre);
      if (!at.overlaps(currentAt.inflate(8))) write(text, styles.chart, at);
    }
  }

  /// The sides of a line of steps, as thin boxes that words should not touch.
  static List<Rect> _sides(List<Offset> corners) => [
    for (var i = 1; i < corners.length; i++)
      Rect.fromPoints(corners[i - 1], corners[i]).inflate(1),
  ];

  /// The first place that touches nothing, or else the one that touches least.
  static Rect _clearest(List<Rect> places, List<Rect> taken, double width) {
    var best = places.first;
    var least = double.infinity;
    for (final place in places) {
      if (place.left < 0 ||
          place.right > width + 0.5 ||
          place.top < -4 ||
          place.bottom > _bottom + 2) {
        continue;
      }
      // Letters do not fill their line up to its top and bottom.
      final words = Rect.fromLTRB(
        place.left,
        place.top + 3.5,
        place.right,
        place.bottom - 3.5,
      );
      var touched = 0.0;
      for (final box in taken) {
        if (!box.overlaps(words)) continue;
        final common = box.intersect(words);
        touched += common.width * common.height;
      }
      if (touched < least) {
        best = place;
        least = touched;
      }
      if (touched == 0) break;
    }
    final left = best.left
        .clamp(0, math.max<double>(width - best.width, 0))
        .toDouble();
    return Rect.fromLTWH(left, best.top, best.width, best.height);
  }

  @override
  bool shouldRepaint(_DayPainter old) =>
      !listEquals(old.now, now) ||
      !listEquals(old.before, before) ||
      old.days != days ||
      old.isGoingOn != isGoingOn ||
      old.name != name ||
      old.beforeName != beforeName ||
      old.letters != letters ||
      old.palette != palette;
}
