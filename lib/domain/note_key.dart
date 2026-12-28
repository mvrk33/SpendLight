/// Tells whether two notes or names mean the same thing. Plain comparing: no
/// guessing, no list of names.
library;

import 'indian_letters.dart';

final _joiners = RegExp('[\u200C\u200D]');
final _between = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);
final _digitsOnly = RegExp(r'^\p{N}+$', unicode: true);

/// Notes with the same key are the same: "Chai!", "chai " and "CHAI 2". Empty
/// when the note says nothing.
String noteKey(String note) =>
    _words(note).where((word) => !_digitsOnly.hasMatch(word)).join(' ');

/// Like [noteKey], but numbers count: "Hotel 1" is not "Hotel 2".
String nameKey(String name) => _words(name).join(' ');

Iterable<String> _words(String text) => dotsApart(text.toLowerCase())
    // Invisible, and used inside words of Hindi, Malayalam and others.
    .replaceAll(_joiners, '')
    .split(_between)
    .where((word) => word.isNotEmpty);

const _fillers = {
  'bill', 'bills', 'payment', 'paid', 'monthly', 'month', 'fee', 'fees', //
  'charges', 'expense', 'the', 'for', 'and', 'to', 'of',
  'बिल', 'भुगतान', 'फीस', 'शुल्क', 'खर्च', 'महीने', 'मासिक', 'का', 'की', 'के',
  'और', 'फी', 'বিল', 'ফি', 'பில்', 'கட்டணம்', 'బిల్లు', 'ఫీజు', 'બિલ', 'ફી', //
  'ಬಿಲ್',
  'ಶುಲ್ಕ',
  'ബില്',
  'ഫീസ്',
  'ਬਿਲ',
  'ਫੀਸ',
  'bhugtan',
  'kharch',
  'kharcha',
  'mahine',
  'ka',
  'ki',
  'ke',
  'aur',
};

Set<String> _plainWords(String text) =>
    plainLetters(noteKey(text))
        .split(' ')
        .where((word) => word.isNotEmpty && !_fillers.contains(word))
        .toSet();

enum NameMatch { none, partly, exact }

/// "Internet bill" and "internet" are the same. "Jio internet" and "Internet"
/// probably are.
NameMatch matchNames(String a, String b) {
  final one = _plainWords(a);
  final other = _plainWords(b);
  if (one.isEmpty || other.isEmpty) return NameMatch.none;
  final (short, long) = one.length <= other.length
      ? (one, other)
      : (other, one);
  if (!long.containsAll(short)) return NameMatch.none;
  return short.length == long.length ? NameMatch.exact : NameMatch.partly;
}
