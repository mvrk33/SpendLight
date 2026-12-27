/// How the user wants the app to look. Only choices: `paletteFor` turns them
/// into colours that can be read.
library;

enum LookMode { system, light, dark }

/// A colour without its lightness, which decides whether it can be read and is
/// therefore never a choice.
final class Tint {
  const Tint(this.hue, this.strength)
    : assert(hue >= 0 && hue < 360),
      assert(strength >= 0 && strength <= 100);

  static Tint? fromStored(Object? stored) => switch (stored) {
    {'hue': final int hue, 'strength': final int strength}
        when hue >= 0 && hue < 360 && strength >= 0 && strength <= 100 =>
      Tint(hue, strength),
    _ => null,
  };

  /// Around the colour circle.
  final int hue;

  /// Percent of the most colour that a screen can show.
  final int strength;

  Map<String, Object?> toStored() => {'hue': hue, 'strength': strength};

  @override
  bool operator ==(Object other) =>
      other is Tint && other.hue == hue && other.strength == strength;

  @override
  int get hashCode => Object.hash(hue, strength);
}

final class Look {
  const Look({
    this.mode = LookMode.system,
    this.trueBlack = false,
    this.accent,
    this.tint,
    this.strongText = false,
  });

  /// Reads what [toStored] wrote. Anything unclear becomes the default on its
  /// own, because a damaged backup must not stop the app from starting.
  factory Look.fromStored(Object? stored) => stored is! Map
      ? const Look()
      : Look(
          mode: LookMode.values.asNameMap()[stored['mode']] ?? LookMode.system,
          trueBlack: stored['black'] == true,
          accent: Tint.fromStored(stored['accent']),
          tint: Tint.fromStored(stored['tint']),
          strongText: stored['strong'] == true,
        );

  /// Before colours could be chosen there was one word.
  factory Look.fromOldTheme(Object? theme) => switch (theme) {
    'light' => const Look(mode: LookMode.light),
    'dark' => const Look(mode: LookMode.dark),
    'black' => const Look(mode: LookMode.dark, trueBlack: true),
    _ => const Look(),
  };

  final LookMode mode;

  /// In the dark, a background without any light.
  final bool trueBlack;

  /// For what can be pressed or is chosen. Null is ink
  /// for buttons and blue for links.
  final Tint? accent;

  /// For pages, cards, lines and the hero. Null is the usual cool one.
  final Tint? tint;
  final bool strongText;

  bool get hasOwnColours => accent != null || tint != null;

  Map<String, Object?> toStored() => {
    'mode': mode.name,
    'black': trueBlack,
    'accent': accent?.toStored(),
    'tint': tint?.toStored(),
    'strong': strongText,
  };

  Look change({LookMode? mode, bool? trueBlack, bool? strongText}) => Look(
    mode: mode ?? this.mode,
    trueBlack: trueBlack ?? this.trueBlack,
    accent: accent,
    tint: tint,
    strongText: strongText ?? this.strongText,
  );

  Look withAccent(Tint? accent) => Look(
    mode: mode,
    trueBlack: trueBlack,
    accent: accent,
    tint: tint,
    strongText: strongText,
  );

  Look withTint(Tint? tint) => Look(
    mode: mode,
    trueBlack: trueBlack,
    accent: accent,
    tint: tint,
    strongText: strongText,
  );

  @override
  bool operator ==(Object other) =>
      other is Look &&
      other.mode == mode &&
      other.trueBlack == trueBlack &&
      other.accent == accent &&
      other.tint == tint &&
      other.strongText == strongText;

  @override
  int get hashCode => Object.hash(mode, trueBlack, accent, tint, strongText);
}
