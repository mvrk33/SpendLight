import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../domain/insight_rules.dart';
import '../../domain/year_review.dart';
import '../../l10n/app_localizations.dart';
import '../dates.dart';
import '../drawing.dart';
import '../lamp_colours.dart';
import '../large_text.dart';
import '../money_format.dart';
import '../palette.dart';
import '../text_styles.dart';
import 'chart_parts.dart';

/// The amounts of a month in the order they are always told in.
List<(String, int)> yearMonthAmounts(Texts texts, YearMonth month) => [
  (texts.yearMoneyIn, month.moneyIn),
  (texts.tabBills, month.bills),
  (texts.spending, month.spending),
  (texts.yearSetAside, month.setAside),
  // Most people never have any.
  if (month.lent != 0) (texts.lineLent, month.lent),
  (texts.yearLeft, month.left),
];

/// The name of a month with what has to be known about it, if anything.
String yearMonthName(BuildContext context, YearMonth month, Day? firstLogged) {
  final texts = Texts.of(context);
  return [
    monthName(context, month.period),
    ?switch (month.state) {
      MonthState.soFar => texts.stateSoFar,
      MonthState.startedPartway => texts.statePartway(
        shortDate(context, firstLogged!),
      ),
      MonthState.nothingLogged => texts.stateNothingLogged,
      _ => null,
    },
  ].join(', ');
}

/// Bills, spending, what was set aside and what was lent in each month of a year,
/// on top of each other. The line across a month is the money that came in, so what is
/// free below it was left over.
///
/// With large text it is a list. The columns are too narrow to be pressed.
class YearMonths extends StatelessWidget {
  const YearMonths({
    required this.months,
    required this.firstLogged,
    required this.format,
    this.asTable = false,
    this.height = 130,
    super.key,
  });

  /// Oldest first. Months that do not count are not here.
  final List<YearMonth> months;
  final Day? firstLogged;
  final MoneyFormat format;
  final bool asTable;

  /// Of the columns.
  final double height;

