import 'dart:math' as math;
import 'dart:ui' show Color;

import '../domain/look.dart';
import 'colour_math.dart';
import 'palette.dart';

/// The palettes the app was drawn with. Everything else starts there.
enum PaletteBase {
  day(Palette.day),
  night(Palette.night),
  black(Palette.black),

  /// Only at the top of the pages, and never a background to choose.
  header(Palette.header);

  static const pages = [day, night, black];

  const PaletteBase(this.palette);

  final Palette palette;

  bool get isDark => this != day;

  /// How light accents are. The same for all, so that all can be read alike.
  double get _accentLightness => isDark ? 0.76 : 0.48;
}

/// A colour that means something and must not be imitated.
enum Meaning { available, over }

/// What text lies on: the whole page, sheets and every kind of card.
List<Color> _papers(Palette p) => [p.background, p.surface, p.card];

/// Where text lies as well, but where nothing has to be stronger than usual:
/// the brightest corner of a hero, the bar and fields.
List<Color> _otherPapers(Palette p) => [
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
  for (final base in PaletteBase.pages) {
    final color = accentFor(accent, base);
    if (colourDistance(color, base.palette.light) < 0.11) {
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
  // The header follows an own accent as well, or both would be there at once.
  final isHeader = base == PaletteBase.header;
  final tint = look.tint ?? (isHeader ? look.accent : null);
  final isStrong = look.strongText;
  if (!look.hasOwnColours && !isStrong) return original;

  // Full strength is as much colour as a page can take. White cards stay white,
  // and black stays black.
  Color tinted(Color color, {bool isPage = false}) {
    if (tint == null) return color;
    final (:l, :c, h: _) = toOklch(color);
    final isPlain = isPage && !isHeader && color.a == 1 && c > 0.001;
    final most = isPlain
        ? math.max(c, base.isDark ? _nightPage * 0.6 : _dayPage)
        : c;
    return fromOklch(
      l,
      most * tint.strength / 100,
      tint.hue.toDouble(),
    ).withValues(alpha: color.a);
  }

  /// Another hue can be as light as this one and still leave white text less
  /// clear, and stronger text needs a darker header.
  Color paper(Color color) {
    final tinting = tinted(color, isPage: true);
    if (!isHeader || color.a < 1) return tinting;
    var (:l, :c, :h) = toOklch(tinting);
    final least = isStrong ? 10.5 : 7.1;
    var dark = tinting;
    while (l > 0 && contrast(original.ink, dark) < least) {
      l -= 0.01;
      dark = fromOklch(l, math.min(c, maxChroma(l, h)), h);
    }
    return dark;
  }

  final room = original.copyWith(
    background: paper(original.background),
    surface: paper(original.surface),
    card: paper(original.card),
    bar: paper(original.bar),
    tonal: paper(original.tonal),
    field: paper(original.field),
    keyFill: paper(original.keyFill),
    moreBlock: paper(original.moreBlock),
    edge: tinted(original.edge),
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
  final soft = isStrong ? contrast(original.muted, original.card) * 1.1 : text;

  // Strong text also has to be read on a button, and the page has to show the
  // button. In the dark only a light one with dark text can do both.
  final accent = isHeader
      ? null
      : look.accent != null
      ? _accent(nearestFree(look.accent!), base, room, strong: isStrong)
      : isStrong
      ? kept(base.isDark ? original.link : original.accent, text)
      : null;
  // On white buttons it has to be as dark as the header itself.
  final onAccent = isHeader
      ? paper(original.onAccent)
      : accent != null && contrast(accent, original.onAccent) < text
      ? base.palette.isDark
            ? Palette.night.background
            : original.ink
      : tinted(original.onAccent);

  final header = isHeader ? null : paletteFor(look, PaletteBase.header);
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
    setAside: isStrong && !isHeader ? const Color(0xFF0A6043) : null,
    over: kept(original.over, text),
    link: accent ?? kept(original.link, text, also: others),
    accent: accent ?? tinted(original.accent),
    onAccent: onAccent,
    check: accent,
    onCheck: accent == null ? null : onAccent,
    chosen: accent ?? tinted(original.chosen),
    onChosen: accent == null && !isHeader
        ? tinted(original.onChosen)
        : onAccent,
    hero: base == PaletteBase.black ? null : header,
    coloured: header,
  );
}

/// Ready-made accents. Null is the blue the app was drawn with.
const readyAccents = <String, Tint?>{
  'ink': null,
  'teal': Tint(205, 85),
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
