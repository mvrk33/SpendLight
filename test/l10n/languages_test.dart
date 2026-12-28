import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/ui/dates.dart';
import 'package:spendlight/ui/languages.dart';
import 'package:spendlight/ui/scripts.dart';

import 'arb_checks.dart';

void main() {
  final english = textsOf('en');
  final others = spokenLanguages.where((language) => language != 'en');

  for (final language in others) {
    group(language, () {
      final texts = textsOf(language)..remove('locale');
      final script = Script.of(language);

      test('has every text, and none that is no longer used', () {
        expect(missing(english, texts), isEmpty);
        expect(notUsed(english, texts), isEmpty);
        expect(untidy(texts), isEmpty);
      });

      test('fills in the same things', () {
        expect(otherPlaceholders(english, texts), isEmpty);
      });

      test('has the forms for none, for one and for many', () {
        expect(otherForms(english, texts), isEmpty);
      });

      test('writes 0 to 9', () => expect(ownDigits(texts), isEmpty));

      test('has only its own letters', () {
        expect(otherLetters(texts, script), isEmpty);
      });

      test('has a font with each of its letters', () {
        expect(notInFonts(texts, script), isEmpty);
      });
    });
  }

  group('the checks', () {
    const original = {
      'a': '{a} {n, plural, =1{1 of {b}} other{{n} of {b}}} {c}',
      'b': '{kind, select, lent{Lent} other{Borrowed}}',
      'c': 'Open Spendlight',
    };
    const good = {
      'a': '{c} {n, plural, =0{கே {b}} =1{1 {b}} other{{n} {b}}} {a}',
      'b': '{kind, select, lent{கே} other{க}}',
      'c': 'Spendlight கே',
    };

    test('read texts the right way', () {
      expect(placeholdersOf(original['a']!), {'a', 'n', 'b', 'c'});
      final choice = choicesOf(original['a']!).single;
      expect((choice.name, choice.kind), ('n', 'plural'));
      expect(choice.forms, {'=1', 'other'});
      expect(wordsOf(good['b']!).trim().split(RegExp(' +')), ['கே', 'க']);
    });

    test('find nothing in a good text', () {
      expect(missing(original, good), isEmpty);
      expect(otherPlaceholders(original, good), isEmpty);
      expect(otherForms(original, good), isEmpty);
      expect(ownDigits(good), isEmpty);
      expect(otherLetters(good, Script.tamil), isEmpty);
      expect(notInFonts(good, Script.tamil), isEmpty);
    });

    test('find what is wrong', () {
      expect(missing(original, {...good}..remove('b')), ['b']);
      expect(notUsed(original, {...good, 'd': 'க'}), ['d']);
      expect(untidy({'a': 'க '}), ['a']);
      expect(otherPlaceholders(original, {'a': '{a} {b} {n}'}), ['a']);
      expect(
        otherForms(original, {
          // Without a form for none, and without "lent".
          'a': '{c} {n, plural, =1{1 {b}} other{{n} {b}}} {a}',
          'b': '{kind, select, other{க}}',
        }),
        ['a', 'b'],
      );
      expect(
        otherForms(
          {'a': '{day, select, 1{1st} other{{day}th}}'},
          {'a': '{day}'},
        ),
        isEmpty,
      );
      expect(ownDigits({'a': '௧'}), ['a']);
      // A letter of Malayalam that looks alike, and a word left in English.
      expect(
        otherLetters({'a': 'കே', 'b': 'கே open', 'c': 'கே'}, Script.tamil),
        ['a', 'b'],
      );
      expect(notInFonts({'a': 'கேക'}, Script.tamil), {'ക'});
    });
  });

  test('each script has a font of its own with its letters', () {
    const samples = {
      'hi': 'क़ज़्ज्ञ।',
      'mr': 'ळऱ्‍हॲऑ',
      'bn': 'ড়ৎংঃঁ৳।',
      'pa': 'ੜੰੱਖ਼।',
      'gu': 'ળૉઁ',
      'ta': 'ழ்ஜஷஸஹௌ',
      'te': 'ఱఁౌై',
      'kn': 'ಳೋೌಂ',
      'ml': 'ൻൽർൾൺഴ',
    };
    expect({...samples.keys, 'en'}, languageNames.keys.toSet());
    for (final MapEntry(key: language, value: letters) in samples.entries) {
      final script = Script.of(language);
      expect(script, isNot(Script.latin));
      expect(charactersOf(script.fonts), containsAll(letters.runes.toSet()));
      expect(
        charactersOf(script.fonts),
        containsAll(languageNames[language]!.runes.toSet()),
      );
    }
    final built = File('pubspec.yaml').readAsStringSync();
    for (final font in Script.values.expand((script) => script.fonts)) {
      expect(built, contains('- family: $font\n'));
    }
  });

  // "किराया" becomes "किराये" before "का" and the like, which no text can do
  // with a name that somebody typed. After a colon or in quotes it can stay.
  test('Hindi never bends a name', () {
    final bent = RegExp(
      r'\{(name|goal|bill|note|category)\} (का|के|की|को|में|से) ',
    );
    expect([
      for (final MapEntry(:key, :value) in textsOf('hi').entries)
        if (bent.hasMatch('$value ')) key,
    ], isEmpty);
  });

  test('every language has a name and a region for its dates', () {
    expect(
      dateRegions.map((region) => region.languageCode).toSet(),
      languageNames.keys.toSet(),
    );
    // None is lost because it has no name here.
    expect(spokenLanguages, hasLength(Texts.supportedLocales.length));
    // Also when Bengali is there, which comes first in the alphabet.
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
    Locale of(String? chosen, {String? country = 'IN'}) =>
        appLocale(chosen: chosen, country: country);
    const english = Locale('en', 'IN');
    const hindi = Locale('hi', 'IN');

    test('is English until one is chosen', () {
      expect(of(null), english);
      expect(of(null, country: 'US'), const Locale('en', 'US'));
      expect(of(null, country: null), english);
      // From a newer version of the app, or without its texts.
      expect(of('xx'), english);
      for (final language in languageNames.keys) {
        if (!spokenLanguages.contains(language)) expect(of(language), english);
      }
    });

    test('is the chosen one, with the region of the phone', () {
      expect(of('hi'), hindi);
      expect(of('en', country: 'US'), const Locale('en', 'US'));
      expect(of('hi', country: 'US'), hindi);
    });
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
