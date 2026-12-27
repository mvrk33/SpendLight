import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'goal_art.dart';
import 'goal_picture.dart';
import 'hero_page.dart';
import 'lamp_colours.dart';
import 'large_text.dart';
import 'money_format.dart';
import 'palette.dart';
import 'svg_path.dart';
import 'text_styles.dart';

/// The page of a goal. Its hero is a painted evening in which a light climbs
/// towards its mark as money is set aside.
///
/// The picture says nothing the texts do not say, so screen readers skip it.
class GoalPage extends StatefulWidget {
  const GoalPage({
    required this.title,
    required this.art,
    required this.saved,
    required this.target,
    required this.format,
    required this.amounts,
    required this.slivers,
    this.actions = const [],
    this.card,
    this.footer,
    super.key,
  });

  /// The name of the goal.
  final String title;
  final GoalArt art;
  final int saved;
  final int target;
  final MoneyFormat format;

  /// What is in the goal, in words. It stays on the side where the picture is
  /// empty, or above the whole picture when the text is large.
  final Widget amounts;
  final List<Widget> actions;

  /// Lies over the end of the picture, with how much the goal gets each month.
  final Widget? card;

  /// What is below the card.
  final List<Widget> slivers;

  /// The buttons that stay at the bottom.
  final Widget? footer;

  @override
  State<GoalPage> createState() => _GoalPageState();
}

class _GoalPageState extends State<GoalPage>
    with SingleTickerProviderStateMixin {
  /// How far the light has climbed, from 0 to 1.
  late final _part = AnimationController(vsync: this, value: _wanted);

  double get _wanted => goalPart(widget.saved, widget.target, widget.format);

  @override
  void didUpdateWidget(GoalPage old) {
    super.didUpdateWidget(old);
    if (_wanted == goalPart(old.saved, old.target, old.format)) return;
    // Showing hidden amounts again must not look like money being set aside.
    if (MediaQuery.disableAnimationsOf(context) ||
        widget.format.isHidden != old.format.isHidden) {
      _part.value = _wanted;
    } else {
      _part.animateTo(
        _wanted,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _part.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLarge = hasLargeText(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        // The page keeps its texts in the middle on a tablet, while the picture
        // fills it.
        final side = math.max((width - HeroPage.widest) / 2, 0.0);
        return HeroPage(
          title: widget.title,
          actions: widget.actions,
          scene: _GoalScene(
            art: widget.art,
            part: _part,
            hasMark: !isLarge,
            isDarkPage: Palette.of(context).isDark,
            isMirrored: Directionality.of(context) == TextDirection.rtl,
          ),
          overlapping: widget.card,
          overlap: _covered,
          cardGap: 0,
          space: _covered,
          footer: widget.footer,
          slivers: widget.slivers,
          hero: Stack(
            children: [
              if (!isLarge && !widget.format.isHidden)
                AnimatedBuilder(
                  animation: _part,
                  builder: (context, _) => _MarkLabel(
                    text: widget.format(widget.target),
                    // Steps aside when the light arrives.
                    start:
                        width * _across -
                        side +
                        16 +
                        24 * ((_part.value - 0.6) / 0.25).clamp(0, 1),
                  ),
                ),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: double.infinity,
                  minHeight: 210,
                ),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    22,
                    14,
                    isLarge ? 22 : width * (1 - _across) - side + 50,
                    // Large text leaves the light its whole way below it.
                    isLarge ? 232 : 100,
                  ),
                  child: widget.amounts,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// How far across the light climbs.
const _across = 0.6615;

/// How much of the picture the card covers.
const _covered = 38.0;

/// Where the mark hangs, below the row with the title.
const _markTop = 16.0;

/// From the horizon to the bottom.
const _groundHeight = 68.0;

class _MarkLabel extends StatelessWidget {
  const _MarkLabel({required this.text, required this.start});

  final String text;
  final double start;

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    top: _markTop - 16,
    height: 32,
    start: start,
    end: 8,
    child: ExcludeSemantics(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          maxLines: 1,
          style: TextStyles.of(context).blockMoney
              .copyWith(color: Colors.white),
        ),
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

/// Around the name: how far across a phone, how far below the clock, and how
/// bright.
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

class _GoalScene extends HeroScene {
  const _GoalScene({
    required this.art,
    required this.part,
    required this.hasMark,
    required this.isDarkPage,
    required this.isMirrored,
  });

  final GoalArt art;

  /// How far the light has climbed, from 0 to 1.
  final Animation<double> part;

  /// Whether the mark hangs beside the amounts. Otherwise it is a fixed way
  /// above the horizon, below large text.
  final bool hasMark;
  final bool isDarkPage;

  /// Texts start at the other side in some languages, and so does the empty
  /// side of the picture.
  final bool isMirrored;

  @override
  Listenable get repaint => part;

  @override
  void paint(Canvas canvas, Size size, double top) {
    final mood = _Mood.of(art);
    final horizon = size.height - _groundHeight;
    final x = size.width * _across;
    final mark = hasMark ? top + _markTop : horizon - 150;

    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    if (isMirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    canvas
      ..save()
      ..clipRect(Rect.fromLTWH(0, 0, size.width, horizon));
    _paintSky(canvas, mood, Size(size.width, horizon), top);
    _paintLight(
      canvas,
      mood,
      Offset(x, _lerp(horizon - 14, mark, part.value)),
      top: mark,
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

  void _paintSky(Canvas canvas, _Mood mood, Size size, double top) {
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
        Offset(x / _width * size.width, top - 52 + y),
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
}
