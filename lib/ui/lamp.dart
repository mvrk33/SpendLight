import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/calendar.dart';
import '../domain/month_rules.dart';
import '../l10n/app_localizations.dart';
import 'balanced_text.dart';
import 'beam.dart';
import 'big_amount.dart';
import 'drawing.dart';
import 'lamp_colours.dart';
import 'large_text.dart';
import 'money_format.dart';
import 'money_text.dart';
import 'palette.dart';
import 'pill.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// What is left to spend, under an arc of all the money of the month. The part
/// that is left glows.
///
/// For the inside of a hero, over the full width of the page: put it below
/// `HeroColours`, and do not clip it, because its light reaches further than
/// its box. Large texts, very long amounts and phones on their side get a
/// straight bar instead.
class Lamp extends StatefulWidget {
  /// For a month, with a dot for each of its days.
  const Lamp({
    required this.summary,
    required this.format,
    required Period this.period,
    required Day this.today,
    this.onTap,
    this.onAddSalary,
    this.lightsUp = false,
    this.unlit,
    super.key,
  }) : label = null;

  /// Half a circle without days, for a month that is being set up. [label] says
  /// what the amount is, also when it is more than there is.
  const Lamp.half({
    required this.summary,
    required this.format,
    required String this.label,
    this.onAddSalary,
    super.key,
  }) : period = null,
       today = null,
       onTap = null,
       lightsUp = false,
       unlit = null;

  final MonthSummary summary;
  final MoneyFormat format;
  final Period? period;
  final Day? today;
  final String? label;

  /// Opens how the amount is made up. From ten lakh that is also the only place
  /// that shows it with decimals.
  final VoidCallback? onTap;

  /// For the button that stands in the lamp as long as there is no salary.
  final VoidCallback? onAddSalary;

  /// Turns the lamp on when it is first shown. Meant for once per app start.
  final bool lightsUp;

  /// Stands under an empty arc instead of the amounts, as long as nothing true
  /// can be said about what is left.
  final Widget? unlit;

  @override
  State<Lamp> createState() => _LampState();
}

