import 'package:material_ui/material_ui.dart';

/// The colours of the app: a dark ink room with one warm lamp, and in the light
/// theme cool white cards below it.
///
/// Every page starts with a hero, and the hero is dark in both themes. Whatever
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
    required this.page,
    required this.background,
    required this.sky,
    required this.surface,
    required this.card,
    required this.cardEnd,
    required this.litCard,
    required this.litCardEnd,
    required this.edge,
    required this.edgeEnd,
    required this.bar,
    required this.barEnd,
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
    page: [Color(0xFFEEF2FA), Color(0xFFE8EDF7)],
    background: Color(0xFFEDF1F8),
    sky: Color(0x00EEF2FA),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    cardEnd: Color(0xFFFFFFFF),
    litCard: Color(0xFFFFFFFF),
    litCardEnd: Color(0xFFFFFFFF),
    edge: Color(0x1212203A),
    edgeEnd: Color(0x1A12203A),
    bar: Color(0xFFFFFFFF),
    barEnd: Color(0xFFFFFFFF),
    tonal: Color(0xFFE0E7F8),
    // #E9EEF8 on white, and still visible on the page.
    field: Color(0x1A2355B9),
    keyFill: Color(0x1A2355B9),
    ink: Color(0xFF12203A),
    muted: Color(0xFF46546F),
    quiet: Color(0xFF5A6883),
    line: Color(0x1A12203A),
    track: Color(0x1712203A),
    need: Color(0xFF3D5BE0),
    want: Color(0xFFB23AA6),
    saving: Color(0xFF0B8A72),
    needInk: Color(0xFF2F49C4),
    wantInk: Color(0xFF98308E),
    savingInk: Color(0xFF07705C),
    needTile: Color(0xFFE1E7FD),
    wantTile: Color(0xFFF8E1F4),
    savingTile: Color(0xFFD5F0E9),
    savingStep: Color(0xFFBFE3DA),
    accent: Color(0xFF1B2C55),
    onAccent: Color(0xFFFFFFFF),
    link: Color(0xFF2F49C4),
    check: Color(0xFF3D5BE0),
    onCheck: Color(0xFFFFFFFF),
    chosen: Color(0xFF1B2C55),
    onChosen: Color(0xFFFFFFFF),
    setAside: Color(0xFF0A7D67),
    onSetAside: Color(0xFFFFFFFF),
    fixed: Color(0xFF5C6D95),
    secondBlock: Color(0xFFC6D1FB),
    middleBlock: Color(0xFFDFE6FD),
    moreBlock: Color(0xFFE8ECF4),
    over: Color(0xFFA8154F),
    hero: night,
  );

  static const night = Palette(
    brightness: Brightness.dark,
    page: [
      Color(0xFF17234B),
      Color(0xFF121B3B),
      Color(0xFF0E1630),
      Color(0xFF0C132A),
      Color(0xFF0A1022),
    ],
    background: Color(0xFF0C132A),
    sky: Color(0x593F5FD2),
    surface: Color(0xFF141D38),
    card: Color(0xFF1E294A),
    cardEnd: Color(0xFF161F3B),
    litCard: Color(0xFF222D4F),
    litCardEnd: Color(0xFF18213E),
    edge: Color(0x738EA6E8),
    edgeEnd: Color(0x1F8EA6E8),
    bar: Color(0xFF27345A),
    barEnd: Color(0xFF1C2747),
    tonal: Color(0xFF35456F),
    field: Color(0x1F8FA6E0),
    keyFill: Color(0x1C8FA6E0),
    ink: Color(0xFFF4F6FB),
    muted: Color(0xFFB9C4DB),
    quiet: Color(0xFF98A6C4),
    line: Color(0x2BA9BCF0),
    track: Color(0x1CFFFFFF),
    need: Color(0xFF6F8BFF),
    want: Color(0xFFDE6CC5),
    saving: Color(0xFF1FA585),
    needInk: Color(0xFFB4C2FF),
    wantInk: Color(0xFFF5B0E6),
    savingInk: Color(0xFF6BE3C4),
    needTile: Color(0xFF2B3970),
    wantTile: Color(0xFF4A2F66),
    savingTile: Color(0xFF1A4A52),
    savingStep: Color(0xFF1F6E62),
    accent: Color(0xFFF7F9FF),
    onAccent: Color(0xFF0E1830),
    link: Color(0xFFB4C2FF),
    check: Color(0xFF5570D6),
    onCheck: Color(0xFFFFFFFF),
    chosen: Color(0xFF35456F),
    onChosen: Color(0xFFF4F6FB),
    setAside: Color(0xFF6BE0C0),
    onSetAside: Color(0xFF04231B),
    fixed: Color(0xFF7C90BE),
    secondBlock: Color(0xFF33437F),
    middleBlock: Color(0xFF293565),
    moreBlock: Color(0xFF2E3754),
    over: Color(0xFFFF8FB8),
  );

  /// No light at all behind the page, and darker cards to go with it.
  static const black = Palette(
    brightness: Brightness.dark,
    page: [Color(0xFF000000), Color(0xFF000000)],
    background: Color(0xFF000000),
    sky: Color(0x003F5FD2),
    surface: Color(0xFF0E1426),
    card: Color(0xFF151D36),
    cardEnd: Color(0xFF0F1528),
    litCard: Color(0xFF19223D),
    litCardEnd: Color(0xFF11182D),
    edge: Color(0x738EA6E8),
    edgeEnd: Color(0x1F8EA6E8),
    bar: Color(0xFF1C2645),
    barEnd: Color(0xFF141C34),
    tonal: Color(0xFF2E3C63),
    field: Color(0x1F8FA6E0),
    keyFill: Color(0x1C8FA6E0),
    ink: Color(0xFFF4F6FB),
    muted: Color(0xFFB9C4DB),
    quiet: Color(0xFF98A6C4),
    line: Color(0x2BA9BCF0),
    track: Color(0x1CFFFFFF),
    need: Color(0xFF6F8BFF),
    want: Color(0xFFDE6CC5),
    saving: Color(0xFF1FA585),
    needInk: Color(0xFFB4C2FF),
    wantInk: Color(0xFFF5B0E6),
    savingInk: Color(0xFF6BE3C4),
    needTile: Color(0xFF26325F),
    wantTile: Color(0xFF402858),
    savingTile: Color(0xFF164047),
    savingStep: Color(0xFF1F6E62),
    accent: Color(0xFFF7F9FF),
    onAccent: Color(0xFF0E1830),
    link: Color(0xFFB4C2FF),
    check: Color(0xFF5570D6),
    onCheck: Color(0xFFFFFFFF),
    chosen: Color(0xFF2E3C63),
    onChosen: Color(0xFFF4F6FB),
    setAside: Color(0xFF6BE0C0),
    onSetAside: Color(0xFF04231B),
    fixed: Color(0xFF7C90BE),
    secondBlock: Color(0xFF2D3B71),
    middleBlock: Color(0xFF232E58),
    moreBlock: Color(0xFF272F48),
    over: Color(0xFFFF8FB8),
  );

  static Palette of(BuildContext context) =>
      Theme.of(context).extension<Palette>()!;

  final Brightness brightness;

  /// The colours of the page from top to bottom. `pageGradient` places them.
  final List<Color> page;

  /// The page in one colour: behind plain pages, and for text and holes that
  /// must look like the page.
  final Color background;

  /// The cool light in the top corner of the page and the hero.
  final Color sky;

  /// Sheets, dialogs and menus.
  final Color surface;

  /// The top and the bottom of a card.
  final Color card;
  final Color cardEnd;

  /// The same for a card the lamp shines on.
  final Color litCard;
  final Color litCardEnd;

  /// The thin edge of a card where light falls on it, and everywhere else.
  final Color edge;
  final Color edgeEnd;

  /// The top and the bottom of the bar with the tabs.
  final Color bar;
  final Color barEnd;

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

  /// The key of the fixed expenses.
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

  /// The colours inside a hero. Dark in both themes.
  Palette get hero => _hero ?? this;

  bool get isDark => brightness == Brightness.dark;

  /// The colours that never follow a choice cannot be changed here.
  @override
  Palette copyWith({
    List<Color>? page,
    Color? background,
    Color? sky,
    Color? surface,
    Color? card,
    Color? cardEnd,
    Color? litCard,
    Color? litCardEnd,
    Color? edge,
    Color? edgeEnd,
    Color? bar,
    Color? barEnd,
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
    page: page ?? this.page,
    background: background ?? this.background,
    sky: sky ?? this.sky,
    surface: surface ?? this.surface,
    card: card ?? this.card,
    cardEnd: cardEnd ?? this.cardEnd,
    litCard: litCard ?? this.litCard,
    litCardEnd: litCardEnd ?? this.litCardEnd,
    edge: edge ?? this.edge,
    edgeEnd: edgeEnd ?? this.edgeEnd,
    bar: bar ?? this.bar,
    barEnd: barEnd ?? this.barEnd,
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
