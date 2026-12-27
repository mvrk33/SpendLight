import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:material_ui/material_ui.dart';

import '../domain/goal_steps.dart';
import '../l10n/app_localizations.dart';
import 'dates.dart';
import 'money_format.dart';
import 'palette.dart';
import 'text_styles.dart';

/// How a goal fills up: a bar for now and one for each coming month, with what
/// is added in stripes. When there are more months than fit, some are left out
/// and the stripes hold everything since the bar before.
class GoalChart extends StatelessWidget {
  const GoalChart({
    required this.saved,
    required this.steps,
    required this.format,
    super.key,
  });

  /// In the goal now.
  final int saved;

  /// Every month until the goal is complete. See [goalSteps].
  final List<GoalStep> steps;
  final MoneyFormat format;

  static const _height = 110.0;
  static const _gap = 7.0;

  /// As high as a year, so that all bars stand on one line.
  static const _noYear = '\u00a0';

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        // The amounts carry the meaning, so they decide how many bars fit.
        final room = (box.maxWidth + _gap) / (_labelWidth(context) + 4);
        final shown = someSteps(steps, room.floor().clamp(2, 6) - 1);
        final width = (box.maxWidth - _gap * shown.length) / (shown.length + 1);
        final top = steps.last.amount;
        // Bars of different heights would give hidden amounts away.
        double heightOf(int amount) => format.isHidden || top <= 0
            ? 0.4 * _height
            : math.max(amount, 0) / top * _height;
        final hasYears =
            shown.last.month.label.year != steps.first.month.label.year;
        int? year;
        String? yearOf(GoalStep step) {
          if (!hasYears || step.month.label.year == year) return null;
          year = step.month.label.year;
          return '$year';
        }

        return Row(
          spacing: _gap,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _Bar(
              width: width,
              height: heightOf(saved),
              isNow: true,
              amount: format.roughly(saved),
              isHidden: format.isHidden,
              name: Texts.of(context).goalChartNow,
              label: Texts.of(context).goalChartNow,
              year: hasYears ? _noYear : null,
            ),
            for (final (i, step) in shown.indexed)
              _Bar(
                width: width,
                height: heightOf(step.amount),
                added: format.isHidden
                    ? 0
                    : heightOf(step.amount) -
                          heightOf(i == 0 ? saved : shown[i - 1].amount),
                amount: format.roughly(step.amount),
                isHidden: format.isHidden,
                name: monthName(context, step.month),
                label: tinyMonthName(context, step.month),
                year: yearOf(step) ?? (hasYears ? _noYear : null),
              ),
          ],
        );
      },
    );
  }

  double _labelWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: format.roughly(steps.last.amount),
        style: TextStyles.of(context).stepMoney,
      ),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.width,
    required this.height,
    required this.amount,
    required this.isHidden,
    required this.name,
    required this.label,
    this.added = 0,
    this.isNow = false,
    this.year,
  });

  final double width;
  final double height;

  /// The striped part of [height].
  final double added;
  final String amount;
  final bool isHidden;

  /// The month in full, for screen readers.
  final String name;
  final String label;

  /// Below the first month of a year. Null when the chart has no years.
  final String? year;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final texts = Texts.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);

    // May reach into the gaps, and shrinks before it reaches the next one.
    Widget line(String text, TextStyle style) => OverflowBox(
      fit: OverflowBoxFit.deferToChild,
      maxWidth: width + GoalChart._gap - 2,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(text, maxLines: 1, style: style),
      ),
    );

    return Semantics(
      container: true,
      label: texts.goalWithAmount(name, isHidden ? texts.amountHidden : amount),
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            line(amount, styles.stepMoney),
            TweenAnimationBuilder<Offset>(
              // Both heights, so that bar and stripes move as one.
              tween: Tween(end: Offset(added, height)),
              duration: duration,
              curve: Curves.easeOutCubic,
              builder: (context, heights, _) => CustomPaint(
                size: Size(width, math.max(heights.dy, 4)),
                painter: _BarPainter(
                  added: heights.dx,
                  colour: isNow
                      ? height > 0
                            ? palette.saving
                            : palette.track
                      : palette.savingStep,
                  stripe: palette.savingInk,
                ),
              ),
            ),
            const SizedBox(height: 3),
            line(label, styles.rowDetail),
            if (year case final year?) line(year, styles.rowDetail),
          ],
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.added,
    required this.colour,
    required this.stripe,
  });

  final double added;
  final Color colour;
  final Color stripe;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(8),
    );
    canvas.drawRRect(bar, Paint()..color = colour);
    if (added <= 0) return;
    // Stripes of 3 with 3 between them, at 45 degrees. The colours blend over
    // a fraction of a pixel, or their edges would look torn.
    final step = 6 * math.sqrt1_2;
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width, math.max(added, 2)))
      ..drawRRect(
        bar,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(step, step),
            [stripe, stripe, colour, colour, stripe],
            const [0, 0.44, 0.52, 0.92, 1],
            TileMode.repeated,
          ),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.added != added || old.colour != colour || old.stripe != stripe;
}
