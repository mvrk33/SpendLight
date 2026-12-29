import 'dart:ui' show Locale;

import 'package:intl/intl.dart';
import 'package:intl/number_symbols.dart';

import '../domain/indian_letters.dart';
import '../domain/money.dart';

/// Shown in place of every amount while they are hidden.
const hiddenAmount = '\u2022\u2022\u2022\u2022';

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
    // expect 1,00,000 for rupees. The languages of India have the same marks and
    // the sign in front, although their own data says otherwise for some.
    if (_ofIndia.contains(locale.languageCode)) {
      name = 'en_${locale.countryCode ?? 'IN'}';
      if (currency == 'INR' || !NumberFormat.localeExists(name)) name = 'en_IN';
    } else if (currency == 'INR' && locale.languageCode == 'en') {
      name = 'en_IN';
    }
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
  String get groupSeparator => _symbols.GROUP_SEP;

  /// With the currency sign. Decimals are left out when they are all zero.
  String call(int minor) {
    if (isHidden) return hiddenAmount;
    final text = _template.replaceFirst(
      _symbols.ZERO_DIGIT,
      plain(minor.abs()),
    );
    return minor < 0 ? '\u2212$text' : text;
  }

  /// One whole unit of the currency, such as 100 paise.
  int get wholeUnit => pow10(exponent);

  /// What this region writes before and after the number, for places that draw
  /// the currency sign smaller.
  ({String before, String after}) get signAround {
    final at = _template.indexOf(_symbols.ZERO_DIGIT);
    return (
      before: _template.substring(0, at),
      after: _template.substring(at + _symbols.ZERO_DIGIT.length),
    );
  }

  /// Without the currency sign, for places where it would only repeat, and to
  /// fill in a field.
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

  /// In at most [most] characters, for the capsule at the top of a phone: "₹1.2k"
  /// where "₹12,345" is too long. Rounded down. Empty when even that has no room.
  String short(int minor, {int most = 7}) {
    if (isHidden) return hiddenAmount;
    final whole = minor.abs() ~/ wholeUnit;
    final sign = minor < 0 ? '\u2212' : '';
    var number = _numbers.format(whole);
    for (final (size, letter) in const [
      (1000000000, 'B'),
      (1000000, 'M'),
      (1000, 'k'),
    ]) {
      if (whole < size) continue;
      final tenths = whole * 10 ~/ size;
      final part = tenths % 10 == 0 || tenths >= 1000
          ? ''
          : '$decimalSeparator${_numbers.format(tenths % 10)}';
      number = '${_numbers.format(tenths ~/ 10)}$part$letter';
      break;
    }
    return [
          this(minor),
          '$sign${_template.replaceFirst(_symbols.ZERO_DIGIT, number)}',
          '$sign$number',
        ].where((text) => text.length <= most).firstOrNull ??
        '';
  }

  /// Null when [text] is not a clear amount.
  int? parse(String text) => parseMinor(
    _westernDigits(text),
    exponent: exponent,
    decimalSeparator: decimalSeparator,
    groupSeparator: groupSeparator,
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

  /// Puts the marks between thousands into an amount that is being typed. Null
  /// when [typed] is not just digits, perhaps with decimals.
  String? withMarks(String typed) {
    final sign = typed.startsWith(RegExp('[-\u2212]')) ? typed[0] : '';
    final parts = _westernDigits(typed.substring(sign.length))
        .replaceAll(groupSeparator, '')
        .split(decimalSeparator);
    final isPlain =
        parts.length <= 2 &&
        RegExp(r'^\d{1,15}$').hasMatch(parts.first) &&
        RegExp(r'^\d*$').hasMatch(parts.skip(1).join());
    return isPlain ? '$sign${whileTyping(parts.join('.'))}' : null;
  }

  /// What was typed with the marks of [before], such as those of another
  /// currency, with the marks of this one. Unclear text stays as it is.
  String retyped(String typed, MoneyFormat before) {
    if (before.withMarks(typed) != typed) return typed;
    final plain = typed.replaceAll(before.groupSeparator, '');
    return withMarks(plain) ?? plain;
  }

  static const _ofIndia = {
    'hi', 'mr', 'bn', 'ta', 'te', 'gu', 'kn', 'ml', 'pa', //
  };

  int get _zero => _symbols.ZERO_DIGIT.codeUnitAt(0);

  String _localDigits(String digits) => _zero == 0x30
      ? digits
      : String.fromCharCodes([
          for (final unit in digits.codeUnits) unit - 0x30 + _zero,
        ]);

  String _westernDigits(String text) => _zero == 0x30
      ? plainDigits(text)
      : String.fromCharCodes([
          for (final unit in text.codeUnits)
            unit >= _zero && unit <= _zero + 9 ? unit - _zero + 0x30 : unit,
        ]);
}

/// Where the phone is, as far as it tells without asking for permission.
typedef Place = ({String? timeZone, String? country});

/// The currency to start with. Spendlight is made for India first, so that is
/// rupees unless the phone is clearly somewhere else.
///
/// The language says little: many phones in India are set to US English.
String currencyFor(Locale locale, {Place? place}) {
  if (_indianTimeZones.contains(place?.timeZone)) return _home;
  for (final country in [place?.country, locale.countryCode]) {
    if (country == null || country.length != 2) continue;
    final code = country.toUpperCase();
    for (final MapEntry(key: currency, value: countries)
        in _countriesOf.entries) {
      if (countries.contains(code)) return currency;
    }
  }
  return _home;
}

