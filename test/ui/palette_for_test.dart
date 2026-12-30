import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/look.dart';
import 'package:spendlight/ui/colour_math.dart';
import 'package:spendlight/ui/money_card.dart';
import 'package:spendlight/ui/palette.dart';
import 'package:spendlight/ui/palette_for.dart';

const white = Color(0xFFFFFFFF);
const blackColour = Color(0xFF000000);

/// Everything that is text, or that marks where something is.
void expectReadable(Palette p, {required bool strong, String? reason}) {
  final text = strong ? 7.0 : 4.5;
  final marks = strong ? 4.5 : 3.0;
  Color on(Color above, Color below) => Color.alphaBlend(above, below);
  // White on the indigo of the cards is 6 to 1. More is there for strong text.
  final ink = p.background == Palette.header.background ? 5.5 : 7.0;
  for (final paper in [p.background, p.surface, p.card]) {
    expect(contrast(p.ink, paper), greaterThanOrEqualTo(ink), reason: reason);
    for (final color in [
      p.muted,
      p.quiet,
      p.link,
      p.over,
      p.needInk,
      p.wantInk,
      p.savingInk,
    ]) {
      expect(
        contrast(color, paper),
        greaterThanOrEqualTo(text),
        reason: reason,
      );
    }
    // Only ever the ground of a button. Words in this colour take the link.
    expect(contrast(p.accent, paper), greaterThanOrEqualTo(3), reason: reason);
    for (final color in [p.need, p.want, p.saving]) {
      expect(
        contrast(color, paper),
        greaterThanOrEqualTo(marks),
        reason: reason,
      );
    }
  }
  // The bar, fields and keys.
  for (final paper in [
    p.bar,
    on(p.field, p.card),
    on(p.field, p.surface),
    on(p.keyFill, p.surface),
  ]) {
    for (final color in [p.ink, p.muted, p.link]) {
      expect(contrast(color, paper), greaterThanOrEqualTo(4.5), reason: reason);
    }
  }
  for (final (fill, above, least) in [
    (p.tonal, p.ink, ink),
    (p.accent, p.onAccent, text),
    (p.chosen, p.onChosen, text),
    (p.setAside, p.onSetAside, text),
    // Only a check or the round part of a switch.
    (p.check, p.onCheck, 3.0),
    (p.needTile, p.needInk, 4.5),
    (p.wantTile, p.wantInk, 4.5),
    (p.savingTile, p.savingInk, 4.5),
  ]) {
    expect(
      contrast(fill, above),
      greaterThanOrEqualTo(least),
      reason: '$reason ${hexOf(fill)}',
    );
  }
}

/// Whether a surface looks cream, beige, peach or brown.
bool isWarm(Color color) {
  final (l: _, :c, :h) = toOklch(color);
  return color.a > 0 && c > 0.004 && (h < 115 || h > 340);
}

