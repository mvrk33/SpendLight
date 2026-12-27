import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/note_key.dart';

void main() {
  test('the same note is the same however it is written', () {
    expect(
      {
        for (final n in ['Chai!', 'chai ', 'CHAI 2']) noteKey(n),
      },
      {'chai'},
    );
    expect(noteKey('Coffee, with  Anu'), 'coffee with anu');
    expect(noteKey('123'), isEmpty);
    expect(noteKey(' '), isEmpty);
    // Hindi vowel signs belong to the word, and so do invisible joiners.
    expect(noteKey('किराना दुकान'), 'किराना दुकान');
    expect(noteKey('क्\u200Dषेत्र'), noteKey('क्षेत्र'));
  });

  test('names of bills are found in notes', () {
    for (final (a, b, expected) in [
      ('Internet bill', 'internet', NameMatch.exact),
      ('School fees', 'Paid school', NameMatch.exact),
      ('Jio internet', 'Internet', NameMatch.partly),
      ('Internet', 'Interest', NameMatch.none),
      ('Bill', 'bill', NameMatch.none),
      ('', 'rent', NameMatch.none),
    ]) {
      expect(matchNames(a, b), expected, reason: '$a / $b');
      expect(matchNames(b, a), expected, reason: '$b / $a');
    }
  });
}