class _LampState extends State<Lamp> with SingleTickerProviderStateMixin {
  late final _opening = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
    value: widget.lightsUp ? 0 : 1,
  );
  late final Animation<double> _sweep = CurvedAnimation(
    parent: _opening,
    curve: const Interval(0, 0.8, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _light = CurvedAnimation(
    parent: _opening,
    curve: const Interval(0.55, 1, curve: Curves.easeOut),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opening.isCompleted) return;
    MediaQuery.disableAnimationsOf(context)
        ? _opening.value = 1
        : _opening.forward();
  }

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final format = widget.format;
    final styles = TextStyles.of(context);
    final shape = widget.period == null ? _Arc.half : _Arc.month;

    BigAmount amount(double counted) => BigAmount(
      summary.left.abs(),
      format: format,
      alignment: Alignment.center,
      style: summary.isOver || format.isHidden
          ? styles.heroMoney
          : styles.heroMoney.copyWith(color: LampColours.number),
      isShort: widget.onTap != null,
      glows: summary.left > 0 && !format.isHidden,
      counted: counted,
    );

    final isStraight =
        hasLargeText(context) ||
        // The arc alone would fill the screen.
        MediaQuery.heightOf(context) < 480 ||
        // Shrunk any further, the number would no longer be the main thing.
        (widget.unlit == null &&
            summary.hasSalary &&
            amount(1).widthIn(context) > _Arc.room / 0.75);
    final number = AnimatedBuilder(
      animation: _sweep,
      builder: (context, _) => amount(_sweep.value),
    );
    return isStraight
        ? _Straight(lamp: widget, number: number)
        : LayoutBuilder(
            builder: (context, constraints) {
              final scale = shape.scaleFor(constraints.maxWidth);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: shape.height * scale,
                    child: _drawing(context, shape),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                      minHeight: shape.height * scale,
                    ),
                    child: _Centre(
                      lamp: widget,
                      shape: shape,
                      scale: scale,
                      number: number,
                    ),
                  ),
                ],
              );
            },
          );
  }

  Widget _drawing(BuildContext context, _Arc shape) {
    final period = widget.period;
    final today = widget.today;
    final palette = Palette.of(context);
    final word = TextSpan(
      text: Texts.of(context).today,
      style: TextStyles.of(context).today,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return ExcludeSemantics(
      child: TweenAnimationBuilder(
        tween: MoneyPartsTween(end: widget.parts),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        builder: (context, parts, _) => Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // On its own, so that the light is painted once and only fades
            // while the arc in front of it moves.
            FadeTransition(
              opacity: _light,
              child: RepaintBoundary(
                child: CustomPaint(painter: _LightPainter(shape, parts)),
              ),
            ),
            RepaintBoundary(
              child: CustomPaint(
                painter: _ArcPainter(
                  shape: shape,
                  parts: parts,
                  sweep: _sweep,
                  track: palette.track,
                  tick: palette.ink,
                  days: period?.length ?? 0,
                  today: period == null
                      ? 0
                      : today!.daysSince(period.start) + 1,
                  word: word,
                  scaler: scaler,
                  direction: direction,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sentences around the number, the same in both forms.
extension on Lamp {
  MoneyParts get parts => unlit != null
      ? MoneyParts.none
      : MoneyParts.of(summary, isHidden: format.isHidden);

  /// What stands in place of the amounts, if anything does.
  Widget? inPlace(CrossAxisAlignment alignment) =>
      unlit ??
      (summary.hasSalary
          ? null
          : _NoSalary(onAdd: onAddSalary, alignment: alignment));

  String labelIn(Texts texts) {
    if (label case final label?) return label;
    if (summary.isOver) return texts.overPlan;
    if (summary.daysLeft != null) return texts.leftToSpend;
    return period!.end <= today! ? texts.leftAtEnd : texts.leftPlanned;
  }

  TextStyle labelStyle(BuildContext context) {
    final style = TextStyles.of(context).label;
    return summary.isOver
        ? style.copyWith(color: Palette.of(context).over)
        : style;
  }

  /// Null outside the current month, and when nothing is left to divide.
  ({String text, String amount})? perDayIn(Texts texts) {
    final days = summary.daysLeft;
    final perDay = summary.perDay;
    if (label != null || days == null || perDay == null || summary.isOver) {
      return null;
    }
    final amount = format.roughly(perDay);
    return (
      text: days == 1 ? texts.perDayLast : texts.perDay(amount, days),
      amount: amount,
    );
  }

  /// What the whole arc stands for.
  Widget? wholeIn(BuildContext context) {
    final whole = summary.moneyToUse;
    if (label != null || whole <= 0) return null;
    final texts = Texts.of(context);
    return MoneyText(
      whole == summary.salaryCounted
          ? texts.ofSalary(format(whole))
          : texts.ofMoneyIn(format(whole)),
      style: TextStyles.of(context).sectionNote
          .copyWith(fontWeight: FontWeight.w400),
    );
  }
}

/// One thing to press and one to read out, if it can be pressed at all.
class _Pressable extends StatelessWidget {
  const _Pressable({required this.onTap, required this.child});

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: onTap == null
        ? child
        : Semantics(
            button: true,
            hint: Texts.of(context).seeBreakdown,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(24),
                child: child,
              ),
            ),
          ),
  );
}

/// The texts inside the arc.
class _Centre extends StatelessWidget {
  const _Centre({
    required this.lamp,
    required this.shape,
    required this.scale,
    required this.number,
  });

  final Lamp lamp;
  final _Arc shape;
  final double scale;
  final Widget number;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final room = _Arc.room * scale;

    if (lamp.inPlace(CrossAxisAlignment.center) case final other?) {
      return Padding(
        padding: EdgeInsets.only(top: shape.textTop * scale),
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: room, child: other),
        ),
      );
    }

    Widget fitted(Widget child, double width) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width * scale),
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    );
    final perDay = lamp.perDayIn(texts);
    final whole = lamp.wholeIn(context);
    // Larger texts grow upwards into the arc, where there is room.
    final growth = scaler.scale(20) - 20;
    return Padding(
      padding: EdgeInsets.only(
        top: math.max(shape.textTop * scale - growth, 0),
        bottom: math.max(growth, 0),
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: _Pressable(
          onTap: lamp.onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              fitted(
                Text(lamp.labelIn(texts), style: lamp.labelStyle(context)),
                200,
              ),
              // As high as at full size, so that nothing below moves.
              SizedBox(
                width: room,
                height: 51,
                child: Center(child: number),
              ),
              if (perDay != null)
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: fitted(
                    Pill.lamp(perDay.text, strong: perDay.amount),
                    232,
                  ),
                ),
              if (whole != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: fitted(whole, 225),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nothing can be left to spend before there is a salary.
class _NoSalary extends StatelessWidget {
  const _NoSalary({required this.onAdd, required this.alignment});

  final VoidCallback? onAdd;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: alignment,
    spacing: 14,
    children: [
      Balanced(
        child: Text(
          Texts.of(context).addSalaryHint,
          textAlign: alignment == CrossAxisAlignment.center
              ? TextAlign.center
              : null,
          style: TextStyles.of(context).body,
        ),
      ),
      if (onAdd != null)
        FilledButton(
          onPressed: onAdd,
          child: Text(Texts.of(context).addSalary),
        ),
    ],
  );
}

/// The same with a straight bar, where there is no room under an arc.
class _Straight extends StatelessWidget {
  const _Straight({required this.lamp, required this.number});

  final Lamp lamp;
  final Widget number;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final whole = lamp.wholeIn(context);
    final perDay = switch (lamp.perDayIn(texts)) {
      final perDay? => Balanced(
        child: MoneyText(
          perDay.text,
          strong: [perDay.amount],
          style: TextStyles.of(context).body
              .copyWith(color: LampColours.pillText),
        ),
      ),
      null => null,
    };
    final amount = [
      Text(lamp.labelIn(texts), style: lamp.labelStyle(context)),
      number,
    ];
    final isWide = MediaQuery.widthOf(context) >= 480 && !hasLargeText(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (lamp.inPlace(CrossAxisAlignment.start) case final other?)
            other
          else
            _Pressable(
              onTap: lamp.onTap,
              child: SizedBox(
                width: double.infinity,
                child: isWide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 24,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: amount,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [?perDay, ?whole],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...amount,
                          if (perDay != null) ...[
                            const SizedBox(height: 4),
                            perDay,
                          ],
                          ?whole,
                        ],
                      ),
              ),
            ),
          // An empty bar would say nothing.
          if (lamp.unlit == null) ...[
            SizedBox(height: isWide ? 8 : 16),
            Beam(summary: lamp.summary, format: lamp.format, hasLegend: false),
            // The arc keeps its own distance from the ledger.
            if (lamp.label == null) SizedBox(height: isWide ? 14 : 22),
          ],
        ],
      ),
    );
  }
}

