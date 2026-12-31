import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../domain/insight_rules.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../dates.dart';
import '../drawing.dart';
import '../large_text.dart';
import '../money_format.dart';
import '../palette.dart';
import '../text_styles.dart';
import 'chart_parts.dart';
import '../balanced_text.dart';

/// Needs, wants and savings of each month on top of each other, with what is
/// still planned for goals as a dashed box. A tap chooses a month.
///
/// One month alone is no trend, so that is told in words. With large text it is
/// a table.
class SixMonths extends StatelessWidget {
  const SixMonths({
    required this.months,
    required this.chosen,
    required this.today,
    required this.firstLogged,
    required this.oldest,
    required this.format,
    required this.onChosen,
    this.planned,
    this.asTable = false,
    super.key,
  });

  /// Oldest first.
  final List<InsightMonth> months;
  final int chosen;
  final Day today;
  final Day? firstLogged;

  /// Nothing before this month can be chosen.
  final Period oldest;
  final MoneyFormat format;
  final ValueChanged<int> onChosen;

  /// The amount for goals in the month that is going on.
  final int? planned;
  final bool asTable;

  bool _canChoose(int index) => months[index].period.start >= oldest.start;

  /// What is planned for goals and not set aside yet.
  int _toCome(InsightMonth month) => month.period.contains(today)
      ? math.max((planned ?? 0) - month.summary.savings, 0)
      : 0;

  @override
  Widget build(BuildContext context) {
    if (format.isHidden) return const HiddenChart();
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final isTrend = months.where((m) => !m.isEmpty).length > 1;
    final groups = <(String, Color, int Function(MonthSummary))>[
      (texts.needs, palette.need, (s) => s.needs),
      (texts.wants, palette.want, (s) => s.wants),
      if (months.any((m) => !m.isEmpty && m.summary.unsorted != 0))
        (texts.notSorted, palette.quiet, (s) => s.unsorted),
      (texts.savings, palette.saving, (s) => s.savings),
    ];
    final states = [
      for (final month in months)
        stateOf(month, today: today, firstLogged: firstLogged),
    ];

    String? stateName(int index) => switch (states[index]) {
      MonthState.empty => texts.stateEmpty,
      MonthState.soFar => texts.stateSoFar,
      MonthState.notSetUp => texts.stateNotSetUp,
      MonthState.startedPartway => texts.statePartway(
        shortDate(context, firstLogged!),
      ),
      MonthState.nothingLogged => texts.stateNothingLogged,
      MonthState.full => null,
    };
    String heading(int index) => [
      monthName(context, months[index].period),
      ?stateName(index),
    ].join(', ');
    String? plan(InsightMonth month) => switch (_toCome(month)) {
      0 => null,
      final rest when month.summary.savings > 0 => texts.chartPlannedMore(
        format(rest),
      ),
      final rest => texts.chartPlanned(format(rest)),
    };
    Widget note(String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Balanced(child: Text(text, style: styles.rowDetail)),
    );

    if (!isTrend || asTable || hasLargeText(context)) {
      return Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ChartTitle(isTrend ? texts.insightsTrend : texts.insightsGroups),
            for (final (index, month) in months.indexed.toList().reversed)
              if (isTrend || index == chosen)
                MergeSemantics(
                  child: InkWell(
                    onTap: isTrend && _canChoose(index)
                        ? () => onChosen(index)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // The page says which month it is.
                          if (isTrend)
                            Text(heading(index), style: styles.rowTitle),
                          if (!month.isEmpty)
                            for (final (name, _, of) in groups)
                              ChartRow(name, format(of(month.summary))),
                          if (plan(month) case final plan?)
                            Text(plan, style: styles.rowDetail),
                          // As high as a finger needs.
                          if (month.isEmpty) const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
            if (isTrend) note(texts.trendGroups),
          ],
        ),
      );
    }

