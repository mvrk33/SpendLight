import '../domain/look.dart';
import '../l10n/app_localizations.dart';

String readyColourName(Texts texts, String key) => switch (key) {
  'ink' => texts.colourInk,
  'teal' => texts.colourTeal,
  'sky' => texts.colourSky,
  'violet' => texts.colourViolet,
  'plum' => texts.colourPlum,
  'leaf' => texts.colourLeaf,
  'clay' => texts.colourClay,
  'lamplight' => texts.colourLamplight,
  'grey' => texts.colourGrey,
  'paper' => texts.colourPaper,
  'sage' => texts.colourSage,
  'lilac' => texts.colourLilac,
  _ => texts.colourRose,
};

/// Names a colour the way it looks on the screen, for people who cannot see it
/// or tell it apart.
String tintName(
  Texts texts,
  Tint tint, {
  required bool isDark,
  Map<String, Tint?> ready = const {},
}) {
  for (final MapEntry(:key, :value) in ready.entries) {
    if (value == tint) return readyColourName(texts, key);
  }
  if (tint.strength < 6) return texts.colourGrey;
  final name = switch (tint.hue) {
    // As dark as it has to be on a light page, yellow is brown or olive.
    >= 45 && < 90 when !isDark => texts.hueBrown,
    >= 90 && < 115 when !isDark => texts.hueOlive,
    < 15 || >= 335 => texts.huePink,
    < 45 => texts.hueRed,
    < 75 => texts.hueOrange,
    < 115 => texts.hueYellow,
    < 130 => texts.hueLime,
    < 160 => texts.hueGreen,
    < 210 => texts.hueTeal,
    < 245 => texts.hueSky,
    < 275 => texts.hueBlue,
    < 305 => texts.hueViolet,
    _ => texts.huePurple,
  };
  return tint.strength <= 35 ? texts.hueGreyish(name) : name;
}

/// The ready-made one that is chosen, or a name for the user's own.
String chosenColourName(
  Texts texts,
  Tint? tint,
  Map<String, Tint?> ready, {
  required bool isDark,
}) => tint == null
    ? readyColourName(texts, ready.keys.first)
    : tintName(texts, tint, isDark: isDark, ready: ready);
