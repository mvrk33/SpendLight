import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'goal_art.dart';
import 'goal_picture.dart';
import 'lamp_colours.dart';
import 'large_text.dart';
import 'money_format.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'svg_path.dart';
import 'text_styles.dart';
import 'theme.dart';

/// The hero of the page of a goal: a painted evening in which a light climbs
/// towards its mark as money is set aside.
///
/// It is as high as its content needs, and that content wears the colours of a
/// hero. The picture says nothing the texts do not say, so screen readers skip
/// it.
class GoalScene extends StatelessWidget {
  const GoalScene({
    required this.art,
    required this.saved,
    required this.target,
    required this.format,
    required this.header,
    required this.child,
    super.key,
  });

  final GoalArt art;
  final int saved;
  final int target;
  final MoneyFormat format;

  /// The row with the back button and the name, from the top of the screen. It
  /// leaves room for the clock itself.
  final Widget header;

  /// The amounts. They stay on the side where the picture is empty, or above
  /// the whole picture when the text is large.
  final Widget child;

  /// How far across the light climbs.
  static const _across = 0.6615;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final isLarge = hasLargeText(context);
    final clock = MediaQuery.paddingOf(context).top;
    final mark = isLarge ? null : clock + 68;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        return CustomPaint(
          painter: HeroPainter(palette),
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: goalPart(saved, target, format)),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 700),
                    curve: Curves.easeOutCubic,
                    builder: (context, part, _) => Stack(
                      children: [
                        Positioned.fill(
                          child: RepaintBoundary(
                            child: CustomPaint(
                              painter: _ScenePainter(
                                art: art,
                                part: part,
                                clock: clock,
                                mark: mark,
                                isDarkPage: palette.isDark,
                                isMirrored:
                                    Directionality.of(context) ==
                                    TextDirection.rtl,
                              ),
                            ),
                          ),
                        ),
                        if (mark != null && !format.isHidden)
                          _MarkLabel(
                            text: format(target),
                            y: mark,
                            // Steps aside when the light arrives.
                            start:
                                width * _across +
                                16 +
                                24 * ((part - 0.6) / 0.25).clamp(0, 1),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: width,
                  minHeight: clock + 300,
                ),
                child: HeroColours(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      header,
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          22,
                          14,
                          isLarge ? 22 : width * (1 - _across) + 50,
                          isLarge ? _roomBelow : 138,
                        ),
                        child: child,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// What the light needs below large text: its whole way, and the ground.
const _roomBelow = 270.0;

/// From the horizon to the bottom. A card covers the lowest 38.
const _groundHeight = 68.0;

class _MarkLabel extends StatelessWidget {
  const _MarkLabel({required this.text, required this.y, required this.start});

  final String text;
  final double y;
  final double start;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: y - 16,
    height: 32,
    start: start,
    end: 8,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        text,
        maxLines: 1,
        style: TextStyles.of(context).blockMoney.copyWith(color: Colors.white),
      ),
    ),
  );
}

/// The colours of one evening.
class _Mood {
  const _Mood({
    required this.sky,
    required this.light,
    required this.halo,
    required this.ground,
    required this.hills,
  });

