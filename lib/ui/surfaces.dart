import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'lamp_colours.dart';
import 'palette.dart';

/// How round things are. Buttons, chips and the bar are round to half their
/// height, for which there is [StadiumBorder].
abstract final class Radii {
  static const hero = 36.0;
  static const sheet = 30.0;
  static const card = 26.0;

  /// Lists, the suggestion, and the groups of the settings.
  static const list = 24.0;

  /// The three amounts of the month, and small tiles.
  static const tile = 22.0;
  static const key = 18.0;
  static const lockKey = 26.0;
  static const categoryTile = 16.0;
  static const field = 14.0;
  static const iconTile = 13.0;
}

/// Turns the blur of the design, which browsers count as twice the spread of
/// the shadow, into the one Flutter counts.
double blurOf(double drawn) => math.max((drawn / 2 - 0.5) / 0.57735, 0);

/// A straight gradient at an angle that stays the same whatever the shape of
/// the box: 0 is upwards, 90 to the right, 180 downwards.
class AngledGradient extends LinearGradient {
  const AngledGradient(this.degrees, {required super.colors, super.stops});

  final double degrees;

  @override
  Shader createShader(Rect rect, {TextDirection? textDirection}) {
    final angle = degrees * math.pi / 180;
    final way = Offset(math.sin(angle), -math.cos(angle));
    final half =
        way * ((rect.width * way.dx).abs() + (rect.height * way.dy).abs()) / 2;
    final places =
        stops ??
        [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];
    const steps = 6;
    return ui.Gradient.linear(
      rect.center - half,
      rect.center + half,
      [
        colors.first,
        for (var i = 1; i < colors.length; i++)
          for (var step = 1; step <= steps; step++)
            _between(colors[i - 1], colors[i], step / steps),
      ],
      [
        places.first,
        for (var i = 1; i < places.length; i++)
          for (var step = 1; step <= steps; step++)
            ui.lerpDouble(places[i - 1], places[i], step / steps)!,
      ],
    );
  }

  /// Colours that differ in strength mix as in the design: the stronger one
  /// counts more. Otherwise gold turns grey on its way to a faint blue.
  static Color _between(Color a, Color b, double t) {
    final alpha = ui.lerpDouble(a.a, b.a, t)!;
    if (alpha == 0) return b.withValues(alpha: 0);
    double mix(double x, double y) =>
        ui.lerpDouble(x * a.a, y * b.a, t)! / alpha;
    return Color.from(
      alpha: alpha,
      red: mix(a.r, b.r),
      green: mix(a.g, b.g),
      blue: mix(a.b, b.b),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AngledGradient && other.degrees == degrees && super == other;

  @override
  int get hashCode => Object.hash(degrees, super.hashCode);
}

/// The outline of a card: one thin line that is brighter where light falls on
/// it. Works as the shape of a [ShapeDecoration], a card, a dialog or a menu.
class GradientEdge extends ShapeBorder {
  const GradientEdge({required this.radius, required this.edge, this.wash});

  final BorderRadius radius;
  final Gradient edge;

  /// Light on the surface itself, over its fill. Only for a [ShapeDecoration],
  /// which paints it below the content.
  final Gradient? wash;

  RRect _outline(Rect rect) => radius.toRRect(rect).scaleRadii();

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (rect.isEmpty) return;
    final outline = _outline(rect);
    if (wash case final wash?) {
      canvas.drawRRect(
        outline.deflate(1),
        Paint()..shader = wash.createShader(rect),
      );
    }
    canvas.drawRRect(
      outline.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = edge.createShader(rect),
    );
  }

  /// The content does not move for the line. It is thinner than any padding.
  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_outline(rect));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect);

  @override
  bool get preferPaintInterior => true;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) =>
      // The line lies beside the fill and not on it, or it would hardly show on
      // a white card.
      canvas.drawRRect(_outline(rect).deflate(1), paint);

  @override
  ShapeBorder scale(double t) =>
      GradientEdge(radius: radius * t, edge: edge, wash: wash);

  @override
  bool operator ==(Object other) =>
      other is GradientEdge &&
      other.radius == radius &&
      other.edge == edge &&
      other.wash == wash;

  @override
  int get hashCode => Object.hash(radius, edge, wash);
}

/// What pages, cards, sheets and the bar are made of.
extension Surfaces on Palette {
  /// The outline of a plain card. The fill is up to the widget.
  GradientEdge cardShape({double radius = Radii.card}) => GradientEdge(
    radius: BorderRadius.circular(radius),
    edge: AngledGradient(
      160,
      colors: [edge, edgeEnd, edgeEnd],
      stops: const [0, 0.45, 1],
    ),
  );

  ShapeDecoration cardBox({double radius = Radii.card}) => ShapeDecoration(
    gradient: _down(card, cardEnd),
    shadows: cardShadow,
    shape: cardShape(radius: radius),
  );

  /// A card the lamp shines on. In the light theme it is a plain card, because
  /// no warm light may touch a white surface.
  ShapeDecoration litCardBox({double radius = Radii.card}) => !isDark
      ? cardBox(radius: radius)
      : ShapeDecoration(
          gradient: _down(litCard, litCardEnd),
          shadows: cardShadow,
          shape: GradientEdge(
            radius: BorderRadius.circular(radius),
            edge: AngledGradient(
              205,
              colors: [LampColours.onEdge, LampColours.afterEdge, edgeEnd],
              stops: const [0, 0.38, 1],
            ),
            wash: AngledGradient(
              205,
              colors: [
                LampColours.onCard,
                LampColours.onCard.withValues(alpha: 0),
              ],
              stops: const [0, 0.22],
            ),
          ),
        );

