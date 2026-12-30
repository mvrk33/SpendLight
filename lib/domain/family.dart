/// Whom something is for, as far as the words say so.
library;

import 'indian_letters.dart';
import 'note_key.dart';

typedef Somebody = ({String id, String name});

/// Somebody in the family, as far as a face shows it.
typedef Face = ({String id, String name, int colour});

/// The one of [family] whose name is in [note]: "medicine papa" is for Papa. Null
/// when nobody is named, or more than one.
String? memberNamed(String note, Iterable<Somebody> family) {
  Set<String> wordsOf(String text) =>
      plainLetters(noteKey(text)).split(' ').where((w) => w.isNotEmpty).toSet();
  final words = wordsOf(note);
  if (words.isEmpty) return null;
  final named = {
    for (final one in family)
      if (wordsOf(one.name) case final name
          when name.isNotEmpty && words.containsAll(name))
        one.id,
  };
  return named.length == 1 ? named.single : null;
}

/// Whom the same thing was for before, the latest first. Twice for somebody else
/// is no habit.
String? memberBefore(Iterable<String?> before) {
  final last = before.take(2).toList();
  return last.isEmpty || last.toSet().length > 1 ? null : last.first;
}