  static const trip = _Mood(
    sky: SceneColours.goaSky,
    light: SceneColours.sun,
    halo: SceneColours.sunHalo,
    ground: [SceneColours.sea, SceneColours.seaDeep],
    hills: SceneColours.hills,
  );
  static const gift = _Mood(
    sky: [
      Color(0xFF141F47),
      Color(0xFF3B2A78),
      Color(0xFF7A3CA0),
      Color(0xFFD07BE0),
    ],
    light: [Color(0xFFFFD3EA), Color(0xFFF07FB8)],
    halo: [Color(0x99FF9AD0), Color(0x33F07FD0), Color(0x00F07FD0)],
    ground: [Color(0xFF5E3390), Color(0xFF2A2558)],
    hills: Color(0xFF4A2A7C),
  );
  static const rain = _Mood(
    sky: [
      Color(0xFF141F47),
      Color(0xFF21417C),
      Color(0xFF2F5F96),
      Color(0xFF84BCE4),
    ],
    light: [Color(0xFFF7FBFF), Color(0xFFB5DCF7)],
    halo: [Color(0x99BFE4FF), Color(0x339CD0F7), Color(0x009CD0F7)],
    ground: [Color(0xFF2F5F94), Color(0xFF1D2C5C)],
    hills: Color(0xFF274D82),
  );
  static const phone = _Mood(
    sky: [
      Color(0xFF111B40),
      Color(0xFF1B346A),
      Color(0xFF23568F),
      Color(0xFF5FBDE4),
    ],
    light: [Color(0xFFF2FCFF), Color(0xFF8ADDF7)],
    halo: [Color(0x997EDBF7), Color(0x335FC0EC), Color(0x005FC0EC)],
    ground: [Color(0xFF1E4A80), Color(0xFF182555)],
    hills: Color(0xFF1C3A70),
  );
  static const home = _Mood(
    sky: [
      Color(0xFF141F47),
      Color(0xFF223F70),
      Color(0xFF276480),
      Color(0xFF74C6BE),
    ],
    light: [Color(0xFFF3FFFC), Color(0xFFA9E8DC)],
    halo: [Color(0x99B6F2E8), Color(0x3386DCCF), Color(0x0086DCCF)],
    ground: [Color(0xFF276478), Color(0xFF1C2F57)],
    hills: Color(0xFF22566E),
  );
  static const yearly = _Mood(
    sky: [
      Color(0xFF141F47),
      Color(0xFF32327A),
      Color(0xFF5B55B4),
      Color(0xFFA8A3F0),
    ],
    light: [Color(0xFFF6F3FF), Color(0xFFC3BAFF)],
    halo: [Color(0x99D0C9FF), Color(0x33B0A6FA), Color(0x00B0A6FA)],
    ground: [Color(0xFF46419A), Color(0xFF252557)],
    hills: Color(0xFF3C3887),
  );
  static const general = _Mood(
    sky: [
      Color(0xFF141F47),
      Color(0xFF2D3472),
      Color(0xFF6853A8),
      Color(0xFFC193E0),
    ],
    light: [Color(0xFFFBF1FF), Color(0xFFDDB6F5)],
    halo: [Color(0x99E8C8FF), Color(0x33D0A2F2), Color(0x00D0A2F2)],
    ground: [Color(0xFF343A7A), Color(0xFF232A57)],
    hills: Color(0xFF3A3A80),
  );

  static _Mood of(GoalArt art) => switch (art) {
    GoalArt.trip => trip,
    GoalArt.gift => gift,
    GoalArt.rain => rain,
    GoalArt.phone => phone,
    GoalArt.home => home,
    GoalArt.yearly => yearly,
    GoalArt.general => general,
  };

  final List<Color> sky;
  final List<Color> light;
  final List<Color> halo;
  final List<Color> ground;
  final Color hills;
}

/// Around the name, below the bar with the clock.
const _stars = [
  (42.0, 16.0, 0.55),
  (80.0, 50.0, 0.4),
  (118.0, 4.0, 0.5),
  (170.0, 30.0, 0.4),
  (214.0, 12.0, 0.55),
  (316.0, 22.0, 0.5),
  (350.0, 56.0, 0.4),
  (24.0, 46.0, 0.4),
];

// The drawings below are 390 wide with the horizon at 276. What is at the left
// stays at the left on a wider screen, and the rest at the right.
const _width = 390.0;
const _horizon = 276.0;