const _home = 'INR';

const _indianTimeZones = {'Asia/Kolkata', 'Asia/Calcutta'};

/// Every currency in use, and the countries that use it. Rupees first, then by
/// name.
const _countriesOf = {
  'INR': 'IN',
  'AED': 'AE',
  'AFN': 'AF',
  'ALL': 'AL',
  'AMD': 'AM',
  'AOA': 'AO',
  'ARS': 'AR',
  'AUD': 'AU CC CX HM KI NF NR TV',
  'AWG': 'AW',
  'AZN': 'AZ',
  'BAM': 'BA',
  'BBD': 'BB',
  'BDT': 'BD',
  'BHD': 'BH',
  'BIF': 'BI',
  'BMD': 'BM',
  'BND': 'BN',
  'BOB': 'BO',
  'BRL': 'BR',
  'BSD': 'BS',
  'BTN': 'BT',
  'BWP': 'BW',
  'BYN': 'BY',
  'BZD': 'BZ',
  'CAD': 'CA',
  'CDF': 'CD',
  'CHF': 'CH LI',
  'CLP': 'CL',
  'CNY': 'CN',
  'COP': 'CO',
  'CRC': 'CR',
  'CUP': 'CU',
  'CVE': 'CV',
  'CZK': 'CZ',
  'DJF': 'DJ',
  'DKK': 'DK FO GL',
  'DOP': 'DO',
  'DZD': 'DZ',
  'EGP': 'EG',
  'ERN': 'ER',
  'ETB': 'ET',
  'EUR': 'AD AT AX BE BG BL CY DE EE ES FI FR GF GP GR HR IE IT LT LU LV MC ME MF MQ MT NL PM PT RE SI SK SM TF VA XK YT',
  'FJD': 'FJ',
  'FKP': 'FK',
  'GBP': 'GB GG GS IM JE',
  'GEL': 'GE',
  'GHS': 'GH',
  'GIP': 'GI',
  'GMD': 'GM',
  'GNF': 'GN',
  'GTQ': 'GT',
  'GYD': 'GY',
  'HKD': 'HK',
  'HNL': 'HN',
  'HTG': 'HT',
  'HUF': 'HU',
  'IDR': 'ID',
  'ILS': 'IL PS',
  'IQD': 'IQ',
  'IRR': 'IR',
  'ISK': 'IS',
  'JMD': 'JM',
  'JOD': 'JO',
  'JPY': 'JP',
  'KES': 'KE',
  'KGS': 'KG',
  'KHR': 'KH',
  'KMF': 'KM',
  'KPW': 'KP',
  'KRW': 'KR',
  'KWD': 'KW',
  'KYD': 'KY',
  'KZT': 'KZ',
  'LAK': 'LA',
  'LBP': 'LB',
  'LKR': 'LK',
  'LRD': 'LR',
  'LSL': 'LS',
  'LYD': 'LY',
  'MAD': 'EH MA',
  'MDL': 'MD',
  'MGA': 'MG',
  'MKD': 'MK',
  'MMK': 'MM',
  'MNT': 'MN',
  'MOP': 'MO',
  'MRU': 'MR',
  'MUR': 'MU',
  'MVR': 'MV',
  'MWK': 'MW',
  'MXN': 'MX',
  'MYR': 'MY',
  'MZN': 'MZ',
  'NAD': 'NA',
  'NGN': 'NG',
  'NIO': 'NI',
  'NOK': 'BV NO SJ',
  'NPR': 'NP',
  'NZD': 'CK NU NZ PN TK',
  'OMR': 'OM',
  'PAB': 'PA',
  'PEN': 'PE',
  'PGK': 'PG',
  'PHP': 'PH',
  'PKR': 'PK',
  'PLN': 'PL',
  'PYG': 'PY',
  'QAR': 'QA',
  'RON': 'RO',
  'RSD': 'RS',
  'RUB': 'RU',
  'RWF': 'RW',
  'SAR': 'SA',
  'SBD': 'SB',
  'SCR': 'SC',
  'SDG': 'SD',
  'SEK': 'SE',
  'SGD': 'SG',
  'SHP': 'SH',
  'SLE': 'SL',
  'SOS': 'SO',
  'SRD': 'SR',
  'SSP': 'SS',
  'STN': 'ST',
  'SYP': 'SY',
  'SZL': 'SZ',
  'THB': 'TH',
  'TJS': 'TJ',
  'TMT': 'TM',
  'TND': 'TN',
  'TOP': 'TO',
  'TRY': 'TR',
  'TTD': 'TT',
  'TWD': 'TW',
  'TZS': 'TZ',
  'UAH': 'UA',
  'UGX': 'UG',
  'USD': 'AS BQ EC FM GU IO MH MP PR PW SV TC TL UM US VG',
  'UYU': 'UY',
  'UZS': 'UZ',
  'VES': 'VE',
  'VND': 'VN',
  'VUV': 'VU',
  'WST': 'WS',
  'XAF': 'CF CG CM GA GQ TD',
  'XCD': 'AG AI DM GD KN LC MS VC',
  'XCG': 'CW SX',
  'XOF': 'BF BJ CI GW ML NE SN TG',
  'XPF': 'NC PF WF',
  'YER': 'YE',
  'ZAR': 'ZA',
  'ZMW': 'ZM',
  'ZWG': 'ZW',
};

final currencies = _countriesOf.keys.toList(growable: false);
