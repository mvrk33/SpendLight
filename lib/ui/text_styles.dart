import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'scripts.dart';

const fontName = 'Anek';

/// A text in the font of the app. All texts are made here, because its weight
/// and width can be anything in between.
///
/// [weight] goes from 400 to 700, [stretch] from 100 to 125, and [line] is how
/// high one line is in pixels at the usual text size.
///
/// Only the width is a font variation. A weight given that way would win over
/// `copyWith(fontWeight:)` and over the bold text setting of the phone.
TextStyle anek(
  double size, {
  required double line,
  int weight = 400,
  double stretch = 100,
  double spacing = 0,
  Color? color,
  bool isNumber = false,
  Script script = Script.latin,
}) => TextStyle(
  fontFamily: fontName,
  fontFamilyFallback: script.fonts,
  fontSize: size,
  height: line / size,
  leadingDistribution: TextLeadingDistribution.even,
  fontWeight: FontWeight(weight),
  fontVariations: [FontVariation.width(stretch)],
  letterSpacing: spacing,
  color: color,
  // So that amounts below each other line up, and none jumps as it changes.
  fontFeatures: isNumber ? const [FontFeature.tabularFigures()] : null,
);

/// Changes to a style that keep the rest of it.
extension StyleParts on TextStyle {
  TextStyle stretched(double stretch) =>
      copyWith(fontVariations: [FontVariation.width(stretch)]);

  /// The currency sign of a large amount: smaller and a little lighter.
  TextStyle get sign =>
      copyWith(fontSize: fontSize! * 0.8, fontWeight: const FontWeight(620));

  /// What comes after the decimal point of a large amount.
  TextStyle get cents =>
      copyWith(fontSize: fontSize! * 0.54, letterSpacing: -0.2);

  /// For a word of another language, such as its name.
  TextStyle writtenIn(Script script) => copyWith(
    fontFamilyFallback: script.fonts,
    height: math.max(height ?? 0, script.line),
  );
}

/// The texts of the app by what they are for. The most common ones are also in
/// the [TextTheme], where the widgets of Flutter look for them.
@immutable
class TextStyles extends ThemeExtension<TextStyles> {
  TextStyles(Palette palette, {this.script = Script.latin})
    : ink = palette.ink,
      muted = palette.muted,
      link = palette.link;

  static TextStyles of(BuildContext context) =>
      Theme.of(context).extension<TextStyles>()!;

  /// The letters of the language of the app.
  final Script script;

  /// Whether those carry marks above and below. Two lines would touch, and a
  /// line that is cut off would lose the marks.
  bool get isTall => script != Script.latin;

  /// What [lines] lines of small text need more than in English, for the few
  /// parts whose height is fixed.
  double moreFor(double lines) =>
      isTall ? lines * (2 + 16 * (script.line - 1.34)) : 0;

  final Color ink;
  final Color muted;
  final Color link;

  // Amounts.

  /// What is left, inside the arc. Shrinks to stay within 216 pixels.
  late final heroMoney = _money(44, 51);

  /// The amount being typed. 54 on small phones.
  late final typedMoney = _money(72, 79, spacing: -1.6);

  /// At the top of Plan and Insights.
  late final screenMoney = _money(42, 46);

  /// At the top of a goal.
  late final goalMoney = _money(50, 55);

  /// What a goal gets each month, between minus and plus.
  late final rateMoney = _number(27, 31, 600);

  /// At the end of a row.
  late final rowMoney = _number(17, 21, 600);

  /// The same where a long amount would not fit.
  late final rowMoneySmall = _number(15, 21, 600, stretch: 100);

  /// In a goal, and in a field for an amount.
  late final fieldMoney = _number(16.5, 20, 600);

  /// On small blocks and above bars.
  late final blockMoney = _number(14.5, 17, 600, stretch: 100, spacing: -0.2);
  late final stepMoney = _number(13, 18, 600, stretch: 100, spacing: -0.2);