final _hills = svgPath('M0 276c26-26 52-34 84-20 22-14 48-8 66 20z');
final _boat = svgPath(
  'M150 270l28 0-5 7h-17zM163 268v-23l13 19zM160 268v-17l-9 14z',
);
final _beach = svgPath('M390 344v-60c-36-3-66 18-84 60z');
final _besideBeach = Path.from(_beach)
  ..fillType = PathFillType.evenOdd
  ..addRect(const Rect.fromLTRB(0, 0, _width * 2, 400));
final _trunk = svgPath('M350 330c-4-62 0-108 12-146');
final _leaves = svgPath(
  'M364 172c-20-16-42-14-54 6 20-8 36-8 54-6z'
  'M364 172c-22-2-38 12-38 34 12-18 22-28 38-34z'
  'M364 172c-8-24-24-32-44-24 20 4 32 10 44 24z'
  'M364 172c0-22 10-36 32-38-14 10-24 20-32 38z'
  'M364 172c18-10 32-4 40 14-14-10-24-14-40-14z'
  'M364 172c12 6 18 18 14 36-4-16-8-26-14-36z',
);
final _houses = svgPath(
  'M0 276v-34h20v-16h24v24h14v-40h26v30h12v-14h22v22h16v-10h18v38z',
);
final _trees = svgPath(
  'M150 276a13 13 0 0 1 4-24 14 14 0 0 1 26 0 13 13 0 0 1 4 24z'
  'M190 276a8 8 0 0 1 3-15 9 9 0 0 1 17 0 8 8 0 0 1 3 15z',
);
final _cloud = svgPath(
  'M0 24a12 12 0 0 1 8-22 18 18 0 0 1 34-4 13 13 0 0 1 12 26z',
);

class _ScenePainter extends CustomPainter {
  const _ScenePainter({
    required this.art,
    required this.part,
    required this.clock,
    required this.mark,
    required this.isDarkPage,
    required this.isMirrored,
  });

  final GoalArt art;

  /// How far the light has climbed, from 0 to 1.
  final double part;

  /// How high the bar with the clock is.
  final double clock;

  /// Where the mark hangs. Null puts it a fixed way above the horizon, below
  /// large text.
  final double? mark;
  final bool isDarkPage;

  /// Texts start at the other side in some languages, and so does the empty
  /// side of the picture.
  final bool isMirrored;