/// The lamp once it has scrolled away: the straight bar and what is left. For
/// `HeroPage.folded`.
class FoldedLamp extends StatelessWidget {
  const FoldedLamp({required this.summary, required this.format, super.key});

  final MonthSummary summary;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 4, 22, 14),
    child: Row(
      spacing: 14,
      children: [
        Expanded(
          child: Beam(summary: summary, format: format, hasLegend: false),
        ),
        if (summary.hasSalary)
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.widthOf(context) * 0.45,
            ),
            child: BigAmount(
              summary.left,
              format: format,
              style: TextStyles.of(context).rateMoney,
              isShort: true,
            ),
          ),
      ],
    ),
  );
}

/// Where everything is in the arc. Lengths are for a page 390 wide, from the
/// top of the lamp and from its middle line. Angles go clockwise from the right.
class _Arc {
  const _Arc({
    required this.height,
    required this.centre,
    required this.radius,
    required this.stroke,
    required this.start,
    required this.sweep,
    required this.textTop,
    required this.halo,
    required this.haloRadius,
  });

  static const month = _Arc(
    height: 214,
    centre: Offset(0, 162),
    radius: 138,
    stroke: 23,
    start: 168,
    sweep: 204,
    textTop: 75,
    halo: Offset(130, 99),
    haloRadius: 125,
  );

  static const half = _Arc(
    height: 158,
    centre: Offset(0, 156),
    radius: 136,
    stroke: 22,
    start: 180,
    sweep: 180,
    textTop: 76,
    halo: Offset(116, 89),
    haloRadius: 115,
  );

