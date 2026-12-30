import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../domain/insight_rules.dart';
import '../../domain/month_rules.dart';
import '../../l10n/app_localizations.dart';
import '../icons.dart';
import '../large_text.dart';
import '../money_format.dart';
import '../money_text.dart';
import '../palette.dart';
import '../text_styles.dart';
import 'chart_parts.dart';

/// Where the money of a month went: a ring with a piece for each large category,
/// and below it a row for each, largest first.
///
/// Small categories share one piece, whose row opens a list of them. With large
/// text it is only the list.
///
/// Give it another key for another month, so that it starts folded again. For a
/// month without any spending it is empty, and the page says so in words.
class MoneyRing extends StatefulWidget {
  const MoneyRing({
    required this.summary,
    required this.order,
    required this.nameOf,
    required this.iconOf,
    required this.format,
    this.onOpen,
    this.asTable = false,
    super.key,
  });

  final MonthSummary summary;

  /// The user's own order of categories, which settles ties.
  final List<String> order;

  /// Null is spending without a category.
  final String Function(String? id) nameOf;

  final AppIcon Function(String? id) iconOf;
  final MoneyFormat format;
  final ValueChanged<String?>? onOpen;

  /// Every category as a list, for people who prefer to read.
  final bool asTable;

  @override
  State<MoneyRing> createState() => _MoneyRingState();
}

/// Readable on a white and on a dark card, and told apart by their brightness
/// as well.
const _colours = [
  Color(0xFF2F6FD6),
  Color(0xFF1D9D72),
  Color(0xFFD8488C),
  Color(0xFF7A5BD8),
  Color(0xFFE06A35),
  Color(0xFFB98A1B),
];

class _MoneyRingState extends State<MoneyRing> {
  var _isUnfolded = false;

  MonthSummary get _summary => widget.summary;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final format = widget.format;
    if (format.isHidden) return const HiddenChart();
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    );
    final total = _summary.billsAndSpending;
    // Money that came back can make one part more than the whole.
    String? share(int amount) =>
        amount > 0 && amount <= total ? percent.format(amount / total) : null;

    Widget row(
      String? id, {
      String? note,
      Color? colour,
      bool hasShare = true,
    }) {
      final amount = _summary.byCategory[id]!;
      final open = _summary.openByCategory[id] ?? 0;
      return ChartRow(
        widget.nameOf(id),
        format(amount),
        icon: widget.iconOf(id),
        colour: colour,
        note:
            note ??
            [
              if (hasShare) ?share(amount),
              if (open > 0) texts.chartPartOpen(format(open)),
            ].join(', '),
        onTap: widget.onOpen == null ? null : () => widget.onOpen!(id),
      );
    }

    final hasRing = !widget.asTable && !hasLargeText(context);
    final chosen = CategoryBlocks.of(_summary, widget.order);
    final all = CategoryBars.of(_summary, widget.order, isFolded: false);
    final untracked = _summary.untracked;
    final pieces = [
      for (final (i, id) in chosen.shown.indexed)
        (_summary.byCategory[id]!, _colours[i % _colours.length]),
      if (chosen.folded.isNotEmpty) (chosen.foldedAmount, palette.quiet),
      if (untracked > 0) (untracked, palette.track),
    ];

    Widget group(String name, int amount) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: styles.rowDetail),
          MoneyText(format(amount), style: styles.rowMoney),
        ],
      ),
    );

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hasRing && pieces.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                spacing: 20,
                children: [
                  ExcludeSemantics(
                    child: CustomPaint(
                      size: const Size.square(126),
                      painter: _RingPainter(pieces),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_summary.needs > 0)
                          group(texts.needs, _summary.needs),
                        if (_summary.wants > 0)
                          group(texts.wants, _summary.wants),
                        if (_summary.unsorted > 0)
                          group(texts.notSorted, _summary.unsorted),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            for (final (i, id) in chosen.shown.indexed)
              row(id, colour: _colours[i % _colours.length]),
            if (chosen.folded.isNotEmpty) ...[
              MergeSemantics(
                child: Semantics(
                  button: true,
                  expanded: _isUnfolded,
                  child: ChartRow(
                    texts.chartMore(chosen.folded.length),
                    format(chosen.foldedAmount),
                    icon: _isUnfolded ? AppIcon.down : AppIcon.next,
                    colour: palette.quiet,
                    note: share(chosen.foldedAmount),
                    onTap: () => setState(() => _isUnfolded = !_isUnfolded),
                  ),
                ),
              ),
              if (_isUnfolded)
                for (final id in chosen.folded) row(id),
            ],
          ] else
            for (final id in all.shown) row(id, hasShare: false),
          if (untracked > 0)
            ChartRow(
              texts.lineUntracked,
              format(untracked),
              note: texts.insightsUntracked,
            ),
          for (final id in all.negative) row(id, note: texts.insightsNegative),
          if (_summary.fixedOpen > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: MoneyText(
                texts.chartBillsOpen(format(_summary.fixedOpen)),
                strong: [format(_summary.fixedOpen)],
                style: styles.bodySoft,
              ),
            ),
          if (_summary.paidFromGoals > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: MoneyText(
                texts.insightsGoals(format(_summary.paidFromGoals)),
                strong: [format(_summary.paidFromGoals)],
                style: styles.bodySoft,
              ),
            ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.pieces);

  final List<(int, Color)> pieces;

  static const _width = 17.0;

  @override
  void paint(Canvas canvas, Size size) {
    final sum = pieces.fold(0, (sum, piece) => sum + piece.$1);
    if (sum <= 0) return;
    final radius = size.shortestSide / 2 - _width / 2;
    final box = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final gap = pieces.length == 1 ? 0.0 : 3 / radius;
    var from = -math.pi / 2;
    for (final (amount, colour) in pieces) {
      final sweep = 2 * math.pi * amount / sum;
      canvas.drawArc(
        box,
        from + gap / 2,
        math.max(sweep - gap, 0.02),
        false,
        Paint()
          ..color = colour
          ..style = PaintingStyle.stroke
          ..strokeWidth = _width,
      );
      from += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => !listEquals(old.pieces, pieces);
}
