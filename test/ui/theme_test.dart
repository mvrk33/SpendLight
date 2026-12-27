import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/text_styles.dart';
import 'package:spendlight/ui/theme.dart';

void main() {
  test('every text is in the font of the app', () {
    final texts = themeFor(Palette.day).textTheme;
    for (final style in [
      texts.displayLarge,
      texts.displayMedium,
      texts.displaySmall,
      texts.headlineLarge,
      texts.headlineMedium,
      texts.headlineSmall,
      texts.titleLarge,
      texts.titleMedium,
      texts.titleSmall,
      texts.bodyLarge,
      texts.bodyMedium,
      texts.bodySmall,
      texts.labelLarge,
      texts.labelMedium,
      texts.labelSmall,
    ]) {
      expect(style!.fontFamily, fontName);
      expect(style.height, greaterThan(1));
    }
  });

  test('a weight can still be changed afterwards', () {
    // Given as a variation it would win over the weight, also over the one that
    // the bold text setting of the phone asks for.
    final style = TextStyles(Palette.day).rowTitle;
    expect(style.fontVariations!.map((v) => v.axis), ['wdth']);
    expect(style.stretched(110).fontVariations!.single.value, 110);
  });

  testWidgets('a hero wears the dark colours in the light theme', (
    tester,
  ) async {
    late BuildContext inside;
    await tester.pumpWidget(
      MaterialApp(
        theme: themeFor(Palette.day),
        home: HeroColours(
          child: Builder(
            builder: (context) {
              inside = context;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(Palette.of(inside), Palette.night);
    expect(TextStyles.of(inside).ink, Palette.night.ink);
    expect(DefaultTextStyle.of(inside).style.color, Palette.night.ink);
  });
}
