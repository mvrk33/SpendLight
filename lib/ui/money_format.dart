import 'dart:ui' show Locale;

import 'package:intl/intl.dart';
import 'package:intl/number_symbols.dart';

import '../domain/money.dart';

/// Shows and reads amounts the way people in the phone's region write them.
class MoneyFormat {
  MoneyFormat._(
    this.currency,
    this._numbers,
    this._template, {
    required this.isHidden,
  }) : exponent = currencyExponent(currency);

  factory MoneyFormat(String currency, Locale locale, {bool isHidden = false}) {
    var name = Intl.canonicalizedLocale(locale.toLanguageTag());
    // English phones in India are often set to US English, but people still
    // expect 1,00,000 for rupees.
    if (currency == 'INR' && locale.languageCode == 'en') name = 'en_IN';
    if (!NumberFormat.localeExists(name)) {
      name = NumberFormat.localeExists(locale.languageCode)
          ? locale.languageCode
          : 'en';
    }
    final numbers = NumberFormat.decimalPattern(name);
    // A formatted zero shows where this region puts the currency sign.
    final template = NumberFormat.simpleCurrency(
      locale: name,
      name: currency,
      decimalDigits: 0,
    ).format(0);
    return MoneyFormat._(currency, numbers, template, isHidden: isHidden);
  }

  final String currency;
  final int exponent;

  /// Shows dots instead of amounts. Fields being edited still show them.
  final bool isHidden;
  final NumberFormat _numbers;
  final String _template;

  NumberSymbols get _symbols => _numbers.symbols;
  String get decimalSeparator => _symbols.DECIMAL_SEP;

  /// With the currency sign. Decimals are left out when they are all zero.
  String call(int minor) {
    if (isHidden) return '\u2022\u2022\u2022\u2022';
    final text = _template.replaceFirst(
      _symbols.ZERO_DIGIT,
      plain(minor.abs()),
    );
    return minor < 0 ? '\u2212$text' : text;
  }

  /// Without the currency sign, for places where it would only repeat.
  String plain(int minor) {
    final size = pow10(exponent);
    final fraction = minor.abs() % size;
    final whole = _numbers.format(minor.abs() ~/ size);
    final sign = minor < 0 ? '\u2212' : '';
    if (fraction == 0) return '$sign$whole';
    final digits = fraction.toString().padLeft(exponent, '0');
    return '$sign$whole$decimalSeparator${_localDigits(digits)}';
  }

  /// Rounded down to whole units, for guides such as an amount per day. Never
  /// use it for a total. Amounts below one unit are shown exactly.
  String roughly(int minor) {
    final size = pow10(exponent);
    return this(minor < size ? minor : minor - minor % size);
  }

  /// What to put in a text field that edits [minor].
  String editable(int minor) => plain(minor);

  /// Null when [text] is not a clear amount.
  int? parse(String text) => parseMinor(
    _westernDigits(text),
    exponent: exponent,
    decimalSeparator: decimalSeparator,
    groupSeparator: _symbols.GROUP_SEP,
  );

  /// Shows an amount while it is typed. [typed] uses `.` for decimals.
  String whileTyping(String typed) {
    if (typed.isEmpty) return _numbers.format(0);
    final parts = typed.split('.');
    final whole = _numbers.format(int.parse(parts[0].isEmpty ? '0' : parts[0]));
    return parts.length == 1
        ? whole
        : '$whole$decimalSeparator${_localDigits(parts[1])}';
  }

  int get _zero => _symbols.ZERO_DIGIT.codeUnitAt(0);

  String _localDigits(String digits) => _zero == 0x30
      ? digits
      : String.fromCharCodes([
          for (final unit in digits.codeUnits) unit - 0x30 + _zero,
        ]);

  String _westernDigits(String text) => _zero == 0x30
      ? text
      : String.fromCharCodes([
          for (final unit in text.codeUnits)
            unit >= _zero && unit <= _zero + 9 ? unit - _zero + 0x30 : unit,
        ]);
}

/// The usual currency for the phone's region.
String currencyFor(Locale locale) {
  // `intl` knows languages rather than countries, so on its own it would offer
  // euros in Argentina.
  final country = locale.countryCode?.toUpperCase();
  if (_currencyOf[country] case final code?) return code;
  if (_euroCountries.contains(country)) return 'EUR';
  try {
    return NumberFormat.simpleCurrency(
          locale: Intl.canonicalizedLocale(locale.toLanguageTag()),
        ).currencyName ??
        'USD';
  } on Object {
    // The region is unknown to intl.
    return 'USD';
  }
}

const _euroCountries = {
  'AT', 'BE', 'BG', 'CY', 'DE', 'EE', 'ES', 'FI', 'FR', 'GR', 'HR', 'IE', //
  'IT', 'LT', 'LU', 'LV', 'MT', 'NL', 'PT', 'SI', 'SK',
};

const _currencyOf = {
  'AE': 'AED', 'AR': 'ARS', 'AU': 'AUD', 'BD': 'BDT', 'BH': 'BHD', //
  'BR': 'BRL', 'CA': 'CAD', 'CH': 'CHF', 'CL': 'CLP', 'CN': 'CNY',
  'CO': 'COP', 'CZ': 'CZK', 'DK': 'DKK', 'EG': 'EGP', 'GB': 'GBP',
  'HK': 'HKD', 'HU': 'HUF', 'ID': 'IDR', 'IL': 'ILS', 'IN': 'INR',
  'JP': 'JPY', 'KE': 'KES', 'KR': 'KRW', 'KW': 'KWD', 'LK': 'LKR',
  'MX': 'MXN', 'MY': 'MYR', 'NG': 'NGN', 'NO': 'NOK', 'NP': 'NPR',
  'NZ': 'NZD', 'OM': 'OMR', 'PE': 'PEN', 'PH': 'PHP', 'PK': 'PKR',
  'PL': 'PLN', 'QA': 'QAR', 'RO': 'RON', 'SA': 'SAR', 'SE': 'SEK',
  'SG': 'SGD', 'TH': 'THB', 'TR': 'TRY', 'TW': 'TWD', 'UA': 'UAH',
  'US': 'USD', 'VN': 'VND', 'ZA': 'ZAR',
};

const commonCurrencies = [
  'AED', 'ARS', 'AUD', 'BDT', 'BHD', 'BRL', 'CAD', 'CHF', 'CLP', 'CNY', //
  'COP', 'CZK', 'DKK', 'EGP', 'EUR', 'GBP', 'HKD', 'HUF', 'IDR', 'ILS',
  'INR', 'JPY', 'KES', 'KRW', 'KWD', 'LKR', 'MXN', 'MYR', 'NGN', 'NOK',
  'NPR', 'NZD', 'OMR', 'PEN', 'PHP', 'PKR', 'PLN', 'QAR', 'RON', 'SAR',
  'SEK', 'SGD', 'THB', 'TRY', 'TWD', 'UAH', 'USD', 'VND', 'ZAR',
];
