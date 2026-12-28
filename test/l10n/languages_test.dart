import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/languages.dart';

Map<String, String> _textsOf(String language) => {
  for (final MapEntry(:key, :value) in (jsonDecode(
    File('lib/l10n/app_$language.arb').readAsStringSync(),
  ) as Map<String, Object?>).entries)
    if (!key.startsWith('@')) key: value! as String,
};

/// The parts of a text in braces that stand in no other ones.
List<String> _partsOf(String text) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var i = 0; i < text.length; i++) {
    if (text[i] == '{' && depth++ == 0) start = i + 1;
    if (text[i] == '}' && --depth == 0) parts.add(text.substring(start, i));
  }
  expect(depth, 0, reason: text);
  return parts;
}

final _choice = RegExp(r'^\s*(\w+)\s*,\s*(plural|select)\s*,', dotAll: true);

/// The names that a text fills in, also within its plurals.
Set<String> _placeholders(String text) => {
  for (final part in _partsOf(text))
    if (_choice.firstMatch(part) case final choice?) ...[
      choice[1]!,
      for (final form in _partsOf(part.substring(choice.end)))
        ..._placeholders(form),
    ] else
      part.trim(),
};

/// `count: =0 =1 other` for each plural.
List<String> _plurals(String text) => [
  for (final part in _partsOf(text))
    if (_choice.firstMatch(part) case final choice? when choice[2] == 'plural')
      '${choice[1]}: ${[for (final form in RegExp(r'(=\d+|\w+)\s*\{').allMatches(_withoutForms(part.substring(choice.end)))) form[1]].join(' ')}',
];

/// Empties the braces, so that only the names of the forms are left.
String _withoutForms(String forms) {
  for (final form in _partsOf(forms)) {
    forms = forms.replaceFirst('{$form}', '{}');
  }
  return forms;
}

void main() {
  final english = _textsOf('en');
  final others = spokenLanguages.where((language) => language != 'en');

  test('this test reads texts the right way', () {
    const text = '{a} {n, plural, =1{1 of {b}} other{{n} of {b}}} {c}';
    expect(_placeholders(text), {'a', 'n', 'b', 'c'});
    expect(_plurals(text), ['n: =1 other']);
  });

  for (final language in others) {
    group(language, () {
      final texts = _textsOf(language)..remove('locale');

      test('has every text, and none that is no longer used', () {
        expect(english.keys.where((key) => !texts.containsKey(key)), isEmpty);
        expect(texts.keys.where((key) => !english.containsKey(key)), isEmpty);
        expect([
          for (final MapEntry(:key, :value) in texts.entries)
            if (value.trim() != value || value.isEmpty) key,
        ], isEmpty);
      });

      test('fills in the same things', () {
        for (final MapEntry(:key, :value) in texts.entries) {
          if (english[key] case final original?) {
            expect(_placeholders(value), _placeholders(original), reason: key);
          }
        }
      });

      // Hindi and most languages of India count nothing like one thing, so
      // without a form for it an empty phone would hold "1 month".
      test('has the forms for none, for one and for many', () {
        for (final MapEntry(:key, :value) in texts.entries) {
          if (english[key] case final original?) {
            expect(_plurals(value), [
              for (final plural in _plurals(original))
                plural.contains('=0')
                    ? plural
                    : plural.replaceFirst(': ', ': =0 '),
            ], reason: key);
          }
        }
      });

      test('writes 0 to 9', () {
        final digits = RegExp(r'(?![0-9])\p{Nd}', unicode: true);
        expect(texts.values.where((text) => text.contains(digits)), isEmpty);
      });
    });
  }

  test('Hindi has no English sentence left', () {
    final names = RegExp(
      'Spendlight|GitHub|Google|AutoPay|DELETE|UPI|EMI|PIN|CSV|MIT|MB|2F6B5E',
    );
    // Read by the search only, which knows both ways to type.
    const search = {'searchOver', 'searchUnder'};
    expect([
      for (final MapEntry(:key, :value) in _textsOf('hi').entries)
        if (!search.contains(key) &&
            value
                .replaceAll(RegExp(r'\{[^{}]*\}|=\d+|\bplural\b|\bother\b'), '')
                .replaceAll(RegExp(r'\{\w+,'), '')
                .replaceAll(names, '')
                .contains(RegExp('[A-Za-z]')))
          '$key: $value',
    ], isEmpty);
  });

  // "किराया" becomes "किराये" before "का" and the like, which no text can do
  // with a name that somebody typed. After a colon or in quotes it can stay.
  test('Hindi never bends a name', () {
    final bent = RegExp(
      r'\{(name|goal|bill|note|category)\} (का|के|की|को|में|से) ',
    );
    expect([
      for (final MapEntry(:key, :value) in _textsOf('hi').entries)
        if (bent.hasMatch('$value ')) key,
    ], isEmpty);
  });

  test('every language has a name and a region for its dates', () {
    for (final language in spokenLanguages) {
      expect(languageNames, contains(language));
      expect(dateRegions.map((r) => r.languageCode), contains(language));
    }
    expect(spokenLanguages.first, 'en');
    expect(spokenLanguages, contains('hi'));
  });

  test('Android and iOS offer the same languages', () {
    final android = File('android/app/src/main/res/xml/locales_config.xml')
        .readAsStringSync();
    expect([
      for (final m in RegExp('android:name="([^"]+)"').allMatches(android))
        m[1],
    ], unorderedEquals(spokenLanguages));
    expect(
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
      contains('android:localeConfig="@xml/locales_config"'),
    );
    final ios = RegExp(
      r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>',
      dotAll: true,
    ).firstMatch(File('ios/Runner/Info.plist').readAsStringSync())![1]!;
    expect([
      for (final m in RegExp('<string>([^<]+)</string>').allMatches(ios)) m[1],
    ], unorderedEquals(spokenLanguages));
  });

  group('the language of the app', () {
    Locale of(List<Locale> phone, {String? chosen, String? country = 'IN'}) =>
        appLocale(chosen: chosen, phone: phone, country: country);
    const english = Locale('en', 'IN');
    const hindi = Locale('hi', 'IN');

    test('is that of the phone', () {
      expect(of(const [english]), english);
      expect(of(const [hindi, english]), hindi);
      expect(of(const [Locale('hi')]), hindi);
      // Not spoken yet, so the next one the user reads.
      expect(of(const [Locale('ta', 'IN'), hindi, english]), hindi);
      expect(of(const [Locale('fr', 'FR')], country: 'FR'), english);
      expect(of(const []), english);
    });

    test('is the chosen one, with the region of the phone', () {
      expect(of(const [english], chosen: 'hi'), hindi);
      expect(of(const [hindi], chosen: 'en'), english);
      const states = Locale('en', 'US');
      expect(of(const [states], chosen: 'en', country: 'US'), states);
      expect(of(const [states], chosen: 'hi', country: 'US'), hindi);
      // From a newer version of the app.
      expect(of(const [hindi], chosen: 'xx'), hindi);
    });
  });

  test('the language of the phone is not the one chosen for the app', () {
    const english = Locale('en', 'IN');
    const hindi = Locale('hi', 'IN');
    // As Android 13 tells them.
    expect(withoutChosen('hi', const [Locale('hi'), english]), [english]);
    expect(withoutChosen('hi', const [Locale('hi'), hindi]), [hindi]);
    // As older ones do.
    expect(withoutChosen('hi', const [hindi, english]), [hindi, english]);
    expect(withoutChosen(null, const [Locale('hi')]), [const Locale('hi')]);
    expect(withoutChosen('hi', const []), isEmpty);
  });

  test('no language brings digits of its own', () async {
    await initializeDateFormatting();
    writePlainDigits();
    for (final language in languageNames.keys) {
      for (final text in [
        DateFormat.yMMMd(language).format(DateTime.utc(2027, 4, 12)),
        NumberFormat.decimalPattern(language).format(1234567),
        NumberFormat.percentPattern(language).format(0.25),
      ]) {
        expect(
          text.replaceAll(RegExp('[0-9]'), ''),
          isNot(matches(RegExp(r'\p{Nd}', unicode: true))),
          reason: '$language $text',
        );
        expect(text, contains(RegExp('[0-9]')), reason: language);
      }
    }
  });

  test('Hindi puts names and numbers in their place', () {
    final texts = lookupTexts(const Locale('hi'));
    expect(texts.restoreHereSummary(0, 0), '0 महीने, 0 खर्च');
    expect(texts.restoreHereSummary(1, 2), '1 महीना, 2 खर्च');
    expect(texts.billsCount(0), '0 बिल');
    expect(texts.perDay('₹1,236', 19), '19 दिन तक रोज़ ₹1,236');
    expect(texts.reminderDue(1, '15 अप्रैल'), '15 अप्रैल तक 1 बिल चुकाना है');
    expect(texts.reminderDue(3, '15 अप्रैल'), '15 अप्रैल तक 3 बिल चुकाने हैं');
    expect(
      texts.monthly('जिम', '₹1,500', '5'),
      'जिम, हर महीने 5 तारीख के आसपास करीब ₹1,500। इसे बिल बनाएँ?',
    );
  });
}
