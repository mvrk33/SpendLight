import 'dart:ui' show Locale;

import 'package:intl/intl.dart';
import 'package:intl/number_symbols.dart';
import 'package:intl/number_symbols_data.dart';

import '../l10n/app_localizations.dart';
import 'dates.dart';

/// Every language that is here or planned, in its own script, so that it can be
/// found by somebody who reads no other. One is offered as soon as its texts are
/// in `lib/l10n`.
const languageNames = {
  'en': 'English',
  'hi': 'हिन्दी',
  'mr': 'मराठी',
  'bn': 'বাংলা',
  'ta': 'தமிழ்',
  'te': 'తెలుగు',
  'gu': 'ગુજરાતી',
  'kn': 'ಕನ್ನಡ',
  'ml': 'മലയാളം',
  'pa': 'ਪੰਜਾਬੀ',
};

/// Those that the app speaks now, in the order of [languageNames]. Flutter lists
/// them by the alphabet, which has Bengali before English.
final spokenLanguages = [
  for (final language in languageNames.keys)
    if (Texts.supportedLocales.contains(Locale(language))) language,
];

/// The language of the words, together with the region that dates are written
/// for. English until another one is chosen, whatever the phone speaks.
Locale appLocale({required String? chosen, required String? country}) {
  final language = spokenLanguages.contains(chosen)
      ? chosen
      : spokenLanguages.first;
  final regions = dateRegions.where((r) => r.languageCode == language);
  return regions.firstWhere(
    (region) => region.countryCode == country,
    orElse: () => regions.first,
  );
}

/// Marathi and Bengali have digits of their own, also in the calendar of
/// Flutter. People in India read amounts and dates with 0 to 9, so the app
/// writes nothing else in any of its languages.
void writePlainDigits() {
  for (final language in languageNames.keys) {
    DateFormat.useNativeDigitsByDefaultFor(language, false);
    final symbols = numberFormatSymbols[language];
    if (symbols == null || symbols.ZERO_DIGIT == '0') continue;
    numberFormatSymbols[language] = NumberSymbols(
      NAME: symbols.NAME,
      DECIMAL_SEP: symbols.DECIMAL_SEP,
      GROUP_SEP: symbols.GROUP_SEP,
      PERCENT: symbols.PERCENT,
      ZERO_DIGIT: '0',
      PLUS_SIGN: symbols.PLUS_SIGN,
      MINUS_SIGN: symbols.MINUS_SIGN,
      EXP_SYMBOL: symbols.EXP_SYMBOL,
      PERMILL: symbols.PERMILL,
      INFINITY: symbols.INFINITY,
      NAN: symbols.NAN,
      DECIMAL_PATTERN: symbols.DECIMAL_PATTERN,
      SCIENTIFIC_PATTERN: symbols.SCIENTIFIC_PATTERN,
      PERCENT_PATTERN: symbols.PERCENT_PATTERN,
      CURRENCY_PATTERN: symbols.CURRENCY_PATTERN,
      DEF_CURRENCY_CODE: symbols.DEF_CURRENCY_CODE,
    );
  }
}
