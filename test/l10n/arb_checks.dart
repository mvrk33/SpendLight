/// What is true for the texts of every language, without knowing any of them.
/// Each check gives the keys that break it.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:spendlight/ui/scripts.dart';
import 'package:spendlight/ui/text_styles.dart';

typedef ArbTexts = Map<String, String>;

ArbTexts textsOf(String language) =>
    readArb(File('lib/l10n/app_$language.arb').readAsStringSync());

ArbTexts readArb(String source) => {
  for (final MapEntry(:key, :value)
      in (jsonDecode(source) as Map<String, Object?>).entries)
    if (!key.startsWith('@')) key: value! as String,
};

/// Texts that the search reads, which knows both ways to type.
const _forSearch = {'searchOver', 'searchUnder'};

/// The parts of a text in braces that stand in no other ones.
List<String> partsOf(String text) {
  final parts = <String>[];
  var depth = 0;
  var start = 0;
  for (var i = 0; i < text.length; i++) {
    if (text[i] == '{' && depth++ == 0) start = i + 1;
    if (text[i] == '}' && --depth == 0) parts.add(text.substring(start, i));
  }
  if (depth != 0) throw FormatException('Braces do not match', text);
  return parts;
}

final _choice = RegExp(r'^\s*(\w+)\s*,\s*(plural|select)\s*,', dotAll: true);

/// The names that a text fills in, also within its plurals.
Set<String> placeholdersOf(String text) => {
  for (final part in partsOf(text))
    if (_choice.firstMatch(part) case final choice?) ...[
      choice[1]!,
      for (final form in partsOf(part.substring(choice.end)))
        ...placeholdersOf(form),
    ] else
      part.trim(),
};

typedef Choice = ({String name, String kind, Set<String> forms});

/// Every choice in a text, also one within another.
List<Choice> choicesOf(String text) => [
  for (final part in partsOf(text))
    if (_choice.firstMatch(part) case final choice?) ...[
      (
        name: choice[1]!,
        kind: choice[2]!,
        forms: {
          for (final form in RegExp(
            r'(=\d+|\w+)\s*\{',
          ).allMatches(_withoutForms(part.substring(choice.end))))
            form[1]!,
        },
      ),
      for (final form in partsOf(part.substring(choice.end)))
        ...choicesOf(form),
    ],
];

/// Empties the braces, so that only the names of the forms are left.
String _withoutForms(String forms) {
  for (final form in partsOf(forms)) {
    forms = forms.replaceFirst('{$form}', '{}');
  }
  return forms;
}

/// The words of a text that somebody reads, without names of placeholders.
String wordsOf(String text) {
  final words = StringBuffer();
  var rest = text;
  for (final part in partsOf(text)) {
    final start = rest.indexOf('{$part}');
    words.write('${rest.substring(0, start)} ');
    rest = rest.substring(start + part.length + 2);
    if (_choice.firstMatch(part) case final choice?) {
      for (final form in partsOf(part.substring(choice.end))) {
        words.write('${wordsOf(form)} ');
      }
    }
  }
  return (words..write(rest)).toString();
}

List<String> missing(ArbTexts english, ArbTexts texts) => [
  for (final key in english.keys)
    if (!texts.containsKey(key)) key,
];

List<String> notUsed(ArbTexts english, ArbTexts texts) => [
  for (final key in texts.keys)
    if (!english.containsKey(key)) key,
];

List<String> untidy(ArbTexts texts) => [
  for (final MapEntry(:key, :value) in texts.entries)
    if (value.trim() != value || value.isEmpty) key,
];

List<String> _where(
  ArbTexts english,
  ArbTexts texts,
  bool Function(String original, String text) isWrong,
) => [
  for (final MapEntry(:key, :value) in texts.entries)
    if (english[key] case final original? when isWrong(original, value)) key,
];

List<String> otherPlaceholders(ArbTexts english, ArbTexts texts) =>
    _where(english, texts, (original, text) {
      final wanted = placeholdersOf(original);
      final found = placeholdersOf(text);
      return wanted.length != found.length || !found.containsAll(wanted);
    });

