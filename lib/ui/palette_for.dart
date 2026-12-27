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
        (against: palette.background, least: strong ? 7 : 4.5),
        (against: palette.surface, least: strong ? 7 : 4.5),
        (against: palette.line, least: 3),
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

/// The most colour a page can take before it stops being one.
const _dayPage = 0.030;
const _nightPage = 0.045;

/// Turns the choices of [look] into colours that can be read.
///
/// Neutral colours keep how light they are and only take on the hue. Marigold
/// never changes, and the other colours with a meaning keep their hue: they
/// are only made lighter or darker where they could not be read otherwise.
Palette paletteFor(Look look, PaletteBase base) {
  final original = base.palette;
  final tint = look.tint;
  final isStrong = look.strongText;
  if (!look.hasOwnColours && !isStrong) return original;

  // How much colour each neutral can take before it stops being one.
  final (background, surface, line, ink, muted) = switch (base) {
    PaletteBase.day => (_dayPage, 0.0, 0.045, 0.060, 0.060),
    PaletteBase.night => (_nightPage, 0.055, 0.065, 0.015, 0.045),
    PaletteBase.black => (0.0, 0.045, 0.060, 0.015, 0.045),
  };
  Color tinted(Color color, double most) => tint == null || most == 0
      ? color
      : fromOklch(
          toOklch(color).l,
          most * tint.strength / 100,
          tint.hue.toDouble(),
        );

  final neutral = original.withColours(
    background: tinted(original.background, background),
    surface: tinted(original.surface, surface),
    line: tinted(original.line, line),
  );
  Color kept(Color color, double least, {double onLine = 0}) {
    final floors = [
      (against: neutral.background, least: least),
      (against: neutral.surface, least: least),
      if (onLine > 0) (against: neutral.line, least: onLine),
    ];
    // Untouched colours keep their exact value.
    if (meets(color, floors)) return color;
    final (:l, :c, :h) = toOklch(color);
    return readable(l, (_) => c, h, floors, isDark: base.isDark) ?? neutral.ink;
  }

  final newInk = kept(tinted(original.ink, ink), 7, onLine: 7);
  return neutral.withColours(
    ink: newInk,
    muted: kept(
      tinted(original.muted, muted),
      // It is well above 7 in the dark already.
      !isStrong ? 4.5 : (base.isDark ? 9 : 7),
      onLine: 4.5,
    ),
    need: kept(original.need, isStrong ? 4.5 : 3),
    want: kept(original.want, isStrong ? 4.5 : 3),
    saving: kept(original.saving, isStrong ? 4.5 : 3),
    over: kept(original.over, isStrong ? 7 : 4.5),
    accent: look.accent == null
        ? newInk
        : _accent(nearestFree(look.accent!), base, neutral, strong: isStrong),
  );
}

/// Ready-made accents. Null is the ink of the text.
const readyAccents = <String, Tint?>{
  'ink': null,
  'teal': Tint(205, 85),
  'sky': Tint(235, 95),
  'violet': Tint(290, 75),
  'plum': Tint(318, 75),
  'leaf': Tint(135, 80),
  'clay': Tint(40, 35),
};

/// Ready-made backgrounds. Null is the one the app was drawn with.
const readyTints = <String, Tint?>{
  'lamplight': null,
  'grey': Tint(0, 0),
  'paper': Tint(85, 40),
  'sage': Tint(150, 40),
  'lilac': Tint(300, 45),
  'rose': Tint(10, 40),
};