  @override
  void paint(Canvas canvas, Size size) {
    final mood = _Mood.of(art);
    final horizon = size.height - _groundHeight;
    final x = size.width * GoalScene._across;
    final top = mark ?? horizon - 150;

    canvas.save();
    if (isMirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    if (isDarkPage) {
      canvas.clipRect(Offset.zero & size);
    } else {
      const corner = Radius.circular(Radii.hero);
      canvas.clipRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          bottomLeft: corner,
          bottomRight: corner,
        ),
      );
    }

    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width, horizon));
    _paintSky(canvas, mood, Size(size.width, horizon));
    _paintLight(
      canvas,
      mood,
      Offset(x, _lerp(horizon - 14, top, part)),
      top: top,
      horizon: horizon,
    );
    canvas
      ..restore()
      ..translate(0, horizon - _horizon);
    _paintLeft(canvas, mood);
    _paintGround(canvas, mood, size.width, x);
    canvas.translate(size.width - _width, 0);
    _paintRight(canvas);
    canvas.restore();
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  void _paintSky(Canvas canvas, _Mood mood, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          mood.sky,
          SceneColours.goaSkyStops,
        ),
    );
    for (final (x, y, strength) in _stars) {
      canvas.drawCircle(
        Offset(x / _width * size.width, clock + y),
        1.2,
        Paint()..color = Colors.white.withValues(alpha: strength),
      );
    }
  }

  /// The way up, the mark at its end, and the light where it is now.
  void _paintLight(
    Canvas canvas,
    _Mood mood,
    Offset light, {
    required double top,
    required double horizon,
  }) {
    const haloSize = 120.0;
    const radius = 30.0;
    final pale = mood.light.first;
    canvas
      ..drawCircle(
        light,
        haloSize,
        Paint()
          ..shader = ui.Gradient.radial(
            light,
            haloSize,
            mood.halo,
            SceneColours.sunHaloStops,
          ),
      )
      ..drawPoints(
        ui.PointMode.points,
        [for (var y = horizon - 2; y > top + 12; y -= 7) Offset(light.dx, y)],
        Paint()
          ..color = pale.withValues(alpha: 0.7)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      )
      ..drawCircle(
        Offset(light.dx, top),
        9,
        Paint()
          ..color = pale.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    if (art == GoalArt.gift) {
      // Here the light is a balloon.
      final knot = light + const Offset(0, radius);
      canvas
        ..drawPath(
          Path()
            ..moveTo(knot.dx, knot.dy - 3)
            ..relativeLineTo(6, 9)
            ..relativeLineTo(-12, 0)
            ..close(),
          Paint()..color = mood.light.last,
        )
        ..drawPath(
          Path()
            ..moveTo(knot.dx, knot.dy + 6)
            ..relativeCubicTo(8, 10, -8, 18, 0, 30),
          Paint()
            ..color = pale
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..strokeCap = StrokeCap.round,
        );
    }
    canvas.drawCircle(
      light,
      radius,
      Paint()
        ..shader = ui.Gradient.linear(
          light - const Offset(0, radius),
          light + const Offset(0, radius),
          mood.light,
        ),
    );
  }

  /// Far away, at the side with the texts.
  void _paintLeft(Canvas canvas, _Mood mood) {
    final hills = Paint()..color = mood.hills;
    canvas.drawPath(art == GoalArt.phone ? _houses : _hills, hills);
    switch (art) {
      case GoalArt.trip:
        // Its hull lies in front of the sea.
        break;
      case GoalArt.gift:
        _paintArt(canvas, paintGift, scale: 1, centre: 170, foot: 277);
      case GoalArt.rain:
        final cloud = Paint()..color = const Color(0x66D3E8FA);
        final drop = Paint()
          ..color = const Color(0x8CD8EEFF)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round;
        canvas
          ..save()
          ..translate(126, 226)
          ..drawPath(_cloud, cloud)
          ..restore();
        for (final (x, y) in const [
          (136.0, 257.0),
          (152.0, 260.0),
          (168.0, 257.0),
          (145.0, 267.0),
          (161.0, 268.0),
        ]) {
          canvas.drawLine(Offset(x, y), Offset(x - 3, y + 7), drop);
        }
      case GoalArt.home:
        canvas.drawPath(_trees, hills);
      case GoalArt.phone:
        final window = Paint()..color = const Color(0xB38ADDF7);
        for (final (x, y) in const [
          (8.0, 252.0),
          (28.0, 236.0),
          (35.0, 246.0),
          (64.0, 220.0),
          (73.0, 220.0),
          (64.0, 232.0),
          (73.0, 244.0),
          (103.0, 236.0),
          (110.0, 248.0),
          (140.0, 248.0),
        ]) {
          canvas.drawRect(Rect.fromLTWH(x, y, 4, 5), window);
        }
      case GoalArt.yearly || GoalArt.general:
        break;
    }
  }

  void _paintGround(Canvas canvas, _Mood mood, double width, double lightX) {
    final [near, deep] = mood.ground;
    final deepAt = _horizon + 56;
    // On a dark page the ground fades into the page. A transparent colour does
    // that without a layer.
    final colours = isDarkPage
        ? [
            near,
            Color.lerp(near, deep, (_fadeFrom - _horizon) / 56)!,
            deep.withValues(alpha: (_bottom - deepAt) / (_bottom - _fadeFrom)),
            SceneColours.seaEndDark.withValues(alpha: 0),
          ]
        : [near, deep, SceneColours.seaEndLight];
    canvas.drawRect(
      Rect.fromLTRB(0, _horizon, width, _bottom),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, _horizon),
          const Offset(0, _horizon + 70),
          colours,
          isDarkPage
              ? [0, (_fadeFrom - _horizon) / 70, 0.8, _groundHeight / 70]
              : [0, 0.8, 1],
        ),
    );
    if (art == GoalArt.trip || art == GoalArt.rain) {
      final shine = Color.lerp(mood.light.last, mood.light.first, 0.5)!;
      for (final (from, length, y, strength) in const [
        (-30.0, 60.0, 285.0, 0.9),
        (-18.0, 38.0, 294.0, 0.65),
        (-36.0, 52.0, 303.0, 0.4),
      ]) {
        final start = Offset(lightX + from, y);
        canvas.drawLine(
          start,
          start.translate(length, 0),
          _onGround(shine.withValues(alpha: strength))
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round,
        );
      }
      final wave = Color.lerp(mood.ground.first, Colors.white, 0.4)!;
      for (final (from, length, y) in const [
        (36.0, 36.0, 290.0),
        (112.0, 26.0, 298.0),
        (170.0, 22.0, 288.0),
      ]) {
        canvas.drawLine(
          Offset(from, y),
          Offset(from + length, y),
          _onGround(wave.withValues(alpha: 0.55))
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    if (art == GoalArt.trip) {
      canvas.drawPath(_boat, Paint()..color = SceneColours.boat);
    }
  }

  static const _bottom = _horizon + _groundHeight;

  /// 84 percent of the height in the design.
  static const _fadeFrom = 289.0;

  /// For what stands on the ground and fades with it.
  Paint _onGround(Color colour) => !isDarkPage
      ? (Paint()..color = colour)
      : (Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, _fadeFrom),
            const Offset(0, _bottom),
            [colour, colour.withValues(alpha: 0)],
          ));

  /// Close by: what the money is for.
  void _paintRight(Canvas canvas) {
    switch (art) {
      case GoalArt.trip:
        canvas
          ..drawPath(_beach, _onGround(SceneColours.palm))
          ..save()
          // Both let the page through, so where they overlap would be darker.
          ..clipPath(_besideBeach)
          ..drawPath(
            _trunk,
            _onGround(SceneColours.palm)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 8
              ..strokeCap = StrokeCap.round,
          )
          ..restore()
          ..save()
          ..translate(362, 184)
          ..scale(1.15)
          ..translate(-364, -172)
          ..drawPath(_leaves, Paint()..color = SceneColours.palm)
          ..restore();
      case GoalArt.gift:
        _paintArt(canvas, paintGift, scale: 3.2);
      case GoalArt.rain:
        _paintArt(canvas, paintUmbrella, scale: 3.6, middle: 23, foot: 296);
      case GoalArt.phone:
        _paintArt(canvas, paintPhone, scale: 3.8, foot: 294);
      case GoalArt.home:
        _paintArt(canvas, paintHouse, scale: 3.6);
      case GoalArt.yearly:
        _paintArt(canvas, paintCalendar, scale: 3.5, foot: 296);
      case GoalArt.general:
        _paintArt(
          canvas,
          paintPeak,
          scale: 3.4,
          middle: 23,
          base: 44,
          foot: _horizon,
        );
    }
  }

  /// A drawing of the small pictures, larger. [middle] and [base] are where it
  /// stands in the small one, [centre] and [foot] where that goes here.
  void _paintArt(
    Canvas canvas,
    void Function(Canvas) draw, {
    required double scale,
    double middle = 22,
    double base = 36,
    double centre = 336,
    double foot = 290,
  }) {
    canvas
      ..save()
      ..translate(centre - middle * scale, foot - base * scale)
      ..scale(scale);
    draw(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.art != art ||
      old.part != part ||
      old.clock != clock ||
      old.mark != mark ||
      old.isDarkPage != isDarkPage ||
      old.isMirrored != isMirrored;
}
