import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/palette.dart';
import '../../ui/surfaces.dart';

/// A small picture of the Month screen: in the colours it would have, or with
/// the parts it would show. Says nothing to a screen reader, so the words are
/// beside it.
class SmallPhone extends StatelessWidget {
  const SmallPhone({
    required this.palette,
    required this.width,
    this.other,
    this.sections = const [MonthSection.bills, MonthSection.spending],
    this.isFolded = false,
    super.key,
  });

  final Palette palette;

  /// For the right half, when the phone decides between two.
  final Palette? other;
  final double width;
  final List<MonthSection> sections;

  /// With the straight bar in place of the arc, so that more of the parts below
  /// can be seen.
  final bool isFolded;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      size: Size(width, width * _Picture.height / _Picture.width),
      painter: _Picture(this),
    ),
  );
}

/// Drawn as large as on a real phone, with the measures of the real parts, and
/// then made small.
class _Picture extends CustomPainter {
  const _Picture(this.phone);

  static const width = 390.0;
  static const height = 740.0;
  static const _corner = Radius.circular(54);

  final SmallPhone phone;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / width);
    _whole(
      canvas,
      Path()..addRRect(RRect.fromLTRBR(0, 0, width, height, _corner)),
      () {
        _page(canvas, phone.palette);
        if (phone.other case final other?) {
          final half = Path()
            ..moveTo(230, 0)
            ..lineTo(width, 0)
            ..lineTo(width, height)
            ..lineTo(160, height)
            ..close();
          _whole(canvas, half, () => _page(canvas, other));
        }
      },
    );
    canvas.restore();
  }

  /// Cuts everything that [draw] draws at once. Cut one by one, thin lines of
  /// what is below would show along the edge.
  void _whole(Canvas canvas, Path shape, VoidCallback draw) {
    canvas
      ..save()
      ..clipPath(shape)
      ..saveLayer(null, Paint());
    draw();
    canvas
      ..restore()
      ..restore();
  }

  void _page(Canvas canvas, Palette palette) {
    PagePainter(palette).paint(canvas, const Size(width, height));
    final top = phone.isFolded ? 150.0 : 392.0;
    HeroPainter(palette).paint(canvas, Size(width, top));
    phone.isFolded ? _bar(canvas, palette) : _arc(canvas, palette);
    var y = top + 14;
    for (final section in phone.sections) {
      y = _section(canvas, palette, section, y);
    }
    _tabs(canvas, palette);
  }

  void _line(
    Canvas canvas,
    double x,
    double y,
    double width,
    Color color, [
    double height = 12,
  ]) => canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, width, height),
      Radius.circular(height / 2),
    ),
    Paint()..color = color,
  );

  void _box(Canvas canvas, Rect place, Decoration box) =>
      box.createBoxPainter(() {})
        ..paint(canvas, place.topLeft, ImageConfiguration(size: place.size))
        ..dispose();

  void _title(Canvas canvas, Palette palette) =>
      _line(canvas, 26, 44, 130, palette.ink, 18);

  void _arc(Canvas canvas, Palette page) {
    final palette = page.hero;
    _title(canvas, palette);
    const centre = Offset(195, 218);
    final around = Rect.fromCircle(center: centre, radius: 138);
    void part(double from, double to, List<Color> colors, {double wide = 26}) =>
        canvas.drawArc(
          around,
          (168 + 204 * from) * math.pi / 180,
          204 * (to - from) * math.pi / 180,
          false,
          Paint()
            ..shader = LinearGradient(colors: colors).createShader(around)
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = wide,
        );
    paintHalo(
      canvas,
      Rect.fromCircle(center: const Offset(325, 200), radius: 125),
    );
    for (var i = 0; i < 6; i++) {
      final glow = LampColours.arcGlow.withValues(alpha: 0.02 + 0.016 * i);
      part(0.62, 0.99, [glow, glow], wide: 82 - 10.0 * i);
    }
    part(0.01, 0.52, LampColours.fixedArc);
    part(0.62, 0.99, LampColours.goldArc);
    _line(canvas, 145, 166, 100, palette.muted, 14);
    _line(canvas, 118, 194, 154, LampColours.number, 36);
    _line(canvas, 125, 246, 140, palette.tonal, 26);
    _box(
      canvas,
      const Rect.fromLTWH(20, 310, 350, 62),
      palette.litCardBox(radius: Radii.tile),
    );
    for (final (index, color) in [
      palette.ink,
      palette.savingInk,
      palette.ink,
    ].indexed) {
      final x = 38 + index * 116.0;
      _line(canvas, x, 326, 52, palette.muted, 10);
      _line(canvas, x, 344, 76, color, 14);
    }
  }

  void _bar(Canvas canvas, Palette page) {
    final palette = page.hero;
    _title(canvas, palette);
    _line(canvas, 236, 40, 128, LampColours.number, 26);
    void part(double from, double to, List<Color> colors) {
      final place = Rect.fromLTRB(from, 92, to, 114);
      canvas.drawRRect(
        RRect.fromRectAndRadius(place, const Radius.circular(9)),
        Paint()..shader = LinearGradient(colors: colors).createShader(place),
      );
    }

    part(22, 220, LampColours.fixedBeam);
    final gold = RRect.fromLTRBR(228, 92, 368, 114, const Radius.circular(9));
    for (final glow in goldBeamGlow) {
      canvas.drawRRect(gold.inflate(glow.spreadRadius), glow.toPaint());
    }
    part(228, 368, LampColours.goldBeam);
  }

  /// Draws one part and tells where the next one starts.
  double _section(Canvas canvas, Palette p, MonthSection section, double y) {
    void tile(double x, double y, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, 38, 38),
        const Radius.circular(Radii.iconTile),
      ),
      Paint()..color = color,
    );
    double header() {
      _line(canvas, 26, y + 8, 110, p.ink, 15);
      _line(canvas, 312, y + 9, 54, p.link, 13);
      return y + 38;
    }

    switch (section) {
      case MonthSection.goals:
        _box(
          canvas,
          Rect.fromLTWH(20, y, 350, 66),
          p.cardBox(radius: Radii.list),
        );
        tile(33, y + 14, p.savingTile);
        _line(canvas, 84, y + 26, 110, p.ink, 14);
        _line(canvas, 250, y + 15, 106, p.setAside, 36);
        return y + 82;
      case MonthSection.bills:
        final top = header();
        for (var i = 0; i < 3; i++) {
          final x = 20 + i * 175.0;
          _box(
            canvas,
            Rect.fromLTWH(x, top, 166, 100),
            p.cardBox(radius: Radii.tile),
          );
          tile(x + 13, top + 12, p.needTile);
          _line(canvas, x + 61, top + 18, 70, p.ink, 12);
          _line(canvas, x + 61, top + 36, 46, p.muted, 9);
          _line(canvas, x + 13, top + 68, 50, p.ink, 13);
          _line(canvas, x + 84, top + 58, 72, p.tonal, 32);
        }
        return top + 116;
      case MonthSection.limits:
        final top = header();
        _box(
          canvas,
          Rect.fromLTWH(20, top, 350, 84),
          p.cardBox(radius: Radii.list),
        );
        for (final (index, (color, width)) in [
          (p.need, 230.0),
          (p.want, 96.0),
        ].indexed) {
          final at = top + 16 + index * 34;
          _line(canvas, 38, at, 58, p.muted, 9);
          _line(canvas, 38, at + 14, 314, p.track, 10);
          _line(canvas, 38, at + 14, width, color, 10);
        }
        return top + 100;
      case MonthSection.spending:
        final top = header();
        _box(
          canvas,
          Rect.fromLTWH(20, top, 350, 182),
          p.cardBox(radius: Radii.list),
        );
        for (final (index, color) in [
          p.wantTile,
          p.needTile,
          p.wantTile,
        ].indexed) {
          final at = top + 5 + index * 57.0;
          tile(33, at + 10, color);
          _line(canvas, 84, at + 14, 120 - index * 18.0, p.ink, 13);
          _line(canvas, 84, at + 34, 76, p.muted, 9);
          _line(canvas, 292, at + 22, 58, p.ink, 13);
        }
        return top + 198;
    }
  }

  void _tabs(Canvas canvas, Palette p) {
    const top = height - 82;
    final fade = Rect.fromLTRB(0, top - 22, width, height);
    canvas.drawRect(fade, Paint()..shader = p.bottomFade().createShader(fade));
    _box(canvas, const Rect.fromLTWH(20, top, 274, 64), p.barBox());
    _line(canvas, 25, top + 5, 86, p.tonal, 54);
    for (var i = 0; i < 3; i++) {
      final color = i == 0 ? p.ink : p.muted;
      canvas.drawCircle(
        Offset(68 + i * 89.0, top + 24),
        8,
        Paint()..color = color,
      );
      _line(canvas, 49 + i * 89.0, top + 41, 38, color, 8);
    }
    canvas.drawCircle(
      const Offset(338, top + 32),
      32,
      Paint()..color = p.accent,
    );
    for (final (w, h) in [(26.0, 5.0), (5.0, 26.0)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: const Offset(338, top + 32),
            width: w,
            height: h,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = p.onAccent,
      );
    }
  }

  @override
  bool shouldRepaint(_Picture old) =>
      old.phone.palette != phone.palette ||
      old.phone.other != phone.other ||
      old.phone.isFolded != phone.isFolded ||
      old.phone.sections != phone.sections;
}
