import 'package:material_ui/material_ui.dart';

import '../../domain/layout_prefs.dart';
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

  /// Scrolled down a little, so that more of the parts below can be seen.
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
    final top = phone.isFolded ? 92.0 : 236.0;
    canvas
      ..drawRect(
        const Rect.fromLTWH(0, 0, width, height),
        Paint()..color = palette.background,
      )
      ..drawRect(
        Rect.fromLTWH(0, 0, width, top),
        Paint()..color = palette.hero.background,
      );
    _title(canvas, palette.hero);
    if (phone.isFolded) {
      _line(canvas, 236, 40, 128, palette.hero.ink, 26);
    } else {
      _amounts(canvas, palette);
    }
    var y = top + (phone.isFolded ? 14 : 56);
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

  void _amounts(Canvas canvas, Palette page) {
    final hero = page.hero;
    _line(canvas, 26, 92, 100, hero.muted, 13);
    _line(canvas, 26, 116, 190, hero.ink, 38);
    _line(canvas, 26, 166, 150, hero.muted, 13);
    _box(canvas, const Rect.fromLTWH(20, 204, 350, 66), page.cardBox());
    for (final (index, color) in [page.ink, page.savingInk, page.ink].indexed) {
      final x = 36 + index * 116.0;
      _line(canvas, x, 220, 52, page.muted, 10);
      _line(canvas, x, 239, 76, color, 14);
    }
  }

  /// Draws one part and tells where the next one starts.
  double _section(Canvas canvas, Palette p, MonthSection section, double y) {
    void tile(double x, double y, Color color) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, 38, 38),
        const Radius.circular(19),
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
        for (var i = 0; i < 2; i++) {
          final at = top + i * 56.0;
          tile(26, at + 4, i == 0 ? p.savingTile : p.needTile);
          _line(canvas, 78, at + 8, 88, p.ink, 13);
          _line(canvas, 78, at + 28, 56, p.muted, 9);
          _line(canvas, 222, at + 17, 54, p.ink, 13);
          _box(
            canvas,
            Rect.fromLTWH(290, at + 6, 76, 34),
            ShapeDecoration(color: p.accent, shape: Radii.buttonShape),
          );
        }
        return top + 124;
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
        for (final (index, color) in [
          p.wantTile,
          p.needTile,
          p.wantTile,
        ].indexed) {
          final at = top + 5 + index * 57.0;
          tile(26, at + 4, color);
          _line(canvas, 78, at + 8, 120 - index * 18.0, p.ink, 13);
          _line(canvas, 78, at + 28, 76, p.muted, 9);
          _line(canvas, 308, at + 17, 58, p.ink, 13);
        }
        return top + 198;
    }
  }

  void _tabs(Canvas canvas, Palette p) {
    const top = height - 76;
    canvas
      ..drawRect(
        const Rect.fromLTRB(0, top, width, height),
        Paint()..color = p.bar,
      )
      ..drawRect(
        const Rect.fromLTWH(0, top, width, 1.5),
        Paint()..color = p.edge,
      );
    for (var i = 0; i < 3; i++) {
      final color = i == 0 ? p.ink : p.muted;
      canvas.drawCircle(
        Offset(65 + i * 130.0, top + 24),
        9,
        Paint()..color = color,
      );
      _line(canvas, 45 + i * 130.0, top + 42, 40, color, 8);
    }
    const add = Rect.fromLTWH(314, top - 74, 58, 58);
    canvas.drawRRect(
      RRect.fromRectAndRadius(add, const Radius.circular(16)),
      Paint()..color = p.accent,
    );
    for (final (w, h) in [(24.0, 4.0), (4.0, 24.0)]) {
      canvas.drawRect(
        Rect.fromCenter(center: add.center, width: w, height: h),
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