  /// How wide the number may be.
  static const room = 216.0;

  final double height;
  final Offset centre;
  final double radius;
  final double stroke;
  final double start;
  final double sweep;
  final double textTop;
  final Offset halo;
  final double haloRadius;

  /// Smaller only on phones that are narrower than the days around the arc.
  double scaleFor(double width) => math.min(width / 345, 1);

  double get dots => radius + stroke / 2 + 10;

  Offset at(double degrees, double radius) =>
      centre + Offset.fromDirection(degrees * math.pi / 180, radius);

  /// Puts the middle line at 0, in the lengths of the design.
  double enter(Canvas canvas, Size size) {
    final scale = scaleFor(size.width);
    canvas
      ..translate(size.width / 2, 0)
      ..scale(scale);
    return size.width / 2 / scale;
  }

  /// Where the line of each part begins and ends, without its round ends. A part
  /// that is just appearing is thinner instead of shorter than its ends.
  List<({BeamPart part, double from, double to, double stroke})> lines(
    MoneyParts parts,
  ) {
    const gap = 1.4;
    final cap = stroke / 2 / radius * 180 / math.pi;
    final smallest = 2 * (cap + gap) + 0.1;
    final sizes = parts.sizes(sweep, smallest: smallest);
    final lines = <({BeamPart part, double from, double to, double stroke})>[];
    var angle = start;
    for (final part in BeamPart.values) {
      final size = sizes[part.index];
      if (size <= 0) continue;
      final end = angle + size;
      final thin = math.min(size / smallest, 1.0);
      final isFirst = angle == start;
      final isLast = (end - start - sweep).abs() < 0.1;
      final from = angle + ((isFirst ? 0 : gap) + cap) * thin;
      final to = end - ((isLast ? 0 : gap) + cap) * thin;
      lines.add((
        part: part,
        from: from,
        to: math.max(to, from + 0.05),
        stroke: stroke * thin,
      ));
      angle = end;
    }
    return lines;
  }

  void draw(Canvas canvas, double from, double to, Paint paint) =>
      canvas.drawArc(
        Rect.fromCircle(center: centre, radius: radius),
        from * math.pi / 180,
        (to - from) * math.pi / 180,
        false,
        paint,
      );
}

Paint _line(double width) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeCap = StrokeCap.round
  ..strokeWidth = width;

/// The light of the gold part: a wide haze, and a glow along the arc. There is
/// none when nothing is left.
class _LightPainter extends CustomPainter {
  const _LightPainter(this.shape, this.parts);

  final _Arc shape;
  final MoneyParts parts;

  @override
  void paint(Canvas canvas, Size size) {
    final gold = shape
        .lines(parts)
        .where((line) => line.part == BeamPart.left)
        .firstOrNull;
    if (gold == null) return;
    shape.enter(canvas, size);

    final strength = parts.presenceOf(BeamPart.left);
    paintHalo(
      canvas,
      Rect.fromCircle(center: shape.halo, radius: shape.haloRadius),
      strength: strength,
    );
    for (var i = 0; i < 16; i++) {
      shape.draw(
        canvas,
        gold.from,
        gold.to,
        _line(gold.stroke + 62 - 3.8 * i)
          ..color = LampColours.arcGlow.withValues(
            alpha: (0.006 + 0.0052 * i) * strength,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_LightPainter old) =>
      old.shape != shape || old.parts != parts;
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.shape,
    required this.parts,
    required this.sweep,
    required this.track,
    required this.tick,
    required this.days,
    required this.today,
    required this.word,
    required this.scaler,
    required this.direction,
  }) : super(repaint: sweep);

  final _Arc shape;
  final MoneyParts parts;

  /// How much of the arc is drawn while the lamp turns on.
  final Animation<double> sweep;
  final Color track;
  final Color tick;

  /// No dots when 0.
  final int days;

  /// Counted from 1. Below 1 the month is still to come, above [days] it is
  /// over.
  final int today;
  final TextSpan word;
  final TextScaler scaler;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final halfPage = shape.enter(canvas, size);
    final end = shape.start + shape.sweep;
    final cap = shape.stroke / 2 / shape.radius * 180 / math.pi;
    if (parts.showsTrack) {
      shape.draw(
        canvas,
        shape.start + cap,
        end - cap,
        _line(shape.stroke)..color = track,
      );
    }
    final drawnTo = shape.start + shape.sweep * sweep.value;
    for (final line in shape.lines(parts)) {
      final to = math.min(line.to, drawnTo - cap);
      if (to <= line.from) continue;
      shape.draw(canvas, line.from, to, _paintFor(line.part, line.stroke));
    }
    if (days > 0) _drawDays(canvas, halfPage);
  }