  /// An amount within a sentence. Only its weight and figures differ, so give
  /// it the size of that sentence.
  late final inText = TextStyle(
    color: ink,
    fontWeight: FontWeight.w600,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  late final keypad = _number(25, 30, 550);
  late final lockKeypad = _number(29, 35, 550);

  // Titles.

  late final monthTitle = _text(27, 30, 640, stretch: 110, spacing: -0.2);
  late final lockTitle = _text(28, 31, 640, stretch: 110, spacing: -0.2);

  /// Pages with a back button.
  late final pageTitle = _text(23, 26, 640, stretch: 110, spacing: -0.2);

  /// Add expense, sheets and dialogs.
  late final sheetTitle = _text(19, 23, 640, stretch: 104);
  late final section = _text(18.5, 23, 640, stretch: 106);

  /// The version on the card about updates, and the small line above it. Wide
  /// apart only in letters that stand alone: others hang together.
  late final versionName = _text(34, 39, 660, stretch: 112, spacing: -0.5);
  late final signLine = _text(
    13,
    17,
    640,
    stretch: 106,
    spacing: isTall ? 0 : 2.4,
    color: link,
  );

  /// Next to the title of a section.
  late final sectionNote = _text(14.5, 18, 500, color: muted);

  /// Above a group of settings.
  late final group = _text(15.5, 19, 620, color: muted);

  // Rows and sentences.

  late final rowTitle = _text(16.5, 20, 600);
  late final settingTitle = _text(16.5, 20, 550);

  /// The second line of a row, reasons and hints.
  late final rowDetail = _text(14, 17, 400, color: muted);

  /// Above an amount, and what a value is.
  late final label = _text(16, 20, 400, color: muted);
  late final body = _text(15.5, 20, 400);
  late final bodySoft = _text(15, 19, 400, color: muted);
  late final linkText = _text(15, 19, 600, color: link);

  // Small parts.

  late final mainButton = _text(18, 22, 640, stretch: 104);
  late final smallButton = _text(15, 19, 600);
  late final categoryName = _text(13.5, 17, 530);
  late final tab = _text(13, 15, 500, color: muted);
  late final tabChosen = _text(13, 15, 640);
  late final today = _text(13, 16, 600);
  late final chart = _text(13.5, 17, 500, color: muted);
  late final chartNow = _text(13.5, 17, 620);

  double _lineOf(double size, double line) =>
      math.max(line, size * script.line);

  /// [style] in another size or with other lines. Never set these by hand: some
  /// languages need higher lines, see [isTall].
  TextStyle sized(TextStyle style, double size, {required double line}) =>
      style.copyWith(fontSize: size, height: _lineOf(size, line) / size);

  TextStyle _text(
    double size,
    double line,
    int weight, {
    double stretch = 100,
    double spacing = 0,
    Color? color,
  }) => anek(
    size,
    line: _lineOf(size, line),
    weight: weight,
    stretch: stretch,
    spacing: spacing,
    color: color ?? ink,
    script: script,
  );

  TextStyle _number(
    double size,
    double line,
    int weight, {
    double stretch = 110,
    double spacing = 0,
  }) => anek(
    size,
    line: line,
    weight: weight,
    stretch: stretch,
    spacing: spacing,
    color: ink,
    isNumber: true,
    script: script,
  );

  TextStyle _money(double size, double line, {double spacing = -1}) =>
      _number(size, line, 670, stretch: 112, spacing: spacing);

  TextTheme get theme => TextTheme(
    displayLarge: typedMoney,
    displayMedium: goalMoney,
    displaySmall: heroMoney,
    headlineLarge: lockTitle,
    headlineMedium: monthTitle,
    headlineSmall: pageTitle,
    titleLarge: sheetTitle,
    titleMedium: section,
    titleSmall: group,
    bodyLarge: _text(16, 20.5, 400),
    bodyMedium: label,
    bodySmall: rowDetail,
    labelLarge: smallButton,
    labelMedium: rowDetail,
    labelSmall: tab,
  );

  @override
  TextStyles copyWith() => this;

  @override
  TextStyles lerp(TextStyles? other, double t) =>
      other == null || t < 0.5 ? this : other;
}
