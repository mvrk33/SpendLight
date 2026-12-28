/// Letters of India that are written in more than one way.
library;

/// Letters of Hindi, Bengali, Punjabi and Odia that are one sign on some
/// keyboards, and a letter with a dot of its own on others.
const _dotted = {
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

final _joinedDots = RegExp('[${_dotted.keys.join()}]');
final _dots = RegExp('[\u093C\u09BC\u0A3C\u0B3C]');

String dotsApart(String text) =>
    text.replaceAllMapped(_joinedDots, (match) => _dotted[match[0]]!);

String dotsJoined(String text) {
  var result = text;
  for (final MapEntry(key: joined, value: apart) in _dotted.entries) {
    result = result.replaceAll(apart, joined);
  }
  return result;
}

/// For looking [text] up in a list of words, which are all written like this.
/// Many people leave out the dot of सब्ज़ी, and write छुट्टियां for छुट्टियाँ.
String plainLetters(String text) =>
    dotsApart(text).replaceAll(_dots, '').replaceAll('\u0901', '\u0902');

/// The digits of Hindi, Bengali, Punjabi, Gujarati, Odia, Tamil, Telugu, Kannada
/// and Malayalam as 0 to 9. Some keyboards type them, whatever the app writes.
String plainDigits(String text) => text.replaceAllMapped(
  _digits,
  (match) => '${(match[0]!.codeUnitAt(0) - 0x66) % 0x80}',
);

final _digits = RegExp(
  '[${[for (var block = 0x0900; block <= 0x0D00; block += 0x80) '${String.fromCharCode(block + 0x66)}-${String.fromCharCode(block + 0x6F)}'].join()}]',
);
