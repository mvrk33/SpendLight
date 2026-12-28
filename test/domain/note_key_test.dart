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

  test('a dot below is the same on every keyboard', () {
    expect(noteKey('स\u095Eर'), noteKey('स\u092B\u093Cर'));
    // A vowel around its letter, in one sign or two.
    expect(noteKey('ப\u0BC7\u0BBEன்'), noteKey('ப\u0BCBன்'));
    expect(noteKey('தேநீர் 2'), 'தேநீர்');
  });

  test('names of bills are found in notes', () {
    for (final (a, b, expected) in [
      ('बिजली का बिल', 'बिजली', NameMatch.exact),
      ('Bijli ka bill', 'bijli', NameMatch.exact),
      ('स्कूल की फ़ीस', 'स्कूल फीस', NameMatch.exact),
      ('जियो इंटरनेट', 'इंटरनेट', NameMatch.partly),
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
