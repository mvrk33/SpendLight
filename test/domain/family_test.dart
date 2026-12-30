import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/family.dart';

void main() {
  const family = [
    (id: 'p', name: 'Papa'),
    (id: 'd', name: 'Diya'),
    (id: 'r', name: 'Ravi Kumar'),
  ];

  test('whoever is named in the words is meant', () {
    for (final (note, who) in [
      ('medicine papa', 'p'),
      ('PAPA doctor', 'p'),
      ("papa's tablets", 'p'),
      ('diya school bag', 'd'),
      ('ravi kumar shoes', 'r'),
      ('kumar store', null),
      ('papaya', null),
      ('papa and diya ice cream', null),
      ('', null),
    ]) {
      expect(memberNamed(note, family), who, reason: note);
    }
  });

  test('the same as before is a habit only when it does not change', () {
    expect(memberBefore(['p']), 'p');
    expect(memberBefore(['p', 'p', 'd']), 'p');
    expect(memberBefore(['p', 'd']), isNull);
    expect(memberBefore([null, 'p']), isNull);
    expect(memberBefore([]), isNull);
  });
}