void main() {
  test('contrast is what WCAG says', () {
    expect(contrast(white, blackColour), closeTo(21, 0.001));
    expect(contrast(white, white), 1);
    expect(contrast(const Color(0xFF777777), white), closeTo(4.48, 0.01));
  });

  test('a colour survives the way there and back', () {
    for (final color in [
      Palette.day.need,
      Palette.day.saving,
      Palette.night.want,
      Palette.day.background,
      blackColour,
      white,
    ]) {
      final (:l, :c, :h) = toOklch(color);
      final back = fromOklch(l, c, h);
      expect(
        colourDistance(color, back),
        lessThan(0.006),
        reason: hexOf(color),
      );
    }
  });

  test('the usual look is exactly the one the app was drawn with', () {
    for (final base in PaletteBase.values) {
      expect(paletteFor(const Look(), base), same(base.palette));
      expectReadable(base.palette, strong: false);
    }
  });

  test('nothing is cream, beige, peach or brown', () {
    for (final base in PaletteBase.values) {
      final p = base.palette;
      for (final color in [
        p.background,
        p.surface,
        p.card,
        p.bar,
        p.tonal,
        p.field,
        p.keyFill,
        p.ink,
        p.muted,
        p.quiet,
      ]) {
        expect(isWarm(color), isFalse, reason: '$base ${hexOf(color)}');
      }
    }
  });

  test('a header is the same in both themes and wears the same choices', () {
    expect(Palette.day.hero, same(Palette.header));
    expect(Palette.night.hero, same(Palette.header));
    expect(Palette.black.hero, same(Palette.black));
    const look = Look(accent: Tint(205, 85), tint: Tint(150, 40));
    final hero = paletteFor(look, PaletteBase.day).hero;
    expect(hero.background, isNot(Palette.header.background));
    expect(
      hero.background,
      paletteFor(look, PaletteBase.night).hero.background,
    );
    // Without an own background it follows the accent.
    expect(
      paletteFor(
        const Look(accent: Tint(205, 85)),
        PaletteBase.day,
      ).hero.background,
      isNot(Palette.header.background),
    );
  });

  test('an own accent is for what can be pressed, and nothing else', () {
    for (final base in PaletteBase.pages) {
      final original = base.palette;
      final p = paletteFor(const Look(accent: Tint(205, 85)), base);
      for (final color in [p.link, p.check, p.chosen]) {
        expect(color, p.accent);
      }
      expect(
        [p.light, p.need, p.want, p.saving, p.over, p.setAside, p.fixed],
        [
          original.light,
          original.need,
          original.want,
          original.saving,
          original.over,
          original.setAside,
          original.fixed,
        ],
      );
      expect(
        [p.background, p.card, p.ink],
        [original.background, original.card, original.ink],
      );
    }
  });

  test('no choice of colours can make anything unreadable', () {
    for (final base in PaletteBase.values) {
      for (final strong in [false, true]) {
        for (var hue = 0; hue < 360; hue += 15) {
          for (final strength in [0, 30, 100]) {
            final p = paletteFor(
              Look(
                accent: Tint((hue * 7) % 360, strength),
                tint: Tint(hue, strength),
                strongText: strong,
              ),
              base,
            );
            expectReadable(
              p,
              strong: strong,
              reason: '$base $hue $strength $strong',
            );
            expect(p.light, base.palette.light);
            expectReadable(p.hero, strong: strong, reason: 'hero $hue');
          }
        }
      }
    }
  });

  test(
    'text on a card with its own colour can be read, also in true black',
    () {
      for (final look in [
        const Look(),
        const Look(strongText: true),
        for (var hue = 0; hue < 360; hue += 30)
          Look(accent: Tint((hue * 7) % 360, 100), tint: Tint(hue, 100)),
      ]) {
        for (final base in PaletteBase.pages) {
          final p = paletteFor(look, base).coloured;
          for (final card in [
            CardColours.goals,
            CardColours.bills,
            CardColours.over,
            CardColours.water,
            ...CardColours.several,
          ]) {
            for (final color in [p.ink, p.muted, p.quiet, p.link]) {
              expect(
                contrast(color, card),
                greaterThanOrEqualTo(4.5),
                reason: '$base ${hexOf(color)} on ${hexOf(card)}',
              );
            }
          }
          expect(contrast(p.accent, p.onAccent), greaterThanOrEqualTo(4.5));
          expect(contrast(p.chosen, p.onChosen), greaterThanOrEqualTo(4.5));
          // The bar of the month lies on this one when too much was spent.
          for (final color in [p.fixed, p.want, p.saving, p.light]) {
            expect(
              contrast(color, CardColours.over),
              greaterThanOrEqualTo(3),
              reason: '$base ${hexOf(color)}',
            );
          }
        }
      }
    },
  );

  test('stronger text gets a darker header', () {
    final usual = Palette.header;
    final strong = paletteFor(
      const Look(strongText: true),
      PaletteBase.day,
    ).hero;
    expect(
      contrast(strong.muted, strong.background),
      greaterThan(contrast(usual.muted, usual.background) * 1.3),
    );
  });

  test('stronger text really is stronger, in light and in dark', () {
    for (final base in PaletteBase.pages) {
      final p = paletteFor(const Look(strongText: true), base);
      expect(p.muted, isNot(base.palette.muted));
      expect(
        contrast(p.muted, p.background),
        greaterThan(contrast(base.palette.muted, p.background)),
      );
      // Headings still stand apart from it.
      expect(contrast(p.ink, p.muted), greaterThan(1.4));
    }
  });

  test('true black stays black and only sheets take a colour', () {
    final p = paletteFor(const Look(tint: Tint(150, 100)), PaletteBase.black);
    expect(p.background, blackColour);
    expect(p.surface, isNot(Palette.black.surface));
    expect(
      paletteFor(const Look(tint: Tint(150, 100)), PaletteBase.day).surface,
      white,
    );
  });

  group('colours with a meaning', () {
    test('no accent can be taken for money left or for going over', () {
      for (var hue = 0; hue < 360; hue += 5) {
        for (final strength in [0, 25, 50, 75, 100]) {
          final free = nearestFree(Tint(hue, strength));
          expect(clashOf(free), isNull, reason: '$hue $strength');
          final p = paletteFor(
            Look(accent: Tint(hue, strength)),
            PaletteBase.night,
          );
          expect(
            colourDistance(p.accent, p.light),
            greaterThan(0.09),
            reason: '$hue $strength',
          );
        }
      }
    });

    test('marigold itself is moved on, and a grey is left alone', () {
      final marigold = tintOf(Palette.night.light);
      expect(clashOf(marigold), Meaning.available);
      expect(nearestFree(marigold), isNot(marigold));
      expect(nearestFree(const Tint(80, 0)), const Tint(80, 0));
    });

    test('everything ready-made can be used as it is', () {
      for (final MapEntry(:key, :value) in readyAccents.entries) {
        if (value == null) continue;
        expect(clashOf(value), isNull, reason: key);
      }
      // Hues from orange to yellow come out as beige, peach or cream.
      for (final tint in [...readyAccents.values, ...readyTints.values]) {
        if (tint == null || tint.strength == 0) continue;
        expect(tint.hue, isNot(inInclusiveRange(20, 120)));
      }
      expect(readyAccents.keys.first, 'ink');
      expect(readyTints.values.first, isNull);
    });
  });

  test('more strength is always more colour', () {
    for (var hue = 0; hue < 360; hue += 30) {
      for (final base in PaletteBase.pages) {
        var last = -1.0;
        for (final strength in [0, 20, 40, 60, 80, 100]) {
          final chroma = toOklch(accentFor(Tint(hue, strength), base)).c;
          expect(chroma, greaterThan(last), reason: '$base $hue $strength');
          last = chroma;
        }
      }
    }
  });

  test('a floor that nothing reaches ends, and says so', () {
    expect(
      readable(0.5, (_) => 0.1, 20, [
        (against: white, least: 22),
      ], isDark: false),
      isNull,
    );
  });

  test('colour codes', () {
    expect(colourFromCode('#2f6B5e'), const Color(0xFF2F6B5E));
    expect(hexOf(const Color(0xFF00805F)), '00805F');
    for (final odd in ['2F6', '2F6B5', '2F6B5EF', 'GGGGGG', '', '##123456']) {
      expect(colourFromCode(odd), isNull, reason: odd);
    }
    expect(tintOf(const Color(0xFF808080)).strength, 0);
    expect(tintOf(blackColour).strength, 0);
  });

  test('a page colour that is typed comes back as that colour', () {
    for (final code in ['E8F5E9', 'FFF8E1', 'FCE4EC', 'F5F0E6']) {
      final color = colourFromCode(code)!;
      final page = paletteFor(
        Look(tint: backgroundTintOf(color)),
        PaletteBase.day,
      ).background;
      final (typed, shown) = (toOklch(color), toOklch(page));
      // As far as a screen can show it on such a light page.
      final most = maxChroma(shown.l, typed.h).clamp(0, 0.030);
      expect(shown.c, closeTo(typed.c.clamp(0, most), 0.004), reason: code);
      expect((shown.h - typed.h).abs(), lessThan(12), reason: code);
    }
    expect(backgroundTintOf(white).strength, 0);
  });
}
