import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/calendar.dart';
import '../../domain/loan_plan.dart';
import '../../l10n/app_localizations.dart';
import '../dates.dart';
import '../drawing.dart';
import '../money_format.dart';
import '../palette.dart';
import '../text_styles.dart';
import 'chart_parts.dart';

/// How a loan goes down to nothing, from now to its last EMI. With [tried] a
/// second line shows what paying extra would do, and the first one is dashed.
///
/// Only for a loan with an end, and not while amounts are hidden.
class LoanCurve extends StatelessWidget {
  const LoanCurve({
    required this.plan,
    required this.format,
    this.tried,
    super.key,
  });

  final LoanSchedule plan;
  final LoanSchedule? tried;
  final MoneyFormat format;

  static const _height = 92.0;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final tried = this.tried;
    final last = tried == null || tried.months.length < plan.months.length
        ? plan.last!
        : tried.last!;
    String month(Day day) => monthOfYear(context, day.year, day.month);

    final chart = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(format.roughly(plan.balance), style: styles.stepMoney),
        const SizedBox(height: 4),
        CustomPaint(
          size: const Size(double.infinity, _height),
          painter: _CurvePainter(
            plan: plan,
            tried: tried,
            line: palette.need,
            planned: palette.quiet,
            ground: palette.line,
            isRightToLeft: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          children: [
            Text(texts.goalChartNow, style: styles.rowDetail),
            Text(month(last), style: styles.rowDetail),
          ],
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: texts.loanChartSpoken(
            format.roughly(plan.balance),
            month(plan.last!),
          ),
          excludeSemantics: true,
          child: chart,
        ),
        // The words below the chart say what it means.
        if (tried != null)
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 16,
                runSpacing: 4,
                children: [
                  for (final (key, name) in [
                    (ChartKey(palette.need), texts.loanChartExtra),
                    (ChartKey.dashed(palette.quiet), texts.loanChartNow),
                  ])
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        key,
                        Flexible(child: Text(name, style: styles.rowDetail)),
                      ],
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _CurvePainter extends CustomPainter {
  const _CurvePainter({
    required this.plan,
    required this.tried,
    required this.line,
    required this.planned,
    required this.ground,
    required this.isRightToLeft,
  });

  final LoanSchedule plan;
  final LoanSchedule? tried;
  final Color line;
  final Color planned;
  final Color ground;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final count = math.max(plan.months.length, tried?.months.length ?? 0);
    const edge = 1.5;
    Offset at(int month, int balance) => Offset(
      edge + (size.width - 2 * edge) * month / count,
      edge + (size.height - 2 * edge) * (1 - balance / plan.balance),
    );
    Path curve(LoanSchedule schedule) {
      final start = at(0, plan.balance);
      final path = Path()..moveTo(start.dx, start.dy);
      // What is paid at once goes straight down.
      final first = at(0, schedule.balance);
      path.lineTo(first.dx, first.dy);
      for (final (index, month) in schedule.months.indexed) {
        final next = at(index + 1, month.balance);
        path.lineTo(next.dx, next.dy);
      }
      return path;
    }

    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      Paint()..color = ground,
    );
    final shown = tried ?? plan;
    final path = curve(shown);
    canvas.drawPath(
      Path.from(path)
        ..lineTo(at(0, 0).dx, size.height - edge)
        ..close(),
      Paint()..color = line.withValues(alpha: 0.14),
    );
    if (tried != null) drawDashes(canvas, curve(plan), planned, on: 4, off: 4);
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.plan != plan ||
      old.tried != tried ||
      old.line != line ||
      old.planned != planned ||
      old.ground != ground ||
      old.isRightToLeft != isRightToLeft;
}
