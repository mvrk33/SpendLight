import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/ui/amount_field.dart';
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

  test('has a short form for the capsule at the top of a phone', () {
    final rupees = format('INR', 'en', 'IN');
    for (final (rupee, text) in [
      (0, '₹0'),
      (1250, '₹1,250'),
      (12500, '₹12,500'),
      (99999, '₹99,999'),
      // Rounded down: it never says that more was spent.
      (125999, '₹125k'),
      (1250000, '₹1.2M'),
      (12999999, '₹12.9M'),
      (3000000000, '₹3B'),
    ]) {
      expect(rupees.short(rupee * 100), text);
    }
    expect(rupees.short(125050), '₹1.2k');
    expect(rupees.short(99950), '₹999.50');
    expect(rupees.short(-125000), '\u2212₹1,250');
    // A long sign makes way for the number.
    expect(format('CHF', 'en', 'US').short(1234500), '12.3k');
    expect(
      MoneyFormat(
        'INR',
        const Locale('en', 'IN'),
        isHidden: true,
      ).short(125000),
      hiddenAmount,
    );
    for (final currency in currencies) {
      for (var amount = 1; amount < 1e13; amount = amount * 7 + 3) {
        final text = format(currency, 'en', 'IN').short(amount);
        expect(
          text.length,
          inInclusiveRange(1, 7),
          reason: '$currency $amount',
        );
      }
    }
  });

  test('is the same in every language of India', () {
    for (final language in [
      'en', 'hi', 'mr', 'bn', 'ta', 'te', 'gu', 'kn', 'ml', 'pa', //
    ]) {
      final f = format('INR', language, 'IN');
      expect(f(12345650), '₹1,23,456.50', reason: language);
      expect(f(-5000), '\u2212₹50', reason: language);
      expect(f.whileTyping('1234.5'), '1,234.5', reason: language);
      expect(f.parse('1,23,456.50'), 12345650, reason: language);
    }
    // Some keyboards for Hindi, Bengali and Tamil type their own digits.
    final f = format('INR', 'hi', 'IN');
    expect(f.parse('१,२३४'), 123400);
    expect(f.withMarks('১২৩৪'), '1,234');
    expect(f.parse('௧௨'), 1200);
    expect(format('USD', 'hi', 'US')(12345600), r'$123,456');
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
          f.parse(f.plain(amount)),
          amount,
          reason: '$currency $language-$country ${f.plain(amount)}',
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

  group('the currency to start with', () {
    const us = Locale('en', 'US');
    Place place({String? zone, String? country}) =>
        (timeZone: zone, country: country);

    test('is rupees in India, whatever the language', () {
      expect(currencyFor(us, place: place(zone: 'Asia/Kolkata')), 'INR');
      expect(
        currencyFor(
          us,
          place: place(zone: 'Asia/Calcutta', country: 'us'),
        ),
        'INR',
      );
      expect(currencyFor(us, place: place(country: 'in')), 'INR');
      expect(currencyFor(const Locale('en', 'IN')), 'INR');
      expect(currencyFor(const Locale('hi')), 'INR');
    });

    test('follows the place elsewhere', () {
      Place at(String country) => place(zone: 'Europe/Paris', country: country);
      expect(currencyFor(us, place: at('fr')), 'EUR');
      expect(currencyFor(us, place: at('gb')), 'GBP');
      expect(currencyFor(const Locale('en', 'IN'), place: at('ae')), 'AED');
      expect(currencyFor(us, place: place(zone: 'America/New_York')), 'USD');
      expect(currencyFor(const Locale('es', 'AR')), 'ARS');
      expect(currencyFor(const Locale('ru', 'RU'), place: at('ru')), 'RUB');
      expect(currencyFor(us, place: at('ec')), 'USD');
      expect(currencyFor(us, place: at('me')), 'EUR');
      expect(currencyFor(us, place: at('')), 'USD');
    });

    test('is rupees when nothing is known', () {
      expect(currencyFor(const Locale('xx', 'YY')), 'INR');
      expect(currencyFor(const Locale('en')), 'INR');
      expect(currencies.first, 'INR');
      expect(currencies.toSet(), hasLength(currencies.length));
    });
  });

  test('deleting a digit never makes an amount a hundred times smaller', () {
    for (final (currency, locale) in [
      ('INR', const Locale('en', 'IN')),
      ('EUR', const Locale('de', 'DE')),
      ('CHF', const Locale('de', 'CH')),
      ('INR', const Locale('mr', 'IN')),
      ('USD', const Locale('en', 'US')),
    ]) {
      final f = MoneyFormat(currency, locale);
      for (final whole in [5000, 12500, 125000, 10000000]) {
        final text = f.plain(whole * 100);
        final field = AmountGrouping(f).formatEditUpdate(
          TextEditingValue(text: text),
          TextEditingValue(text: text.substring(0, text.length - 1)),
        );
        expect(
          f.parse(field.text),
          whole * 10,
          reason: '$currency $locale $text',
        );
      }
      expect(f.parse(f.plain(-1234567)), -1234567);
    }
  });
}
