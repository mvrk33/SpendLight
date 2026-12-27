import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/month_rules.dart';
import '../l10n/app_localizations.dart';
import 'lamp_colours.dart';
import 'money_format.dart';
import 'money_text.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// What the money of a month is used for, always in this order. [typed] is the
/// expense that is being added right now.
enum BeamPart { fixed, goals, spent, typed, left }

/// How the money of a month is divided, for the arc and the straight bar.
@immutable
class MoneyParts {
  const MoneyParts._(this._shares, this._presence);

  /// Empty while there is no salary, because nothing is known to be left, and
  /// while amounts are hidden, because the drawing would give them away.
  ///
  /// [typed] is taken from what is left. Beyond that it makes the whole larger.
  factory MoneyParts.of(
    MonthSummary summary, {
    int typed = 0,
    bool isHidden = false,
  }) {
    if (isHidden || !summary.hasSalary) return none;
    final amounts = [
      summary.fixed,
      summary.goals,
      summary.spent,
      typed,
      summary.left - typed,
    ].map((amount) => math.max(amount, 0)).toList();
    final total = amounts.fold(0, (sum, amount) => sum + amount);
    if (total == 0) return none;
    return MoneyParts._(
      [for (final amount in amounts) amount / total],
      [for (final amount in amounts) amount > 0 ? 1 : 0],
    );
  }

  static const none = MoneyParts._([0, 0, 0, 0, 0], [0, 0, 0, 0, 0]);

  final List<double> _shares;

  /// 1 for a part that is there and 0 for one that is not. In between while it
  /// appears, so that it grows instead of jumping to its smallest size.
  final List<double> _presence;

  double presenceOf(BeamPart part) => _presence[part.index];

  /// Whether there is anything beside the parts, which is the empty track.
  bool get showsTrack => _shares.fold(0.0, (sum, share) => sum + share) < 0.999;

  /// How long each part is when [room] is there for all. Every part is at least
  /// [smallest] long, so that it can be seen. The others give way for that.
  List<double> sizes(double room, {required double smallest}) {
    double least(int i) => smallest * _presence[i];
    final sizes = List.filled(_shares.length, 0.0);
    final small = <int>{};
    while (true) {
      var rest = room * math.min(_shares.fold(0.0, (sum, s) => sum + s), 1);
      var sum = 0.0;
      for (var i = 0; i < sizes.length; i++) {
        small.contains(i) ? rest -= least(i) : sum += _shares[i];
      }
      final before = small.length;
      for (var i = 0; i < sizes.length; i++) {
        if (small.contains(i)) continue;
        sizes[i] = sum <= 0 ? 0 : _shares[i] / sum * math.max(rest, 0);
        if (sizes[i] < least(i)) {
          sizes[i] = least(i);
          small.add(i);
        }
      }
      if (small.length == before) return sizes;
    }
  }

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

/// The money of the month as a straight bar: fixed, goals, spent, and what is
/// still lit. The arc in `lamp.dart` shows the same.
///
/// It says nothing to a screen reader. The amounts stand in the legend, or in
/// the texts that a page has around the bar.
class Beam extends StatelessWidget {
  const Beam({
    required this.summary,
    required this.format,
    this.typed = 0,
    this.hasLegend = true,
    super.key,
  });

  static const height = 20.0;

  final MonthSummary summary;
  final MoneyFormat format;

  /// The expense that is being typed, as a white slice before the gold.
  final int typed;

  /// The four amounts in words below the bar.
  final bool hasLegend;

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
            painter: _BeamPainter(parts, palette, direction),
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

/// How much of something is reached or used: a limit or a goal.
///
/// What goes over a limit is striped behind the solid part.
class PatternBar extends StatelessWidget {
  const PatternBar({
    required this.part,
    required this.share,
    this.isOver = false,
    super.key,
  });

  /// Gives the colour: [BeamPart.fixed] for needs, [BeamPart.spent] for wants
  /// and categories, [BeamPart.goals] for savings.
  final BeamPart part;

  /// From 0 to 1, or more when [isOver].
  final double share;
  final bool isOver;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(double.infinity, 10),
      painter: _PatternBarPainter(
        part: part,
        share: share,
        isOver: isOver,
        palette: Palette.of(context),
        direction: Directionality.of(context),
      ),
    ),
  );
}

/// Stripes at 45 degrees, which mean spent money or more than a limit. Drawn as
/// a repeating gradient, so nothing has to be clipped.
Shader stripes(Color stripe, Color between, {double on = 3, double off = 3}) {
  final length = on + off;
  final edge = on / length;
  // A little softness between the colours keeps the slanted edges smooth.
  const soft = 0.05;
  final end = Offset(length, length) / math.sqrt2;
  return ui.Gradient.linear(
    Offset.zero,
    end,
    [stripe, stripe, between, between, stripe],
    [0, edge - soft, edge + soft, 1 - 2 * soft, 1],
    TileMode.repeated,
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
  const _BeamPainter(this.parts, this.palette, this.direction);

  static const _gap = 3.0;
  static const _smallest = 7.0;

  final MoneyParts parts;
  final Palette palette;
  final TextDirection direction;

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
      old.direction != direction;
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
      BeamPart.typed => Paint()..color = LampColours.thisExpense,
      BeamPart.left => Paint()..color = palette.light,
      _ => Paint()..color = palette.fixed,
    });
  }

  @override
  bool shouldRepaint(_KeyPainter old) =>
      old.part != part || old.palette != palette;
}

class _PatternBarPainter extends CustomPainter {
  const _PatternBarPainter({
    required this.part,
    required this.share,
    required this.isOver,
    required this.palette,
    required this.direction,
  });

  final BeamPart part;
  final double share;
  final bool isOver;
  final Palette palette;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    _mirror(canvas, size, direction);
    const round = 5.0;
    final whole = Offset.zero & size;
    canvas.drawRRect(
      _bar(whole, start: round, end: round),
      Paint()..color = palette.track,
    );

    // Over a limit the whole bar is what was used, and the limit lies within.
    // A limit of nothing has no solid part at all.
    final solid = !isOver
        ? share.clamp(0.0, 1.0)
        : share > 1
        ? 1 / share
        : 0.0;
    final width = solid <= 0 ? 0.0 : math.max(size.width * solid, size.height);
    if (width > 0) {
      final rect = Rect.fromLTWH(0, 0, width, size.height);
      final paint = Paint();
      switch (part) {
        case BeamPart.fixed:
          paint.color = palette.need;
        case BeamPart.goals:
          paint.color = palette.saving;
        case BeamPart.spent || BeamPart.typed:
          paint.color = palette.want;
        case BeamPart.left:
          paint.shader = const LinearGradient(colors: LampColours.goldBeam)
              .createShader(rect);
      }
      canvas.drawRRect(
        _bar(rect, start: round, end: isOver ? 2 : round),
        paint,
      );
    }
    if (isOver) {
      // A little over still has to be seen.
      final start = width == 0 ? 0.0 : math.min(width + 2, size.width - 8);
      final rect = Rect.fromLTRB(start, 0, size.width, size.height);
      canvas.drawRRect(
        _bar(rect, start: width == 0 ? round : 2, end: round),
        Paint()
          ..shader = stripes(
            palette.needInk,
            palette.needInk.withValues(alpha: 0),
            on: 2,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_PatternBarPainter old) =>
      old.part != part ||
      old.share != share ||
      old.isOver != isOver ||
      old.palette != palette ||
      old.direction != direction;
}