  Paint _paintFor(BeamPart part, double width) {
    final top = shape.centre - Offset(0, shape.radius);
    final side = Offset(shape.radius, 0);
    final paint = _line(width);
    switch (part) {
      case BeamPart.fixed:
        paint.shader = ui.Gradient.linear(
          shape.centre - side,
          top,
          LampColours.fixedArc,
        );
      case BeamPart.goals:
        paint.color = LampColours.goalsPart;
      case BeamPart.lent:
        paint.color = LampColours.lentPart;
      case BeamPart.spent:
        paint.shader = stripes(
          LampColours.spentStripe,
          LampColours.spentGround,
        );
      case BeamPart.typed:
        paint.color = LampColours.thisExpense;
      case BeamPart.left:
        paint.shader = ui.Gradient.linear(
          top,
          shape.centre + side,
          LampColours.goldArc,
          const [0, 0.5, 1],
        );
    }
    return paint;
  }

  double _angleOf(int day) => shape.start + (day - 0.5) / days * shape.sweep;

  void _drawDays(Canvas canvas, double halfPage) {
    // While the lamp turns on, the days light up one after the other.
    final lit = sweep.value * days;
    final isThisMonth = today >= 1 && today <= days;
    final covered = isThisMonth && today <= lit
        ? _drawToday(canvas, halfPage)
        : null;
    final past = Paint()..color = LampColours.day.withValues(alpha: 0.32);
    final coming = Paint()..color = LampColours.day.withValues(alpha: 0.85);
    for (var day = 1; day <= days; day++) {
      if (day == today || day > lit) continue;
      final angle = _angleOf(day);
      if (covered != null && angle > covered.from && angle < covered.to) {
        continue;
      }
      canvas.drawCircle(
        shape.at(angle, shape.dots),
        1.4,
        day < today ? past : coming,
      );
    }
  }

  /// The line for today and its word. The word stands outside the days, or
  /// takes the place of a few of them where it would leave the page or touch
  /// the title above. Then this says which.
  ({double from, double to})? _drawToday(Canvas canvas, double halfPage) {
    final angle = _angleOf(today);
    canvas.drawLine(
      shape.at(angle, shape.dots - 4),
      shape.at(angle, shape.dots + 7),
      Paint()
        ..color = tick
        ..strokeWidth = 2.5,
    );

    final text = TextPainter(
      text: word,
      textScaler: scaler,
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final baseline = text.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    final place = shape.at(angle, shape.dots + 12);
    final isLeft = place.dx < 0;
    final fits = place.dx.abs() + text.width <= halfPage - 6 && place.dy >= 2;
    ({double from, double to})? covered;
    if (fits) {
      text.paint(
        canvas,
        Offset(
          isLeft ? place.dx - text.width : place.dx,
          place.dy + 3 - baseline,
        ),
      );
    } else {
      final length = text.width / shape.dots * 180 / math.pi;
      const space = 3.0;
      final isAfter = angle + space + length <= shape.start + shape.sweep + 2;
      final from = isAfter ? angle + space : angle - space - length;
      final middle = from + length / 2;
      final at = shape.at(middle, shape.dots);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate((middle + 90) * math.pi / 180);
      text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
      canvas.restore();
      covered = (from: from - space, to: from + length + space);
    }
    text.dispose();
    return covered;
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.shape != shape ||
      old.parts != parts ||
      old.track != track ||
      old.tick != tick ||
      old.days != days ||
      old.today != today ||
      old.word != word ||
      old.scaler != scaler ||
      old.direction != direction;
}
