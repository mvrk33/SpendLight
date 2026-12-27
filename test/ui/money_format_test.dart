import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/ui/money_format.dart';

void main() {
  MoneyFormat format(String currency, String language, String country) =>
      MoneyFormat(currency, Locale(language, country));

  test('groups digits the way the region does', () {
    expect(format('INR', 'en', 'IN')(12345600), '₹1,23,456');
    expect(format('INR', 'en', 'US')(12345600), '₹1,23,456');
    expect(format('USD', 'en', 'US')(12345650), r'$123,456.50');
    expect(format('JPY', 'en', 'US')(1200), contains('1,200'));
    expect(format('KWD', 'en', 'US').plain(1234), '1.234');
  });

  test('rounds a daily guide down, never up', () {
    final f = format('INR', 'en', 'IN');
    expect(f.roughly(44799), '₹447');
    expect(f.roughly(50), '₹0.50');
    expect(f.roughly(0), '₹0');
  });

  test('puts the sign in front, also below one unit', () {
    expect(format('USD', 'en', 'US')(-50), '\u2212\$0.50');
    expect(format('USD', 'en', 'US').plain(-123456), '\u22121,234.56');
  });

  test('reads back exactly what it shows', () {
    for (final (currency, language, country) in [
      ('INR', 'en', 'IN'),
      ('EUR', 'de', 'DE'),
      ('EUR', 'fr', 'FR'),
      ('CHF', 'de', 'CH'),
      ('KWD', 'ar', 'KW'),
      ('EGP', 'ar', 'EG'),
      ('BRL', 'pt', 'BR'),
      ('JPY', 'ja', 'JP'),
    ]) {
      final f = format(currency, language, country);
      for (final amount in [0, 5, 50, 999, 1000, 123456, 987654321]) {
        expect(
          f.parse(f.editable(amount)),
          amount,
          reason: '$currency $language-$country ${f.editable(amount)}',
        );
      }
    }
  });

  test('shows an amount while it is typed', () {
    final f = format('INR', 'en', 'IN');
    expect(f.whileTyping(''), '0');
    expect(f.whileTyping('123456'), '1,23,456');
    expect(f.whileTyping('12.'), '12.');
    expect(f.whileTyping('12.5'), '12.5');
  });

  test('finds the usual currency of a region', () {
    expect(currencyFor(const Locale('en', 'IN')), 'INR');
    expect(currencyFor(const Locale('en', 'US')), 'USD');
    // Regions that intl has no language data for.
    expect(currencyFor(const Locale('es', 'AR')), 'ARS');
    expect(currencyFor(const Locale('en', 'NG')), 'NGN');
    expect(currencyFor(const Locale('en', 'DE')), 'EUR');
    expect(currencyFor(const Locale('xx', 'YY')), isNotEmpty);
  });
}
