import 'package:material_ui/material_ui.dart';

/// The Lamplight colours: cool, inky surfaces and one warm light.
///
/// [light] only ever marks money that is available. Never use it as decoration,
/// for text, or without an outline on a pale background.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.line,
    required this.light,
    required this.need,
    required this.want,
    required this.saving,
    required this.over,
    Color? accent,
  }) : accent = accent ?? ink;

  static const day = Palette(
    brightness: Brightness.light,
    background: Color(0xFFEEF2F6),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF12203A),
    muted: Color(0xFF52607A),
    line: Color(0xFFD3DBE5),
    light: Color(0xFFFFB51F),
    need: Color(0xFF2B5FD9),
    want: Color(0xFFB4501A),
    saving: Color(0xFF008062),
    over: Color(0xFFA8154F),
  );

  static const night = Palette(
    brightness: Brightness.dark,
    background: Color(0xFF0C1422),
    surface: Color(0xFF182234),
    ink: Color(0xFFF1F4F9),
    muted: Color(0xFF9DABC0),
    line: Color(0xFF2A3750),
    light: Color(0xFFFFC247),
    need: Color(0xFF6F99F2),
    want: Color(0xFFD98650),
    saving: Color(0xFF27B39C),
    over: Color(0xFFFF8FB8),
  );

  static const black = Palette(
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF0E141F),
    ink: Color(0xFFF1F4F9),
    muted: Color(0xFF9DABC0),
    line: Color(0xFF232E42),
    light: Color(0xFFFFC247),
    need: Color(0xFF6F99F2),
    want: Color(0xFFD98650),
    saving: Color(0xFF27B39C),
    over: Color(0xFFFF8FB8),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>()!;

  final Brightness brightness;
  final Color background;
  final Color surface;

  /// Main text and the solid part of the Beam.
  final Color ink;
  final Color muted;
  final Color line;
  final Color light;
  final Color need;
  final Color want;
  final Color saving;
  final Color over;

  /// What can be pressed, or is chosen. Never money, totals or data, and never
  /// the only difference from [muted]: the two are equally light.
  final Color accent;

  Palette withColours({
    Color? background,
    Color? surface,
    Color? ink,
    Color? muted,
    Color? line,
    Color? need,
    Color? want,
    Color? saving,
    Color? over,
    Color? accent,
  }) => Palette(
    brightness: brightness,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    light: light,
    need: need ?? this.need,
    want: want ?? this.want,
    saving: saving ?? this.saving,
    over: over ?? this.over,
    accent: accent ?? this.accent,
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
