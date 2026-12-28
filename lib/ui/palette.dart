import 'package:material_ui/material_ui.dart';

/// The colours of the app: white cards on a pale ground, and coloured cards like
/// those of a bank for what matters most.
///
/// Whatever is drawn on a coloured card takes its colours from [hero], or stands
/// in `HeroColours`. A `MoneyCard` does that by itself.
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
    this.light = const Color(0xFFFFCB45),
    this._hero,
    this._coloured,
  });

  static const day = Palette(
    brightness: Brightness.light,
    background: Color(0xFFF1F2FA),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    edge: Color(0xFFE9EBF5),
    bar: Color(0xFFFFFFFF),
    tonal: Color(0xFFE7EAFC),
    field: Color(0x144455D6),
    keyFill: Color(0x004455D6),
    ink: Color(0xFF15171C),
    muted: Color(0xFF474C5A),
    quiet: Color(0xFF5C6170),
    line: Color(0x1415171C),
    track: Color(0x1A3A4270),
    need: Color(0xFF4455D6),
    want: Color(0xFFEA5A34),
    saving: Color(0xFF17966B),
    needInk: Color(0xFF3D4DCB),
    wantInk: Color(0xFFA83A12),
    savingInk: Color(0xFF0B6B4B),
    needTile: Color(0xFFE7EAFC),
    wantTile: Color(0xFFFDE7E0),
    savingTile: Color(0xFFD9F1E7),
    savingStep: Color(0xFFB6E0CF),
    accent: Color(0xFF4455D6),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFF3D4DCB),
    check: Color(0xFF4455D6),
    onCheck: Color(0xFFFFFFFF),
    chosen: Color(0xFF4455D6),
    onChosen: Color(0xFFFFFFFF),
    setAside: Color(0xFF0F7A55),
    onSetAside: Color(0xFFFFFFFF),
    fixed: Color(0xFF6A7086),
    secondBlock: Color(0xFFC9CFF6),
    middleBlock: Color(0xFFE3E6FB),
    moreBlock: Color(0xFFE9EBF3),
    over: Color(0xFFB3263E),
    hero: header,
  );

  static const night = Palette(
    brightness: Brightness.dark,
    background: Color(0xFF101119),
    surface: Color(0xFF191B27),
    card: Color(0xFF1B1D2A),
    edge: Color(0xFF2A2D3E),
    bar: Color(0xFF171925),
    tonal: Color(0xFF30365F),
    field: Color(0x1AAAB4FF),
    keyFill: Color(0x00FFFFFF),
    ink: Color(0xFFF4F5FB),
    muted: Color(0xFFB2B6C9),
    quiet: Color(0xFF989DB3),
    line: Color(0x20FFFFFF),
    track: Color(0x26FFFFFF),
    need: Color(0xFF7382F2),
    want: Color(0xFFF37B59),
    saving: Color(0xFF2FB386),
    needInk: Color(0xFFB4BDFF),
    wantInk: Color(0xFFFFB59E),
    savingInk: Color(0xFF74DDB5),
    needTile: Color(0xFF272A48),
    wantTile: Color(0xFF43261E),
    savingTile: Color(0xFF17382D),
    savingStep: Color(0xFF1F5C48),
    accent: Color(0xFF5263E6),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFFAAB4FF),
    check: Color(0xFF5263E6),
    onCheck: Color(0xFFFFFFFF),
    chosen: Color(0xFF5263E6),
    onChosen: Color(0xFFFFFFFF),
    setAside: Color(0xFF0F7A55),
    onSetAside: Color(0xFFFFFFFF),
    fixed: Color(0xFF8E94AC),
    secondBlock: Color(0xFF343A6B),
    middleBlock: Color(0xFF262A47),
    moreBlock: Color(0xFF2A2C3B),
    over: Color(0xFFFF9DAA),
    hero: header,
  );

  /// No light at all behind the page, and not above it either.
  static const black = Palette(
    brightness: Brightness.dark,
    background: Color(0xFF000000),
    surface: Color(0xFF101118),
    card: Color(0xFF14151E),
    edge: Color(0xFF262938),
    bar: Color(0xFF0B0C12),
    tonal: Color(0xFF30365F),
    field: Color(0x1AAAB4FF),
    keyFill: Color(0x00FFFFFF),
    ink: Color(0xFFF4F5FB),
    muted: Color(0xFFB2B6C9),
    quiet: Color(0xFF989DB3),
    line: Color(0x20FFFFFF),
    track: Color(0x26FFFFFF),
    need: Color(0xFF7382F2),
    want: Color(0xFFF37B59),
    saving: Color(0xFF2FB386),
    needInk: Color(0xFFB4BDFF),
    wantInk: Color(0xFFFFB59E),
    savingInk: Color(0xFF74DDB5),
    needTile: Color(0xFF272A48),
    wantTile: Color(0xFF43261E),
    savingTile: Color(0xFF17382D),
    savingStep: Color(0xFF1F5C48),
    accent: Color(0xFF5263E6),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFFAAB4FF),
    check: Color(0xFF5263E6),
    onCheck: Color(0xFFFFFFFF),
    chosen: Color(0xFF5263E6),
    onChosen: Color(0xFFFFFFFF),
    setAside: Color(0xFF0F7A55),
    onSetAside: Color(0xFFFFFFFF),
    fixed: Color(0xFF8E94AC),
    secondBlock: Color(0xFF343A6B),
    middleBlock: Color(0xFF262A47),
    moreBlock: Color(0xFF2A2C3B),
    over: Color(0xFFFF9DAA),
  );

  /// The blue at the top of every page, and what stands on it.
  static const header = Palette(
    brightness: Brightness.dark,
    background: Color(0xFF4455D6),
    surface: Color(0xFF3E4EC9),
    card: Color(0xFF3646B8),
    edge: Color(0x33FFFFFF),
    bar: Color(0xFF1C1F33),
    tonal: Color(0xFF3443B5),
    field: Color(0x33141C66),
    keyFill: Color(0x00FFFFFF),
    ink: Color(0xFFFFFFFF),
    muted: Color(0xFFE3E7FF),
    quiet: Color(0xFFDDE2FF),
    line: Color(0x38FFFFFF),
    track: Color(0x42FFFFFF),
    need: Color(0xFFC3CAFF),
    want: Color(0xFFFFB199),
    saving: Color(0xFF8BE8C4),
    needInk: Color(0xFFFFFFFF),
    wantInk: Color(0xFFFFDFD4),
    savingInk: Color(0xFFC4F7E3),
    needTile: Color(0xFF1E3646),
    wantTile: Color(0xFF412539),
    savingTile: Color(0xFF1A3A2A),
    savingStep: Color(0xFF225A3E),
    accent: Color(0xFFFFFFFF),
    onAccent: Color(0xFF2F3EB4),
    link: Color(0xFFFFFFFF),
    check: Color(0xFFFFFFFF),
    onCheck: Color(0xFF2F3EB4),
    chosen: Color(0xFFFFFFFF),
    onChosen: Color(0xFF2F3EB4),
    setAside: Color(0xFFFFFFFF),
    onSetAside: Color(0xFF2F3EB4),
    fixed: Color(0xFFAAB4F2),
    secondBlock: Color(0xFF5C6BE0),
    middleBlock: Color(0xFF5463DB),
    moreBlock: Color(0xFF5A68D6),
    over: Color(0xFFFFD6DC),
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

  final Palette? _coloured;

  /// The colours on a card that has a colour of its own, such as the orange one
  /// of the bills. In true black as well, where the page itself has none. Soft
  /// text is almost white there: the paler blue of the header would be too faint
  /// on orange.
  Palette get coloured => (_coloured ?? header).copyWith(
    muted: const Color(0xFFF7F8FF),
    quiet: const Color(0xFFF7F8FF),
  );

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
    Palette? coloured,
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
    coloured: coloured ?? _coloured,
  );

  @override
  Palette lerp(Palette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
