import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/look.dart';

void main() {
  test('a look survives being stored', () {
    const look = Look(
      mode: LookMode.dark,
      trueBlack: true,
      accent: Tint(205, 85),
      tint: Tint(0, 0),
      strongText: true,
    );
    expect(Look.fromStored(look.toStored()), look);
    expect(Look.fromStored(const Look().toStored()), const Look());
  });

  test('one bad value does not spoil the others', () {
    final look = Look.fromStored({
      'mode': 'purple',
      'black': 1,
      'accent': {'hue': 360, 'strength': 10},
      'tint': {'hue': 10, 'strength': 40},
      'strong': true,
    });
    expect(look, const Look(tint: Tint(10, 40), strongText: true));
    for (final odd in [null, 'x', 3, <Object>[]]) {
      expect(Look.fromStored(odd), const Look());
    }
    expect(Tint.fromStored({'hue': 1.5, 'strength': 3}), isNull);
    expect(Tint.fromStored({'hue': -1, 'strength': 3}), isNull);
  });

  test('the theme of earlier versions is kept', () {
    expect(
      Look.fromOldTheme('black'),
      const Look(mode: LookMode.dark, trueBlack: true),
    );
    expect(Look.fromOldTheme('light').mode, LookMode.light);
    expect(Look.fromOldTheme(null), const Look());
  });
}