  @override
  Widget build(BuildContext context) {
    if (format.isHidden) return const HiddenChart();
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    String amounts(YearMonth month, String between) => [
      for (final (name, amount) in yearMonthAmounts(texts, month))
        '$name ${format(amount)}',
    ].join(between);

    if (asTable || hasLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ChartTitle(texts.yearMonths),
          for (final month in months)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      yearMonthName(context, month, firstLogged),
                      style: styles.rowTitle,
                    ),
                    for (final (name, amount) in yearMonthAmounts(texts, month))
                      if (amount != 0) ChartRow(name, format(amount)),
                  ],
                ),
              ),
            ),
        ],
      );
    }

    // A longer month after a new start day stands under its first name.
    final byNumber = {
      for (final month in months) month.period.label.month: month,
    };
    Widget key(Widget sign, String name) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        sign,
        Flexible(child: Text(name, style: styles.rowDetail)),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ChartTitle(texts.yearMonths),
        const SizedBox(height: 3),
        ExcludeSemantics(
          child: Wrap(
            spacing: 11,
            runSpacing: 2,
            children: [
              key(_InKey(palette.ink), texts.yearMoneyIn),
              key(ChartKey(palette.fixed), texts.tabBills),
              key(const _SpentKey(), texts.spending),
              if (months.any((month) => month.setAside != 0))
                key(ChartKey(palette.saving), texts.yearSetAside),
              if (months.any((month) => month.lent != 0))
                key(const ChartKey(LampColours.lentPart), texts.lineLent),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Stack(
          children: [
            ExcludeSemantics(
              child: Column(
                children: [
                  CustomPaint(
                    size: Size(double.infinity, height),
                    painter: _YearPainter(
                      columns: [
                        for (var number = 1; number <= 12; number++)
                          _Column.of(byNumber[number]),
                      ],
                      palette: palette,
                      isRightToLeft:
                          Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      for (var number = 1; number <= 12; number++)
                        Expanded(
                          child: Text(
                            monthLetter(context, number),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            style: styles.chart,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var number = 1; number <= 12; number++)
                    Expanded(
                      child: switch (byNumber[number]) {
                        final month? => Semantics(
                          container: true,
                          label:
                              '${yearMonthName(context, month, firstLogged)}. '
                              '${amounts(month, '. ')}',
                          child: const SizedBox.expand(),
                        ),
                        null => const SizedBox.expand(),
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Paint _spent(Offset from) => Paint()
  ..shader = stripes(
    LampColours.spentStripe,
    LampColours.spentGround,
    on: 2,
    off: 2,
    from: from,
  );

/// The line for money that came in.
class _InKey extends StatelessWidget {
  const _InKey(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) =>
      SizedBox(width: 12, height: 2.5, child: ColoredBox(color: color));
}

class _SpentKey extends StatelessWidget {
  const _SpentKey();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size.square(10), painter: _SpentKeyPainter());
}

class _SpentKeyPainter extends CustomPainter {
  const _SpentKeyPainter();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(3)),
    _spent(Offset.zero),
  );

  @override
  bool shouldRepaint(_SpentKeyPainter old) => false;
}

@immutable
class _Column {
  const _Column(this.parts, this.moneyIn, {required this.isOutlined});

  factory _Column.of(YearMonth? month) => month == null
      ? const _Column([], 0, isOutlined: false)
      : _Column(
          [month.bills, month.spending, month.setAside, month.lent],
          month.moneyIn,
          isOutlined: month.isPartial,
        );

  /// From the bottom up. Empty when the month does not count.
  final List<int> parts;
  final int moneyIn;
  final bool isOutlined;

  int get top => parts.where((p) => p > 0).fold(0, (a, b) => a + b);
  int get bottom => parts.where((p) => p < 0).fold(0, (a, b) => a + b);

  @override
  bool operator ==(Object other) =>
      other is _Column &&
      listEquals(other.parts, parts) &&
      other.moneyIn == moneyIn &&
      other.isOutlined == isOutlined;

  @override
  int get hashCode => Object.hash(Object.hashAll(parts), moneyIn, isOutlined);
}

class _YearPainter extends CustomPainter {
  const _YearPainter({
    required this.columns,
    required this.palette,
    required this.isRightToLeft,
  });

  final List<_Column> columns;
  final Palette palette;
  final bool isRightToLeft;

  static const _gap = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final high = columns
        .map((c) => math.max(c.top, c.moneyIn))
        .fold(1, math.max);
    final low = columns
        .map((c) => math.min(c.bottom, c.moneyIn))
        .fold(0, math.min);
    final scale = (size.height - 4) / (high - low);
    final zero = size.height - 1 + low * scale;
    final slot = size.width / columns.length;
    final width = math.min(slot * 0.62, 30.0);

    canvas.drawLine(
      Offset(0, zero),
      Offset(size.width, zero),
      Paint()..color = palette.line,
    );
    for (final (index, column) in columns.indexed) {
      final middle = slot * (index + 0.5);
      final left = middle - width / 2;
      if (column.parts.isEmpty) {
        canvas.drawLine(
          Offset(middle - 3, zero - 0.5),
          Offset(middle + 3, zero - 0.5),
          Paint()
            ..color = palette.quiet
            ..strokeWidth = 2,
        );
        continue;
      }
      var up = zero - 0.5;
      var down = zero + 0.5;
      for (final (part, amount) in column.parts.indexed) {
        if (amount == 0) continue;
        // Never so short that a part seems to be missing.
        final full = math.max(amount.abs() * scale, 2 + _gap);
        final top = amount > 0 ? up - full + _gap : down;
        amount > 0 ? up -= full : down += full;
        final box = Rect.fromLTWH(left, top, width, full - _gap);
        final shape = RRect.fromRectAndRadius(
          box,
          Radius.circular(math.min(3, box.height / 2)),
        );
        if (column.isOutlined) {
          canvas.drawRRect(
            shape.deflate(0.75),
            Paint()
              ..color = switch (part) {
                0 => palette.fixed,
                1 => palette.link,
                2 => palette.saving,
                _ => LampColours.lentPart,
              }
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
        } else {
          canvas.drawRRect(shape, switch (part) {
            0 => Paint()..color = palette.fixed,
            1 => _spent(box.topLeft),
            2 => Paint()..color = palette.saving,
            _ => Paint()..color = LampColours.lentPart,
          });
        }
      }
      // On its own ground, or it would be lost in front of a column.
      final line = Rect.fromLTWH(
        middle - slot * 0.44,
        zero - column.moneyIn * scale - 1.25,
        slot * 0.88,
        2.5,
      );
      canvas
        ..drawRect(line.inflate(1), Paint()..color = palette.surface)
        ..drawRect(line, Paint()..color = palette.ink);
    }
  }

  @override
  bool shouldRepaint(_YearPainter old) =>
      !listEquals(old.columns, columns) ||
      old.palette != palette ||
      old.isRightToLeft != isRightToLeft;
}
