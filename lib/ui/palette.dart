import 'package:material_ui/material_ui.dart';

/// The colours of the app: a blue header, and white cards on light grey below it.
/// All of them are flat. Nothing glows, fades or casts a shadow.
///
/// Every page starts with a hero, and the hero is blue in both themes. Whatever
/// is drawn inside it takes its colours from [hero], or stands in `HeroColours`.
///
/// Colours that never change, such as the gold of the lamp, are in
/// `lamp_colours.dart`. How these become cards and pages is in `surfaces.dart`.
///
/// Gold only ever marks money that is available. No surface or text is cream,
/// beige, peach or brown unless the user has chosen such a background.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.card,
    required this.edge,
    required this.bar,
    required this.tonal,
    required this.field,
    required this.keyFill,
    required this.ink,
    required this.muted,
    required this.quiet,
    required this.line,
    required this.track,
    required this.need,
    required this.want,
    required this.saving,
    required this.needInk,
    required this.wantInk,
    required this.savingInk,
    required this.needTile,
    required this.wantTile,
    required this.savingTile,
    required this.savingStep,
    required this.accent,
    required this.onAccent,
    required this.link,
    required this.check,
    required this.onCheck,
    required this.chosen,
    required this.onChosen,
    required this.setAside,
    required this.onSetAside,
    required this.fixed,
    required this.secondBlock,
    required this.middleBlock,
    required this.moreBlock,
    required this.over,
    this.light = const Color(0xFFFFB51F),
    this._hero,
  });

  static const day = Palette(
    brightness: Brightness.light,
    background: Color(0xFFF3F5F8),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    edge: Color(0xFFDFE3E8),
    bar: Color(0xFFFFFFFF),
    tonal: Color(0xFFDCEAF4),
    field: Color(0x140A5C8F),
    keyFill: Color(0x000A5C8F),
    ink: Color(0xFF17191D),
    muted: Color(0xFF454A53),
    quiet: Color(0xFF5A5F69),
    line: Color(0x1F17191D),
    track: Color(0x1A17191D),
    need: Color(0xFF1F78B4),
    want: Color(0xFFB03A8C),
    saving: Color(0xFF17804C),
    needInk: Color(0xFF0A5C8F),
    wantInk: Color(0xFF9A2C76),
    savingInk: Color(0xFF116B3E),
    needTile: Color(0xFFDCEAF4),
    wantTile: Color(0xFFF6E2EF),
    savingTile: Color(0xFFDAEFE3),
    savingStep: Color(0xFFBCDFCB),
    accent: Color(0xFF0A5C8F),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFF0A5C8F),
    check: Color(0xFF0A5C8F),
    onCheck: Color(0xFFFFFFFF),
    chosen: Color(0xFF0A5C8F),
    onChosen: Color(0xFFFFFFFF),
    setAside: Color(0xFF116B3E),
    onSetAside: Color(0xFFFFFFFF),
    fixed: Color(0xFF5B6B7C),
    secondBlock: Color(0xFFBFDBEC),
    middleBlock: Color(0xFFDCEAF4),
    moreBlock: Color(0xFFE6E9ED),
    over: Color(0xFFB02A1C),
    hero: header,
  );

  static const night = Palette(
    brightness: Brightness.dark,
    background: Color(0xFF121315),
    surface: Color(0xFF1A1B1F),
    card: Color(0xFF1D1F23),
    edge: Color(0xFF33363C),
    bar: Color(0xFF17181B),
    tonal: Color(0xFF2A3843),
    field: Color(0x1AFFFFFF),
    keyFill: Color(0x00FFFFFF),
    ink: Color(0xFFF1F2F4),
    muted: Color(0xFFB0B4BC),
    quiet: Color(0xFF979CA6),
    line: Color(0x24FFFFFF),
    track: Color(0x24FFFFFF),
    need: Color(0xFF4E9ED1),
    want: Color(0xFFD26CB0),
    saving: Color(0xFF3BAA74),
    needInk: Color(0xFF85C8F0),
    wantInk: Color(0xFFF0A0D6),
    savingInk: Color(0xFF74D6A3),
    needTile: Color(0xFF1E3646),
    wantTile: Color(0xFF412539),
    savingTile: Color(0xFF1A3A2A),
    savingStep: Color(0xFF225A3E),
    accent: Color(0xFF6FC0EE),
    onAccent: Color(0xFF021A29),
    link: Color(0xFF85C8F0),
    check: Color(0xFF6FC0EE),
    onCheck: Color(0xFF021A29),
    chosen: Color(0xFF6FC0EE),
    onChosen: Color(0xFF021A29),
    setAside: Color(0xFF74D6A3),
    onSetAside: Color(0xFF04231B),
    fixed: Color(0xFF8796A6),
    secondBlock: Color(0xFF29485C),
    middleBlock: Color(0xFF1F3341),
    moreBlock: Color(0xFF2B2E33),
    over: Color(0xFFFF9C8C),
    hero: header,
  );

  /// No light at all behind the page, and not above it either.
  static const black = Palette(
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF111214),
    card: Color(0xFF141518),
    edge: Color(0xFF2C2F34),
    bar: Color(0xFF0C0D0E),
    tonal: Color(0xFF2A3843),
    field: Color(0x1AFFFFFF),
    keyFill: Color(0x00FFFFFF),
    ink: Color(0xFFF1F2F4),
    muted: Color(0xFFB0B4BC),
    quiet: Color(0xFF979CA6),
    line: Color(0x24FFFFFF),
    track: Color(0x24FFFFFF),
    need: Color(0xFF4E9ED1),
    want: Color(0xFFD26CB0),
    saving: Color(0xFF3BAA74),
    needInk: Color(0xFF85C8F0),
    wantInk: Color(0xFFF0A0D6),
    savingInk: Color(0xFF74D6A3),
    needTile: Color(0xFF1E3646),
    wantTile: Color(0xFF412539),
    savingTile: Color(0xFF1A3A2A),
    savingStep: Color(0xFF225A3E),
    accent: Color(0xFF6FC0EE),
    onAccent: Color(0xFF021A29),
    link: Color(0xFF85C8F0),
    check: Color(0xFF6FC0EE),
    onCheck: Color(0xFF021A29),
    chosen: Color(0xFF6FC0EE),
    onChosen: Color(0xFF021A29),
    setAside: Color(0xFF74D6A3),
    onSetAside: Color(0xFF04231B),
    fixed: Color(0xFF8796A6),
    secondBlock: Color(0xFF29485C),
    middleBlock: Color(0xFF1F3341),
    moreBlock: Color(0xFF2B2E33),
    over: Color(0xFFFF9C8C),
  );

  /// The blue at the top of every page, and what stands on it.
  static const header = Palette(
    brightness: Brightness.dark,
    background: Color(0xFF0A5C8F),
    surface: Color(0xFF0A5380),
    card: Color(0xFF084E79),
    edge: Color(0x40FFFFFF),
    bar: Color(0xFF083F62),
    tonal: Color(0xFF08486F),
    field: Color(0x40042B45),
    keyFill: Color(0x00FFFFFF),
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFFD6E7F2),
    quiet: Color(0xFFC2DAE9),
    line: Color(0x40FFFFFF),
    track: Color(0x38FFFFFF),
    need: Color(0xFFA9D6F2),
    want: Color(0xFFF5B0DD),
    saving: Color(0xFF7FE0AE),
    needInk: Color(0xFFFFFFFF),
    wantInk: Color(0xFFFFD3EE),
    savingInk: Color(0xFFB9F2D3),
    needTile: Color(0xFF1E3646),
    wantTile: Color(0xFF412539),
    savingTile: Color(0xFF1A3A2A),
    savingStep: Color(0xFF225A3E),
    accent: Color(0xFFFFFFFF),
    onAccent: Color(0xFF0A4C78),
    link: Color(0xFFFFFFFF),
    check: Color(0xFFFFFFFF),
    onCheck: Color(0xFF0A4C78),
    chosen: Color(0xFFFFFFFF),
    onChosen: Color(0xFF0A4C78),
    setAside: Color(0xFFFFFFFF),
    onSetAside: Color(0xFF0A4C78),
    fixed: Color(0xFF06304C),
    secondBlock: Color(0xFF1B6D9F),
    middleBlock: Color(0xFF13659A),
    moreBlock: Color(0xFF1B6794),
    over: Color(0xFFFFD2CB),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>()!;

  final Brightness brightness;

  /// The page in one colour: behind plain pages, and for text and holes that
  /// must look like the page.
  final Color background;

  /// Sheets, dialogs and menus.
  final Color surface;

  /// The top and the bottom of a card.
  /// Cards, and round tiles behind icons.
  final Color card;

  /// The thin edge of a card.
  /// The thin edge of a card where light falls on it, and everywhere else.
  final Color edge;

  /// The top and the bottom of the bar with the tabs.
  final Color bar;

  /// Small buttons, and the tab that is open. Its text is [ink].
  final Color tonal;

  /// Fields, neutral icon tiles, and buttons that cannot be pressed. See-through
  /// like [keyFill], so both suit every surface.
  final Color field;
  final Color keyFill;

  /// Main text.
  final Color ink;

  /// Second lines, labels and hints.
  final Color muted;

  /// Handles, arrows, outlines, and text of what is switched off.
  final Color quiet;

  /// Thin lines inside cards. See-through, so it suits every surface.
  final Color line;

  /// The empty part of a bar or ring.
  final Color track;

  /// Shapes in charts, bars and rings. Too pale for text.
  final Color need;
  final Color want;
  final Color saving;

  /// The same three for text and icons.
  final Color needInk;
  final Color wantInk;
  final Color savingInk;

  /// And behind such an icon.
  final Color needTile;
  final Color wantTile;
  final Color savingTile;

  /// What a goal will hold in the coming months.
  final Color savingStep;

  /// The main button of a page. Never money, totals or data.
  final Color accent;
  final Color onAccent;

  /// Text and icons that can be pressed, outlines of chips, and the cursor.
  final Color link;

  /// Checks and switches that are on.
  final Color check;
  final Color onCheck;

  /// The one that is chosen of a few, such as the day.
  final Color chosen;
  final Color onChosen;

  /// The button that puts money away for goals.
  final Color setAside;
  final Color onSetAside;

  /// The key of the bills.
  final Color fixed;

  /// The blocks of the categories in Insights after the biggest one, which is
  /// always `LampColours.firstBlock`.
  final Color secondBlock;
  final Color middleBlock;
  final Color moreBlock;

  /// More than planned, and what went wrong. Always with words.
  final Color over;

  /// Money that is still available, and nothing else. Never for text.
  final Color light;

  final Palette? _hero;

  /// The colours inside a hero, with light text in both themes.
  Palette get hero => _hero ?? this;

  bool get isDark => brightness == Brightness.dark;

  /// The colours that never follow a choice cannot be changed here.
  @override
  Palette copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? edge,
    Color? bar,
    Color? tonal,
    Color? field,
    Color? keyFill,
    Color? ink,
    Color? muted,
    Color? quiet,
    Color? line,
    Color? track,
    Color? need,
    Color? want,
    Color? saving,
    Color? needInk,
    Color? wantInk,
    Color? savingInk,
    Color? accent,
    Color? onAccent,
    Color? link,
    Color? check,
    Color? onCheck,
    Color? chosen,
    Color? onChosen,
    Color? setAside,
    Color? moreBlock,
    Color? over,
    Palette? hero,
  }) => Palette(
    brightness: brightness,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    card: card ?? this.card,
    edge: edge ?? this.edge,
    bar: bar ?? this.bar,
    tonal: tonal ?? this.tonal,
    field: field ?? this.field,
    keyFill: keyFill ?? this.keyFill,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    quiet: quiet ?? this.quiet,
    line: line ?? this.line,
    track: track ?? this.track,
    need: need ?? this.need,
    want: want ?? this.want,
    saving: saving ?? this.saving,
    needInk: needInk ?? this.needInk,
    wantInk: wantInk ?? this.wantInk,
    savingInk: savingInk ?? this.savingInk,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    link: link ?? this.link,
    check: check ?? this.check,
    onCheck: onCheck ?? this.onCheck,
    chosen: chosen ?? this.chosen,
    onChosen: onChosen ?? this.onChosen,
    setAside: setAside ?? this.setAside,
    moreBlock: moreBlock ?? this.moreBlock,
    over: over ?? this.over,
    needTile: needTile,
    wantTile: wantTile,
    savingTile: savingTile,
    savingStep: savingStep,
    onSetAside: onSetAside,
    fixed: fixed,
    secondBlock: secondBlock,
    middleBlock: middleBlock,
    light: light,
    hero: hero ?? _hero,
  );

  @override
  Palette lerp(Palette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