/// Most languages of India count nothing like one thing, so without a form for
/// it an empty phone would hold "1 month". More forms than in English are fine.
/// The one for one thing can be left out where the noun stays the same, as in
/// Bengali, and so can the endings of 1st and 2nd.
List<String> otherForms(ArbTexts english, ArbTexts texts) =>
    _where(english, texts, (original, text) {
      final found = choicesOf(text);
      final wanted = choicesOf(original);
      return found.any(
            (choice) =>
                !choice.forms.contains('other') ||
                choice.kind == 'plural' && !choice.forms.contains('=0') ||
                !wanted.any(
                  (other) =>
                      other.name == choice.name && other.kind == choice.kind,
                ),
          ) ||
          wanted.any(
            (choice) =>
                !_isEnding(choice) &&
                !found.any(
                  (other) =>
                      other.name == choice.name &&
                      other.kind == choice.kind &&
                      other.forms.containsAll({...choice.forms}..remove('=1')),
                ),
          );
    });

bool _isEnding(Choice choice) =>
    choice.kind == 'select' &&
    choice.forms.every((form) => form == 'other' || int.tryParse(form) != null);

final _ownDigits = RegExp(r'(?![0-9])\p{Nd}', unicode: true);

List<String> ownDigits(ArbTexts texts) => [
  for (final MapEntry(:key, :value) in texts.entries)
    if (value.contains(_ownDigits)) key,
];

/// The letters of each script. The signs that end a sentence are shared.
const _blocks = {
  Script.devanagari: '\u0900-\u0963\u0966-\u097F',
  Script.bengali: '\u0980-\u09FF',
  Script.gurmukhi: '\u0A00-\u0A7F',
  Script.gujarati: '\u0A80-\u0AFF',
  Script.tamil: '\u0B80-\u0BFF',
  Script.telugu: '\u0C00-\u0C7F',
  Script.kannada: '\u0C80-\u0CFF',
  Script.malayalam: '\u0D00-\u0D7F',
};

/// Names that nobody translates, or that people in India say in English.
final _names = RegExp(
  r'\b(?:Spendlight|Event Counter|GitHub|Google|Android|AutoPay|DELETE|UPI|EMI|PIN|PDF|CSV|'
  r'MIT|MB|2F6B5E|Widgets)\b',
);

/// Texts with a letter of another script, or with a word left in English.
List<String> otherLetters(ArbTexts texts, Script script) {
  final own = _blocks[script]!;
  final other = RegExp('(?![$own])[\\p{L}\\p{M}]', unicode: true);
  return [
    for (final MapEntry(:key, :value) in texts.entries)
      if (!_forSearch.contains(key) &&
          wordsOf(value).replaceAll(_names, '').contains(other))
        key,
  ];
}

/// The characters that one of [fonts] can draw, by the names of `pubspec.yaml`,
/// in each of its weights.
Set<int> charactersOf(Iterable<String> fonts) => {
  for (final font in fonts)
    ...fontFiles(font)
        .map((file) => _charactersIn(File(file).readAsBytesSync()))
        .reduce((a, b) => a.intersection(b)),
};

/// The files of [font]. Some have one for each weight, the others one for all.
List<String> fontFiles(String font) => [
  if (font.startsWith(fontName))
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/$font-$weight.ttf'
  else
    'assets/fonts/$font.ttf',
];

/// Reads the table of a font that says which shape a character has.
Set<int> _charactersIn(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final tables = data.getUint16(4);
  for (var i = 0; i < tables; i++) {
    final entry = 12 + 16 * i;
    if (latin1.decode(bytes.sublist(entry, entry + 4)) != 'cmap') continue;
    final cmap = data.getUint32(entry + 8);
    final found = <int>{};
    for (var k = 0; k < data.getUint16(cmap + 2); k++) {
      final table = cmap + data.getUint32(cmap + 4 + 8 * k + 4);
      // All characters of these fonts are in this kind of table.
      if (data.getUint16(table) != 4) continue;
      final count = data.getUint16(table + 6) ~/ 2;
      for (var part = 0; part < count; part++) {
        final last = data.getUint16(table + 14 + 2 * part);
        final first = data.getUint16(table + 16 + 2 * count + 2 * part);
        if (first == 0xFFFF) continue;
        found.addAll([for (var code = first; code <= last; code++) code]);
      }
    }
    return found;
  }
  throw const FormatException('Not a font');
}

/// Characters that no font of the app has.
Set<String> notInFonts(ArbTexts texts, Script script) {
  final known = charactersOf([fontName, ...script.fonts]);
  return {
    for (final text in texts.values)
      for (final code in wordsOf(text).runes)
        if (code != 0x0A && !known.contains(code)) String.fromCharCode(code),
  };
}
