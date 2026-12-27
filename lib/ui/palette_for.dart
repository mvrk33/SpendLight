import 'dart:math' as math;
import 'dart:ui' show Color;

import '../domain/look.dart';
import 'colour_math.dart';
import 'palette.dart';

/// The three palettes the app was drawn with. Everything else starts there.
enum PaletteBase {
  day(Palette.day),
  night(Palette.night),
  black(Palette.black);

  const PaletteBase(this.palette);

  final Palette palette;

  bool get isDark => this != day;

  /// How light accents are. The same for all, so that all can be read alike.
  double get _accentLightness => isDark ? 0.76 : 0.48;
}

/// A colour that means something and must not be imitated.
enum Meaning { available, over }

/// What text lies on: the whole page, sheets and every kind of card.
List<Color> _papers(Palette p) => [
  p.background,
  p.page.first,
  p.page.last,
  p.surface,
  p.card,
  p.litCard,
];

/// Where text lies as well, but where nothing has to be stronger than usual:
/// the brightest corner of a hero, the bar and fields.
List<Color> _otherPapers(Palette p) => [
  Color.alphaBlend(p.sky, p.page.first),
  p.bar,
  Color.alphaBlend(p.field, p.card),
  Color.alphaBlend(p.field, p.surface),
];

Color _accent(
  Tint accent,
  PaletteBase base,
  Palette palette, {
  bool strong = false,
}) =>
    readable(
      base._accentLightness,
      (l) => maxChroma(l, accent.hue.toDouble()) * accent.strength / 100,
      accent.hue.toDouble(),
      [
        for (final paper in _papers(palette))
          (against: paper, least: strong ? 7 : 4.5),
        for (final paper in _otherPapers(palette)) (against: paper, least: 4.5),
        (against: palette.tonal, least: 3),
      ],
      isDark: base.isDark,
    ) ??
    palette.ink;

/// The accent as it comes out on the usual background.
Color accentFor(Tint accent, PaletteBase base) =>
    _accent(accent, base, base.palette);

/// What an accent could be mistaken for, in light or dark.
Meaning? clashOf(Tint accent) {
  for (final base in PaletteBase.values) {
    final color = accentFor(accent, base);
    if (colourDistance(color, base.palette.light) < 0.10) {
      return Meaning.available;
    }
    if (colourDistance(color, base.palette.over) < 0.08) return Meaning.over;
  }
  return null;
}

/// [accent] itself, or the nearest hue that cannot be mistaken.
Tint nearestFree(Tint accent) {
  for (var step = 0; step <= 180; step++) {
    for (final hue in {accent.hue + step, accent.hue - step}) {
      final tint = Tint(hue % 360, accent.strength);
      if (clashOf(tint) == null) return tint;
    }
  }
  return accent;
}

/// The hue and strength of any colour. How light it is does not count.
Tint tintOf(Color color) {
  final (:l, :c, :h) = toOklch(color);
  final hue = h.round() % 360;
  final most = maxChroma(l < 0.62 ? 0.48 : 0.76, hue.toDouble());
  return Tint(hue, c < 0.004 ? 0 : (100 * c / most).round().clamp(0, 100));
}

/// The same for a page. Pages take very little colour, so what is a strong one
/// for them would be next to nothing for a button.
Tint backgroundTintOf(Color color) {
  final (:l, :c, :h) = toOklch(color);
  final most = l < 0.62 ? _nightPage : _dayPage;
  return Tint(
    h.round() % 360,
    c < 0.002 ? 0 : (100 * c / most).round().clamp(0, 100),
  );
}

/// The most colour a page can take before it stops being one. In the dark this
/// is as much as the usual ink blue has, in the light three times as much.
const _dayPage = 0.030;
const _nightPage = 0.048;