    String spoken(int index) => [
      heading(index),
      if (!months[index].isEmpty)
        for (final (name, _, of) in groups)
          '$name ${format(of(months[index].summary))}',
      ?plan(months[index]),
    ].join('. ');
    // The current month looks finished, because its bills all count already.
    // Other months that are not the whole story are only outlined.
    bool isOutlined(int index) => switch (states[index]) {
      MonthState.notSetUp ||
      MonthState.startedPartway ||
      MonthState.nothingLogged => true,
      _ => false,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ChartTitle(
          texts.insightsTrend,
          beside: Wrap(
            spacing: 11,
            runSpacing: 2,
            children: [
              for (final (name, color, _) in groups)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 5,
                  children: [
                    ChartKey(color),
                    Flexible(child: Text(name, style: styles.rowDetail)),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Material(
          type: MaterialType.transparency,
          child: LayoutBuilder(
            builder: (context, size) {
              final slot = size.maxWidth / months.length;
              return Stack(
                children: [
                  ExcludeSemantics(
                    child: Column(
                      children: [
                        CustomPaint(
                          size: const Size(double.infinity, _plot),
                          painter: _MonthsPainter(
                            columns: [
                              for (final (index, m) in months.indexed)
                                _Column(
                                  parts: [
                                    if (!m.isEmpty)
                                      for (final (_, _, of) in groups)
                                        of(m.summary),
                                  ],
                                  planned: m.isEmpty ? 0 : _toCome(m),
                                  plan: m.isEmpty ? null : plan(m),
                                  isOutlined: isOutlined(index),
                                ),
                            ],
                            colors: [for (final (_, color, _) in groups) color],
                            letters: Lettering.of(context),
                            palette: palette,
                            style: styles.chart,
                          ),
                        ),
                        Row(
                          children: [
                            for (final (index, m) in months.indexed)
                              Expanded(
                                child: Text(
                                  tinyMonthName(context, m.period),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.clip,
                                  softWrap: false,
                                  style: index == chosen
                                      ? styles.chartNow
                                      : styles.chart,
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
                        for (var i = 0; i < months.length; i++)
                          Expanded(
                            child: Semantics(
                              container: true,
                              // Too narrow to be found with a switch or a
                              // shaking hand. The arrows of the page do the
                              // same.
                              button: _canChoose(i) && slot >= 48,
                              selected: i == chosen,
                              label: spoken(i),
                              onTap: _canChoose(i) && slot >= 48
                                  ? () => onChosen(i)
                                  : null,
                              child: InkWell(
                                excludeFromSemantics: true,
                                borderRadius: BorderRadius.circular(10),
                                onTap: _canChoose(i) ? () => onChosen(i) : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (Iterable<int>.generate(months.length).any(isOutlined))
          note(texts.trendOutline),
      ],
    );
  }
}

/// The height of the columns with the line they stand on.
const _plot = 90.0;

@immutable
class _Column {
  const _Column({
    required this.parts,
    required this.planned,
    required this.plan,
    required this.isOutlined,
  });

  /// From the bottom up. Empty when nothing was saved, which is not the same as
  /// nothing spent.
  final List<int> parts;
  final int planned;

  /// [planned] in words.
  final String? plan;
  final bool isOutlined;

  int get top => parts.where((p) => p > 0).fold(planned, (a, b) => a + b);
  int get bottom => parts.where((p) => p < 0).fold(0, (a, b) => a + b);

  @override
  bool operator ==(Object other) =>
      other is _Column &&
      listEquals(other.parts, parts) &&
      other.planned == planned &&
      other.plan == plan &&
      other.isOutlined == isOutlined;

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(parts), planned, plan, isOutlined);
}

class _MonthsPainter extends CustomPainter {
  const _MonthsPainter({
    required this.columns,
    required this.colors,
    required this.letters,
    required this.palette,
    required this.style,
  });

  final List<_Column> columns;
  final List<Color> colors;
  final Lettering letters;
  final Palette palette;
  final TextStyle style;

  static const _gap = 2.0;

  /// Never so short that a part seems to be missing.
  static const _smallest = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final low = columns.map((c) => c.bottom).fold(0, math.min);
    final high = columns.map((c) => c.top).fold(1, math.max);
    final slot = size.width / columns.length;
    final width = math.min(slot - 12, 24.0);
    final line = letters.lineOf(style);
    double middle(int index) => slot * (index + 0.5);

    // What is planned is named beside its box where the months before it are
    // low enough, and above it where they are not.
    final named = columns.indexWhere((c) => c.plan != null);
    final words = named < 0
        ? 0.0
        : letters.widthOf(columns[named].plan!, style);
    var isBeside = false;
    if (named >= 0) {
      final from = middle(named) - width / 2 - 8 - words;
      const room = _plot - 3;
      double height(num value) => room * value / (high - low);
      final boxTop = height(columns[named].top);
      final box = height(columns[named].planned);
      final lowest = boxTop - box / 2 - line / 2;
      isBeside =
          from >= 0 &&
          boxTop - box / 2 + line / 2 <= room + 4 &&
          [
            for (var i = 0; i < named; i++)
              if (middle(i) + width / 2 > from) height(columns[i].top),
          ].every((top) => top <= lowest + 2);
    }

    final above = named < 0 || isBeside ? 0.0 : line;
    final ground = _plot - 1.5;
    final scale = (ground - 1 - above - 1) / (high - low);
    final zero = ground - 1 + low * scale;

    canvas.save();
    if (letters.isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas.drawLine(
      Offset(0, low < 0 ? zero : ground),
      Offset(size.width, low < 0 ? zero : ground),
      Paint()..color = palette.line,
    );
    Rect? planBox;
    final tops = <double>[];
    for (final (index, column) in columns.indexed) {
      final left = middle(index) - width / 2;
      if (column.parts.isEmpty) {
        tops.add(zero);
        canvas.drawLine(
          Offset(middle(index) - 4, zero - 0.5),
          Offset(middle(index) + 4, zero - 0.5),
          Paint()
            ..color = palette.quiet
            ..strokeWidth = 2,
        );
        continue;
      }
      var up = zero;
      var down = zero;
      final lastUp = column.parts.lastIndexWhere((p) => p > 0);
      final lastDown = column.parts.lastIndexWhere((p) => p < 0);
      for (final (part, amount) in column.parts.indexed) {
        if (amount == 0) continue;
        final full = math.max(amount.abs() * scale, _smallest + _gap);
        final isUp = amount > 0;
        final top = isUp ? up - full + _gap : down;
        final corner = Radius.circular(math.min(4, full - _gap));
        final isEnd = part == (isUp ? lastUp : lastDown);
        final up_ = isUp && isEnd ? corner : Radius.zero;
        final down_ = !isUp && isEnd ? corner : Radius.zero;
        final shape = RRect.fromRectAndCorners(
          Rect.fromLTWH(left, top, width, full - _gap),
          topLeft: up_,
          topRight: up_,
          bottomLeft: down_,
          bottomRight: down_,
        );
        isUp ? up -= full : down += full;
        canvas.drawRRect(
          column.isOutlined ? shape.deflate(0.75) : shape,
          Paint()
            ..color = colors[part]
            ..style = column.isOutlined
                ? PaintingStyle.stroke
                : PaintingStyle.fill
            ..strokeWidth = 1.5,
        );
      }
      if (column.planned > 0) {
        final height = math.max(column.planned * scale - 3, 7.0);
        planBox = Rect.fromLTWH(left + 1, up - height, width - 2, height);
        drawDashes(
          canvas,
          Path()..addRRect(
            RRect.fromRectAndRadius(
              planBox,
              Radius.circular(math.min(4, height / 2)),
            ),
          ),
          palette.saving,
        );
        up -= height + 1;
      }
      tops.add(up);
    }
    canvas.restore();

    if (planBox != null && named >= 0) {
      final left = isBeside
          ? planBox.left - 9 - words
          : math.max(planBox.right + 1 - words, 0.0);
      // Above every column that the words reach over.
      final highest = [
        for (final (index, top) in tops.indexed)
          if (middle(index) + width / 2 > left &&
              middle(index) - width / 2 < left + words)
            top,
      ].reduce(math.min);
      final top = isBeside
          ? planBox.center.dy - line / 2
          : math.max(highest - line, 0.0);
      letters.paint(
        canvas,
        columns[named].plan!,
        style,
        Offset(letters.isRightToLeft ? size.width - left - words : left, top),
      );
    }
  }

  @override
  bool shouldRepaint(_MonthsPainter old) =>
      !listEquals(old.columns, columns) ||
      !listEquals(old.colors, colors) ||
      old.letters != letters ||
      old.palette != palette;
}
