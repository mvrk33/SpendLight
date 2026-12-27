import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/money.dart';

void main() {
  group('currencyExponent', () {
    test('follows ISO 4217, not display habits', () {
      expect(currencyExponent('INR'), 2);
      expect(currencyExponent('usd'), 2);
      expect(currencyExponent('JPY'), 0);
      expect(currencyExponent('KWD'), 3);
      // Usually displayed without decimals, but stored with two.
      expect(currencyExponent('IDR'), 2);
      expect(currencyExponent('HUF'), 2);
    });
  });

  group('parseMinor', () {
    test('reads plain and grouped amounts exactly', () {
      expect(parseMinor('0.1', exponent: 2), 10);
      expect(parseMinor('1.15', exponent: 2), 115);
      expect(parseMinor('1,23,456.70', exponent: 2), 12345670);
      expect(parseMinor('.5', exponent: 2), 50);
      expect(parseMinor('1200', exponent: 0), 1200);
      expect(parseMinor('1.234', exponent: 3), 1234);
      expect(parseMinor('-0.50', exponent: 2), -50);
    });

    test('reads other separators', () {
      expect(
        parseMinor(
          '1.234,56',
          exponent: 2,
          decimalSeparator: ',',
          groupSeparator: '.',
        ),
        123456,
      );
      expect(
        parseMinor(
          '1\u202F234,56',
          exponent: 2,
          decimalSeparator: ',',
          groupSeparator: '\u202F',
        ),
        123456,
      );
    });

    test('never mistakes a decimal sign for a thousands separator', () {
      int? german(String text) => parseMinor(
        text,
        exponent: 2,
        decimalSeparator: ',',
        groupSeparator: '.',
      );
      expect(german('12.50'), 1250);
      expect(german('1250.00'), 125000);
      expect(german('1.250'), 125000);
      expect(german('1.250,00'), 125000);
      expect(german('0.500'), isNull);
      expect(german('1.2.50'), isNull);
      expect(parseMinor('12,50', exponent: 2), 1250);
      expect(parseMinor('1234,56', exponent: 2), 123456);
      expect(parseMinor('1,250', exponent: 2), 125000);
      expect(parseMinor('1,00,000', exponent: 2), 10000000);
      expect(parseMinor('1,000,00', exponent: 2), isNull);
      // Arabic keyboards can offer the Latin sign too.
      expect(
        parseMinor(
          '12.5',
          exponent: 2,
          decimalSeparator: '\u066B',
          groupSeparator: '\u066C',
        ),
        1250,
      );
    });

    test('refuses unclear text instead of guessing', () {
      for (final bad in ['', '.', 'abc', '1.2.3', '1.234', '12a', '--5']) {
        expect(parseMinor(bad, exponent: 2), isNull, reason: bad);
      }
      expect(parseMinor('1.5', exponent: 0), isNull);
      expect(parseMinor('999999999999999', exponent: 2), isNull);
    });
  });

  group('allocate', () {
    test('splits without losing anything', () {
      expect(allocate(100, [1, 1, 1]), [34, 33, 33]);
      expect(allocate(6000001, [50, 30, 20]), [3000001, 1800000, 1200000]);
      expect(allocate(-100, [1, 1, 1]), [-34, -33, -33]);
      expect(allocate(0, [1, 2]), [0, 0]);
    });

    test('always adds up on random input', () {
      final random = Random(7);
      for (var run = 0; run < 2000; run++) {
        final weights = List.generate(
          1 + random.nextInt(8),
          (_) => random.nextInt(1000),
        )..add(1);
        final total = random.nextInt(1 << 32) * 1000;
        final parts = allocate(total, weights);
        expect(parts.fold(0, (a, b) => a + b), total);
        expect(parts.every((p) => p >= 0), isTrue);
      }
    });

    test('refuses weights that cannot be split', () {
      expect(() => allocate(10, [0, 0]), throwsArgumentError);
      expect(() => allocate(10, [2, -1]), throwsArgumentError);
    });
  });
}
