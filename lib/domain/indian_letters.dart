/// Letters of India that are written in more than one way.
library;

/// Letters of Hindi, Marathi, Bengali, Punjabi and Odia that are one sign on
/// some keyboards, and a letter with a dot of its own on others.
const _dotted = {
  '\u0931': '\u0930\u093C',
  '\u0958': '\u0915\u093C',
  '\u0959': '\u0916\u093C',
  '\u095A': '\u0917\u093C',
  '\u095B': '\u091C\u093C',
  '\u095C': '\u0921\u093C',
  '\u095D': '\u0922\u093C',
  '\u095E': '\u092B\u093C',
  '\u095F': '\u092F\u093C',
  '\u09DC': '\u09A1\u09BC',
  '\u09DD': '\u09A2\u09BC',
  '\u09DF': '\u09AF\u09BC',
  '\u0A33': '\u0A32\u0A3C',
  '\u0A36': '\u0A38\u0A3C',
  '\u0A59': '\u0A16\u0A3C',
  '\u0A5A': '\u0A17\u0A3C',
  '\u0A5B': '\u0A1C\u0A3C',
  '\u0A5E': '\u0A2B\u0A3C',
  '\u0B5C': '\u0B21\u0B3C',
  '\u0B5D': '\u0B22\u0B3C',
};

/// Vowels around a letter, which are one sign or two. The longest ones first.
const _vowels = {
  // Marathi
  '\u0905\u0945': '\u0972',
  // Bengali
  '\u09C7\u09BE': '\u09CB',
  '\u09C7\u09D7': '\u09CC',
  // Tamil
  '\u0B92\u0BD7': '\u0B94',
  '\u0BC6\u0BBE': '\u0BCA',
  '\u0BC7\u0BBE': '\u0BCB',
  '\u0BC6\u0BD7': '\u0BCC',
  // Telugu
  '\u0C46\u0C56': '\u0C48',
  // Kannada
  '\u0CC6\u0CC2\u0CD5': '\u0CCB',
  '\u0CCA\u0CD5': '\u0CCB',
  '\u0CC6\u0CC2': '\u0CCA',
  '\u0CBF\u0CD5': '\u0CC0',
  '\u0CC6\u0CD5': '\u0CC7',
  '\u0CC6\u0CD6': '\u0CC8',
  // Malayalam
  '\u0D46\u0D3E': '\u0D4A',
  '\u0D47\u0D3E': '\u0D4B',
  '\u0D46\u0D57': '\u0D4C',
};

/// Letters at the end of a word of Malayalam. Older keyboards write them as the
/// usual letter, with a sign that it has no vowel.
const _endings = {
  '\u0D7A': '\u0D23\u0D4D',
  '\u0D7B': '\u0D28\u0D4D',
  '\u0D7C': '\u0D30\u0D4D',
  '\u0D7D': '\u0D32\u0D4D',
  '\u0D7E': '\u0D33\u0D4D',
};

final _splitVowels = RegExp(_vowels.keys.join('|'));
final _joinedVowels = RegExp('[${_vowels.values.toSet().join()}]');
final _apartVowels = {
  // The first one counts where there are two ways.
  for (final MapEntry(:key, :value) in _vowels.entries.toList().reversed)
    value: key,
};
final _joinedDots = RegExp('[${_dotted.keys.join()}]');

/// The dot below, and what is left out or mixed up as easily: the moon of
/// Bengali, and the sign of Punjabi that makes a letter long.
final _dots = RegExp('[\u093C\u09BC\u0A3C\u0B3C\u0CBC\u0981\u0A71]');
const _nasals = {'\u0901': '\u0902', '\u0A81': '\u0A82', '\u0A70': '\u0A02'};
final _mixedUp = RegExp('[${_nasals.keys.join()}${_endings.keys.join()}]');

/// The one way to write [text] that others are compared with: each dot as a sign
/// of its own, and each vowel as one.
String dotsApart(String text) => text
    .replaceAllMapped(_joinedDots, (match) => _dotted[match[0]]!)
    .replaceAllMapped(_splitVowels, (match) => _vowels[match[0]]!);

String vowelsApart(String text) =>
    text.replaceAllMapped(_joinedVowels, (match) => _apartVowels[match[0]]!);

String dotsJoined(String text) {
  var result = text;
  for (final MapEntry(key: joined, value: apart) in _dotted.entries) {
    result = result.replaceAll(apart, joined);
  }
  return result;
}

/// For looking [text] up in a list of words, which are all written like this.
/// Many people leave out the dot of सब्ज़ी, and write छुट्टियां for छुट्टियाँ.
String plainLetters(String text) => dotsApart(text)
    .replaceAll(_dots, '')
    .replaceAllMapped(
      _mixedUp,
      (match) => _nasals[match[0]] ?? _endings[match[0]]!,
    );

/// The digits of Hindi, Bengali, Punjabi, Gujarati, Odia, Tamil, Telugu, Kannada
/// and Malayalam as 0 to 9. Some keyboards type them, whatever the app writes.
String plainDigits(String text) => text.replaceAllMapped(
  _digits,
  (match) => '${(match[0]!.codeUnitAt(0) - 0x66) % 0x80}',
);

final _digits = RegExp(
  '[${[for (var block = 0x0900; block <= 0x0D00; block += 0x80) '${String.fromCharCode(block + 0x66)}-${String.fromCharCode(block + 0x6F)}'].join()}]',
);
