import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/month_rules.dart';
import '../l10n/app_localizations.dart';
import 'drawing.dart';
import 'lamp_colours.dart';
import 'money_format.dart';
import 'money_text.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// What the money of a month is used for, always in this order. [typed] is the
/// expense that is being added right now.
enum BeamPart { fixed, goals, lent, spent, typed, left }

/// How the money of a month is divided, for the arc and the straight bar.
@immutable
class MoneyParts {
  const MoneyParts._(this._shares, this._presence);

  /// Empty while there is no salary, because nothing is known to be left, and
  /// while amounts are hidden, because the drawing would give them away.
  ///
  /// [typed] is a part of what [summary] says was spent, and is shown apart
  /// from it.
  factory MoneyParts.of(
    MonthSummary summary, {
    int typed = 0,
    bool isHidden = false,
  }) {
    if (isHidden || !summary.hasSalary) return none;
    final amounts = [
      summary.fixed,
      summary.goals,
      summary.lent,
      summary.spent - typed,
      typed,
      summary.left,
    ].map((amount) => math.max(amount, 0)).toList();
    final total = amounts.fold(0, (sum, amount) => sum + amount);
    if (total == 0) return none;
    return MoneyParts._(
      [for (final amount in amounts) amount / total],
      [for (final amount in amounts) amount > 0 ? 1 : 0],
    );
  }

  static const none = MoneyParts._([0, 0, 0, 0, 0, 0], [0, 0, 0, 0, 0, 0]);

  final List<double> _shares;

  /// 1 for a part that is there and 0 for one that is not. In between while it
  /// appears, so that it grows instead of jumping to its smallest size.
  final List<double> _presence;

  double presenceOf(BeamPart part) => _presence[part.index];

  /// Whether there is anything beside the parts, which is the empty track.
  bool get showsTrack => _shares.fold(0.0, (sum, share) => sum + share) < 0.999;

  /// How long each part is when [room] is there for all. Every part is at least
  /// [smallest] long, so that it can be seen. The others give way for that.
  List<double> sizes(double room, {required double smallest}) => sizesFor(
    room * math.min(_shares.fold(0.0, (sum, share) => sum + share), 1),
    _shares,
    [for (final presence in _presence) smallest * presence],
  );

  @override
  bool operator ==(Object other) =>
      other is MoneyParts &&
      _same(other._shares, _shares) &&
      _same(other._presence, _presence);

  static bool _same(List<double> a, List<double> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(_shares), Object.hashAll(_presence));
}

/// Moves money from one part to another.
class MoneyPartsTween extends Tween<MoneyParts> {
  MoneyPartsTween({required MoneyParts end}) : super(end: end);

  @override
  MoneyParts lerp(double t) {
    List<double> between(List<double> a, List<double> b) => [
      for (var i = 0; i < a.length; i++) a[i] + (b[i] - a[i]) * t,
    ];
    return MoneyParts._(
      between(begin!._shares, end!._shares),
      between(begin!._presence, end!._presence),
    );
  }
}

/// The money of the month as a straight bar: fixed, goals, lent, spent, and what
/// is still lit. The arc in `lamp.dart` shows the same.
///
/// It says nothing to a screen reader. The amounts stand in the legend, or in
/// the texts that a page has around the bar.
class Beam extends StatelessWidget {
  const Beam({
    required this.summary,
    required this.format,
    this.typed = 0,
    this.hasLegend = true,
    this.hasHalo = false,
    super.key,
  });

  static const height = 20.0;

  final MonthSummary summary;
  final MoneyFormat format;

  /// The expense that is being typed, as a white slice before the gold. The
  /// [summary] has it already.
  final int typed;

  /// The amounts in words below the bar.
  final bool hasLegend;

  /// The warm haze behind the gold, for the one bar of a hero that has no arc.
  /// It reaches far beyond the bar.
  final bool hasHalo;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final direction = Directionality.of(context);
    final bar = ExcludeSemantics(
      child: RepaintBoundary(
        child: TweenAnimationBuilder(
          tween: MoneyPartsTween(
            end: MoneyParts.of(
              summary,
              typed: typed,
              isHidden: format.isHidden,
            ),
          ),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          builder: (context, parts, _) => CustomPaint(
            size: const Size(double.infinity, height),
            painter: _BeamPainter(parts, palette, direction, hasHalo: hasHalo),
          ),
        ),
      ),
    );
    if (!hasLegend) return bar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        bar,
        _Legend(summary: summary, format: format),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.summary, required this.format});

  final MonthSummary summary;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final style = TextStyles.of(context).rowDetail;
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final (part, text) in [
          (BeamPart.fixed, texts.beamFixed(format(summary.fixed))),
          // An unused part would only add noise.
          if (summary.goals != 0)
            (BeamPart.goals, texts.beamGoals(format(summary.goals))),
          if (summary.lent != 0)
            (
              BeamPart.lent,
              texts.nameWithAmount(texts.lineLent, format(summary.lent)),
            ),
          (BeamPart.spent, texts.beamSpent(format(summary.spent))),
          if (summary.isOver)
            (null, texts.beamOver(format(-summary.left)))
          else
            (BeamPart.left, texts.beamLeft(format(summary.left))),
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 7,
            children: [
              // Being over has no colour in the bar, so no square either.
              if (part != null) PartKey(part),
              Flexible(child: MoneyText(text, style: style)),
            ],
          ),
      ],
    );
  }
}