/// Turns the choices of [look] into colours that can be read.
///
/// An own background gives its hue to every neutral colour: pages, cards, the
/// bar, lines and text, and also the hero, so that the app stays one room. All
/// of them keep how light they are. White cards stay white.
///
/// An own accent is for what can be pressed or is chosen: main buttons, links,
/// checks, switches and the cursor.
///
/// Gold never changes. The other colours with a meaning keep their hue: they are
/// only made lighter or darker where they could not be read otherwise.
Palette paletteFor(Look look, PaletteBase base) {
  final original = base.palette;
  final tint = look.tint;
  final isStrong = look.strongText;
  if (!look.hasOwnColours && !isStrong) return original;

  // Full strength is as much colour as the original has. The light theme has
  // so little of it that its surfaces can take more.
  Color tinted(Color color, {bool isPage = false}) {
    if (tint == null) return color;
    final (:l, :c, h: _) = toOklch(color);
    final isPale = isPage && !base.isDark && color.a == 1;
    final most = isPale ? math.min(c * 3, 0.045) : c;
    return fromOklch(
      l,
      most * tint.strength / 100,
      tint.hue.toDouble(),
    ).withValues(alpha: color.a);
  }

  Color paper(Color color) => tinted(color, isPage: true);

  final room = original.copyWith(
    page: [for (final color in original.page) paper(color)],
    background: paper(original.background),
    sky: paper(original.sky),
    surface: paper(original.surface),
    card: paper(original.card),
    cardEnd: paper(original.cardEnd),
    litCard: paper(original.litCard),
    litCardEnd: paper(original.litCardEnd),
    bar: paper(original.bar),
    barEnd: paper(original.barEnd),
    tonal: paper(original.tonal),
    field: paper(original.field),
    keyFill: paper(original.keyFill),
    moreBlock: paper(original.moreBlock),
    edge: tinted(original.edge),
    edgeEnd: tinted(original.edgeEnd),
    line: tinted(original.line),
    track: tinted(original.track),
  );

  /// Untouched colours keep their exact value where they can be read.
  Color kept(Color color, double least, {List<Floor> also = const []}) {
    final floors = [
      for (final paper in _papers(room)) (against: paper, least: least),
      ...also,
    ];
    if (meets(color, floors)) return color;
    final (:l, :c, :h) = toOklch(color);
    return readable(l, (_) => c, h, floors, isDark: base.isDark) ??
        original.ink;
  }

  final others = [
    for (final paper in _otherPapers(room)) (against: paper, least: 4.5),
  ];
  final text = isStrong ? 7.0 : 4.5;
  final shape = isStrong ? 4.5 : 3.0;
  // It is well above 7 already, so stronger is measured from there.
  final soft = isStrong
      ? contrast(original.muted, original.litCard) * 1.1
      : text;

  final accent = look.accent == null
      ? null
      : _accent(nearestFree(look.accent!), base, room, strong: isStrong);
  final onAccent = tinted(original.onAccent);

  return room.copyWith(
    ink: kept(
      tinted(original.ink),
      7,
      also: [...others, (against: room.tonal, least: 7)],
    ),
    muted: kept(tinted(original.muted), soft, also: others),
    quiet: kept(tinted(original.quiet), text),
    need: kept(original.need, shape),
    want: kept(original.want, shape),
    saving: kept(original.saving, shape),
    needInk: kept(original.needInk, text),
    wantInk: kept(original.wantInk, text),
    savingInk: kept(original.savingInk, text),
    // A button, so only its text has to be read.
    setAside: isStrong ? kept(original.setAside, text) : null,
    over: kept(original.over, text),
    link: accent ?? kept(original.link, text, also: others),
    accent: accent ?? tinted(original.accent),
    onAccent: onAccent,
    check: accent,
    onCheck: accent == null ? null : onAccent,
    chosen: accent ?? tinted(original.chosen),
    onChosen: accent == null ? tinted(original.onChosen) : onAccent,
    hero: base.isDark ? null : paletteFor(look, PaletteBase.night),
  );
}

/// Ready-made accents. Null is ink for buttons and blue for links.
const readyAccents = <String, Tint?>{
  'ink': null,
  'teal': Tint(205, 85),
  'sky': Tint(235, 95),
  'violet': Tint(290, 75),
  'plum': Tint(318, 75),
  'leaf': Tint(135, 80),
  'slate': Tint(250, 25),
};

/// Ready-made backgrounds. Null is the one the app was drawn with.
const readyTints = <String, Tint?>{
  'lamplight': null,
  'grey': Tint(0, 0),
  'sea': Tint(205, 45),
  'sage': Tint(150, 40),
  'lilac': Tint(300, 45),
  'rose': Tint(10, 40),
};