  /// The floating bar with the tabs, round to half its height.
  ShapeDecoration barBox({double height = 64}) => ShapeDecoration(
    gradient: _down(bar, barEnd),
    shadows: cardShadow,
    shape: GradientEdge(
      radius: BorderRadius.circular(height / 2),
      edge: AngledGradient(
        160,
        colors: [edge, edgeEnd, edgeEnd],
        stops: const [0, 0.6, 1],
      ),
    ),
  );

  /// The outline of a sheet from the bottom. Only its top edge is lit.
  GradientEdge get sheetShape => GradientEdge(
    radius: const BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
    edge: _down(edge, edge.withValues(alpha: 0), end: 0.1),
  );

  List<BoxShadow> get cardShadow => isDark
      ? [
          BoxShadow(
            offset: const Offset(0, 12),
            blurRadius: blurOf(26),
            color: const Color(0x47000000),
          ),
        ]
      : [
          BoxShadow(
            offset: const Offset(0, 1),
            blurRadius: blurOf(2),
            color: const Color(0x1212203A),
          ),
          BoxShadow(
            offset: const Offset(0, 12),
            blurRadius: blurOf(26),
            color: const Color(0x172B4073),
          ),
        ];

  List<BoxShadow> get sheetShadow => [
    BoxShadow(
      offset: const Offset(0, -10),
      blurRadius: blurOf(30),
      color: const Color(0x33000000),
    ),
  ];

  /// What the content fades out behind at the bottom of a page: [solidAt] is
  /// 0.2 behind the bar, which is 102 high, and 0.8 on pages without it, 60
  /// high.
  LinearGradient bottomFade({double solidAt = 0.2}) =>
      _down(page.last.withValues(alpha: 0), page.last, end: solidAt);

  /// The page from top to bottom, for a page of this height.
  LinearGradient pageGradient(double height) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: page,
    stops: page.length != 5
        ? null
        : [
            for (final place in const [0, 240, 400, 560])
              math.min(place / math.max(height, 1), 1.0),
            1,
          ],
  );

  /// The ground of a large card over a page. Without any light behind the page,
  /// it is that of a card, or it would not be seen.
  LinearGradient get dialogGradient => hero.page.length == 5
      ? heroGradient
      : _down(hero.litCard, hero.litCardEnd);

  /// The hero on its own, as in the light theme. Darkest at the bottom.
  LinearGradient get heroGradient {
    final room = hero.page;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [room[0], room[1], Color.lerp(room[1], room.last, 0.35)!],
      stops: const [0, 0.6, 1],
    );
  }
}

LinearGradient _down(Color from, Color to, {double end = 1}) => LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [from, to],
  stops: [0, end],
);

/// The shadow and the light on the gold part of the straight bar.
final goldBeamGlow = [
  BoxShadow(blurRadius: blurOf(16), color: LampColours.beamGlow),
  BoxShadow(
    blurRadius: blurOf(44),
    spreadRadius: 6,
    color: LampColours.beamGlowWide,
  ),
];

/// The round haze behind the gold of an arc or a bar. The gold itself draws it,
/// so that it is there exactly as long as there is money left.
void paintHalo(Canvas canvas, Rect place, {double strength = 1}) =>
    canvas.drawOval(
      place,
      Paint()
        ..color = Color.fromRGBO(0, 0, 0, strength)
        ..shader = const RadialGradient(
          colors: LampColours.halo,
          stops: LampColours.haloStops,
        ).createShader(place),
    );

/// The cool light in the top corner, as wide on every phone.
void _paintSky(Canvas canvas, Rect rect, Color sky) {
  if (sky.a == 0) return;
  final centre = Offset(rect.left + rect.width * 0.12, rect.top);
  const flat = 330 / 430;
  final squash = Float64List(16)
    ..[0] = 1
    ..[5] = flat
    ..[10] = 1
    ..[13] = centre.dy * (1 - flat)
    ..[15] = 1;
  canvas.drawRect(
    rect,
    Paint()
      ..shader = ui.Gradient.radial(
        centre,
        430,
        [sky, sky.withValues(alpha: 0)],
        [0, 0.74],
        TileMode.clamp,
        squash,
      ),
  );
}

/// The ground of a whole page. It does not scroll, so put it behind the list
/// and in a [RepaintBoundary].
class PagePainter extends CustomPainter {
  const PagePainter(this.palette);

  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()..shader = palette.pageGradient(size.height).createShader(rect),
    );
    _paintSky(canvas, rect, palette.sky);
  }

  @override
  bool shouldRepaint(PagePainter old) => old.palette != palette;
}

/// The ground of a hero with its round lower corners and its shadow.
///
/// In the dark it paints nothing: the page behind it already is the room, so
/// there is no seam.
class HeroPainter extends CustomPainter {
  const HeroPainter(this.palette);

  /// The palette of the page, not the one inside the hero.
  final Palette palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (palette.isDark) return;
    final rect = Offset.zero & size;
    const corner = Radius.circular(Radii.hero);
    final shape = RRect.fromRectAndCorners(
      rect,
      bottomLeft: corner,
      bottomRight: corner,
    );
    final shadow = BoxShadow(
      offset: const Offset(0, 18),
      blurRadius: blurOf(34),
      spreadRadius: -20,
      color: const Color(0x800F1C42),
    );
    canvas
      ..drawRRect(
        shape.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      )
      ..drawRRect(
        shape,
        Paint()..shader = palette.heroGradient.createShader(rect),
      )
      ..save()
      ..clipRRect(shape);
    _paintSky(canvas, rect, palette.hero.sky);
    canvas.restore();
  }

  @override
  bool shouldRepaint(HeroPainter old) => old.palette != palette;
}