/// The small square that says which part of the arc or bar a text is about.
class PartKey extends StatelessWidget {
  const PartKey(this.part, {super.key});

  final BeamPart part;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size.square(12),
      painter: _KeyPainter(part, Palette.of(context)),
    ),
  );
}

/// Bars start on the right where people read from there.
void _mirror(Canvas canvas, Size size, TextDirection direction) {
  if (direction == TextDirection.rtl) {
    canvas
      ..translate(size.width, 0)
      ..scale(-1, 1);
  }
}

RRect _bar(Rect rect, {required double start, required double end}) =>
    RRect.fromRectAndCorners(
      rect,
      topLeft: Radius.circular(start),
      bottomLeft: Radius.circular(start),
      topRight: Radius.circular(end),
      bottomRight: Radius.circular(end),
    ).scaleRadii();

class _BeamPainter extends CustomPainter {
  const _BeamPainter(
    this.parts,
    this.palette,
    this.direction, {
    required this.hasHalo,
  });

  static const _gap = 3.0;
  static const _smallest = 7.0;

  final MoneyParts parts;
  final Palette palette;
  final TextDirection direction;
  final bool hasHalo;

  @override
  void paint(Canvas canvas, Size size) {
    _mirror(canvas, size, direction);
    const round = Beam.height / 2;
    if (parts.showsTrack) {
      canvas.drawRRect(
        _bar(Offset.zero & size, start: round, end: round),
        Paint()..color = palette.track,
      );
    }
    final present = BeamPart.values.fold(
      0.0,
      (sum, part) => sum + parts.presenceOf(part),
    );
    final room = size.width - _gap * math.max(present - 1, 0);
    final widths = parts.sizes(room, smallest: _smallest);
    final shown = [
      for (final part in BeamPart.values)
        if (widths[part.index] > 0) part,
    ];

    final shapes = <BeamPart, RRect>{};
    var x = 0.0;
    for (final part in shown) {
      final width = widths[part.index];
      shapes[part] = _bar(
        Rect.fromLTWH(x, 0, width, size.height),
        start: part == shown.first ? round : 6,
        end: part == shown.last ? round : 6,
      );
      x += width + _gap * parts.presenceOf(part);
    }

    // The light first, so that it falls behind the other parts. On a white page
    // it would only look like dirt.
    if (shapes[BeamPart.left] case final gold? when palette.isDark) {
      if (hasHalo) {
        paintHalo(
          canvas,
          Rect.fromCenter(center: gold.center, width: 230, height: 150),
          strength: parts.presenceOf(BeamPart.left),
        );
      }
      for (final glow in goldBeamGlow) {
        canvas.drawRRect(gold.inflate(glow.spreadRadius), glow.toPaint());
      }
    }
    shapes.forEach((part, shape) {
      final along = shape.outerRect;
      Shader sideways(List<Color> colors) =>
          LinearGradient(colors: colors).createShader(along);
      canvas.drawRRect(shape, switch (part) {
        BeamPart.fixed => Paint()..shader = sideways(LampColours.fixedBeam),
        BeamPart.goals => Paint()..color = LampColours.goalsPart,
        BeamPart.lent => Paint()..color = LampColours.lentPart,
        BeamPart.spent =>
          Paint()
            ..shader = stripes(
              LampColours.spentStripe,
              LampColours.spentGround,
            ),
        BeamPart.typed => Paint()..color = LampColours.thisExpense,
        BeamPart.left => Paint()..shader = sideways(LampColours.goldBeam),
      });
    });
  }

  @override
  bool shouldRepaint(_BeamPainter old) =>
      old.parts != parts ||
      old.palette != palette ||
      old.direction != direction ||
      old.hasHalo != hasHalo;
}

class _KeyPainter extends CustomPainter {
  const _KeyPainter(this.part, this.palette);

  final BeamPart part;
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(4),
    );
    if (part == BeamPart.goals) {
      canvas.drawRRect(
        shape.deflate(1),
        Paint()
          ..color = palette.savingInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      return;
    }
    canvas.drawRRect(shape, switch (part) {
      BeamPart.spent =>
        Paint()
          ..shader = stripes(
            LampColours.spentStripe,
            LampColours.spentGround,
            on: 2,
            off: 2,
          ),
      BeamPart.lent => Paint()..color = LampColours.lentPart,
      BeamPart.typed => Paint()..color = LampColours.thisExpense,
      BeamPart.left => Paint()..color = palette.light,
      _ => Paint()..color = palette.fixed,
    });
  }

  @override
  bool shouldRepaint(_KeyPainter old) =>
      old.part != part || old.palette != palette;
}
