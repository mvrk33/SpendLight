import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../domain/month_pace.dart';
import '../../l10n/app_localizations.dart';
import '../cards.dart';
import '../dates.dart';
import '../drawing.dart';
import '../large_text.dart';
import '../money_format.dart';
import '../palette.dart';
import '../surfaces.dart';
import '../text_styles.dart';
import 'chart_parts.dart';

/// How the month is going, in a few words and with the line of what was spent
/// against the dotted one of the plan.
class PaceCard extends StatelessWidget {
  const PaceCard({
    required this.pace,
    required this.period,
    required this.format,
    this.onTap,
    super.key,
  });

  final MonthPace pace;
  final Period period;
  final MoneyFormat format;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final isWell = pace.ahead >= 0;
    final amount = format.roughly(pace.ahead.abs());
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 11),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                isWell ? texts.paceWell : texts.paceFast,
                style: styles.rowTitle,
              ),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: isWell ? palette.savingTile : palette.wantTile,
                  shape: Radii.buttonShape,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    isWell ? texts.paceUnder(amount) : texts.paceOver(amount),
                    style: styles.rowDetail.copyWith(
                      color: isWell ? palette.savingInk : palette.wantInk,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (!hasLargeText(context))
            // The words above say it already.
            ExcludeSemantics(
              child: CustomPaint(
                size: Size(
                  double.infinity,
                  _PacePainter.plot +
                      Lettering.of(context).lineOf(styles.chart),
                ),
                painter: _PacePainter(
                  pace: pace,
                  first: shortDate(context, period.start.addDays(pace.start)),
                  now: texts.today,
                  last: shortDate(context, period.lastDay),
                  letters: Lettering.of(context),
                  palette: palette,
                  styles: styles,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PacePainter extends CustomPainter {
  const _PacePainter({
    required this.pace,
    required this.first,
    required this.now,
    required this.last,
    required this.letters,
    required this.palette,
    required this.styles,
  });

  final MonthPace pace;
  final String first;
  final String now;
  final String last;
  final Lettering letters;
  final Palette palette;
  final TextStyles styles;

  static const plot = 92.0;
  static const _top = 8.0;
  static const _bottom = 84.0;
  static const _side = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    var low = 0;
    var high = math.max(pace.budget, 1);
    for (final value in pace.spent) {
      low = math.min(low, value);
      high = math.max(high, value);
    }
    // Days that are over, from where the plan began to all.
    double x(num days) =>
        _side +
        (size.width - 2 * _side) *
            (days - pace.start) /
            math.max(pace.length - pace.start, 1);
    double y(num value) =>
        _bottom - (_bottom - _top) * (value - low) / (high - low);

    final line = [
      Offset(x(pace.start), y(0)),
      for (final (i, value) in pace.spent.indexed)
        Offset(x(pace.start + i + 1), y(value)),
    ];
    final end = line.last;

    canvas.save();
    if (letters.isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas.drawPath(
      Path()..addPolygon([line.first, ...line, Offset(end.dx, y(0))], true),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.need.withValues(alpha: 0.26),
            palette.need.withValues(alpha: 0.03),
          ],
        ).createShader(const Rect.fromLTRB(0, _top, 1, _bottom)),
    );
    drawDashes(
      canvas,
      Path()
        ..moveTo(line.first.dx, y(0))
        ..lineTo(x(pace.length), y(pace.budget)),
      palette.quiet,
      width: 2,
      on: 4,
      off: 5,
    );
    canvas
      ..drawPath(
        Path()..addPolygon(line, false),
        Paint()
          ..color = palette.need
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(end, 7, Paint()..color = palette.card)
      ..drawCircle(end, 5, Paint()..color = palette.need);
    canvas.restore();

    Rect at(String text, TextStyle style, double centre) {
      final width = letters.widthOf(text, style);
      return Rect.fromLTWH(
        (centre - width / 2)
            .clamp(0, math.max<double>(size.width - width, 0))
            .toDouble(),
        plot,
        width,
        letters.lineOf(style),
      );
    }

    void write(String text, TextStyle style, Rect place) => letters.paint(
      canvas,
      text,
      style,
      Offset(
        letters.isRightToLeft ? size.width - place.right : place.left,
        place.top,
      ),
    );

    // Today matters most, so the others make room for it.
    final today = at(now, styles.chartNow, end.dx);
    write(now, styles.chartNow, today);
    for (final (text, centre) in [(first, 0.0), (last, size.width)]) {
      final place = at(text, styles.chart, centre);
      if (!place.overlaps(today.inflate(8))) write(text, styles.chart, place);
    }
  }

  @override
  bool shouldRepaint(_PacePainter old) =>
      !listEquals(old.pace.spent, pace.spent) ||
      old.pace.budget != pace.budget ||
      old.pace.start != pace.start ||
      old.pace.length != pace.length ||
      old.first != first ||
      old.now != now ||
      old.last != last ||
      old.letters != letters ||
      old.palette != palette;
}
