import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/csv_codec.dart';
import 'package:spendlight/domain/csv_import.dart';

void main() {
  List<List<String>> cells(String text) => [
    for (final row in readCsv(text)) row.cells,
  ];

  group('reading and writing', () {
    test('any text comes back the same', () {
      final rows = [
        ['plain', 'with, comma', 'with "quotes"'],
        ['two\nlines', '', ' space'],
        ['semi;colon', 'tab\there', '₹ € 日本'],
        ['=1+1', '-5', '@home'],
      ];
      expect(cells(writeCsv(rows)), rows);
    });

    test('understands other separators, line ends and a byte order mark', () {
      expect(cells('a;b;c\n1;2,5;3\n'), [
        ['a', 'b', 'c'],
        ['1', '2,5', '3'],
      ]);
      expect(cells('\uFEFFa\tb\r\n1\t2\r\n'), [
        ['a', 'b'],
        ['1', '2'],
      ]);
      expect(cells('a,b\r1,2'), [
        ['a', 'b'],
        ['1', '2'],
      ]);
      expect(cells(''), isEmpty);
    });

    test('knows the real line number of every row', () {
      final rows = readCsv('a,b\n"x\ny",1\n\n\nz,2\n');
      expect(rows.map((r) => r.line), [1, 2, 6]);
    });

    test('no cell can run as a formula, and nothing is lost', () {
      for (final text in [
        '=1+1', '+1', '-1', '@SUM(A1)', '\t=1', '\uFF1D1', //
        "'already", "''", 'normal', '',
      ]) {
        final safe = protectText(text);
        expect(safe.startsWith(RegExp('[=+@\t\uFF1D-]')), isFalse);
        expect(restoreText(safe), text);
      }
    });
  });

  group('dates', () {
    test('in the usual ways of writing them', () {
      final day = Day(2027, 4, 12);
      for (final (text, order) in [
        ('2027-04-12', DateOrder.dayFirst),
        ('2027/4/12 18:30', DateOrder.monthFirst),
        ('12/04/2027', DateOrder.dayFirst),
        ('12.4.27', DateOrder.dayFirst),
        ('04-12-2027', DateOrder.monthFirst),
        ('12 Apr 2027', DateOrder.yearFirst),
        ('Apr 12, 2027', DateOrder.yearFirst),
        ('12-April-27', DateOrder.yearFirst),
        ('27-04-12', DateOrder.yearFirst),
        ('2027-04-12T08:00:00Z', DateOrder.yearFirst),
      ]) {
        expect(readDate(text, order), day, reason: text);
      }
    });

    test('impossible ones are refused', () {
      for (final text in ['', '31/02/2027', '2027-13-01', 'today', '12/04']) {
        expect(readDate(text, DateOrder.dayFirst), isNull, reason: text);
      }
    });

    test('the order is worked out from all of them', () {
      expect(guessDateOrder(['2027-04-12']), DateOrder.yearFirst);
      expect(guessDateOrder(['04/12/2027', '13/12/2027']), DateOrder.dayFirst);
      expect(
        guessDateOrder(['04/12/2027', '12/13/2027']),
        DateOrder.monthFirst,
      );
      expect(guessDateOrder(['13/13/2027']), isNull);
      expect(guessDateOrder([]), isNull);
    });
  });

  group('planning an import', () {
    ImportPlan plan(
      String text, {
      SpentSign spent = SpentSign.negative,
      String decimal = '.',
      Map<String, int> existing = const {},
      int exponent = 2,
    }) => ImportPlan.of(
      readCsv(text),
      ImportColumns(
        date: 0,
        amount: 1,
        note: 2,
        category: 3,
        order: DateOrder.dayFirst,
        spent: spent,
        decimal: decimal,
      ),
      exponent: exponent,
      existing: existing,
    );

    test('reads amounts the way banks write them', () {
      final result = plan(
        '1/4/2027,"-1,250.50",A,\n1/4/2027,(20.00),B,\n'
        '1/4/2027,₹ 5,C,\n1/4/2027,12.00-,D,\n1/4/2027,-7.5000,E,\n',
      );
      expect(result.entries.map((e) => (e.amount, e.isIncome)), [
        (125050, false),
        (2000, false),
        (500, true),
        (1200, false),
        (750, false),
      ]);
      expect(
        plan('1/4/2027;-1.250,50;A;', decimal: ',').entries.single.amount,
        125050,
      );
      expect(
        plan('1/4/2027,-1250.00,A,', exponent: 0).entries.single.amount,
        1250,
      );
    });

    test('the sign can mean three things', () {
      const text = '1/4/2027,5,A,\n1/4/2027,-6,B,\n';
      List<bool> income(SpentSign sign) =>
          plan(text, spent: sign).entries.map((e) => e.isIncome).toList();
      expect(income(SpentSign.all), [false, false]);
      expect(income(SpentSign.negative), [true, false]);
      expect(income(SpentSign.positive), [false, true]);
    });

    test('unreadable rows are reported, never guessed', () {
      final result = plan(
        '1/4/2027,-5,ok,\n32/4/2027,-5,x,\n1/4/2027,abc,x,\n1/4/2027,0,x,\n'
        '1/4/2027,-1.2.3,x,\n',
      );
      expect(result.entries, hasLength(1));
      expect(result.rejected, [
        (line: 2, reason: RejectReason.date),
        (line: 3, reason: RejectReason.amount),
        (line: 4, reason: RejectReason.amount),
        (line: 5, reason: RejectReason.amount),
      ]);
    });

    test('only as many duplicates as are really there', () {
      const text = '1/4/2027,-5,Coffee,\n1/4/2027,-5,coffee ,\n';
      final key = plan(text).entries.first.key;
      final result = plan(text, existing: {key: 1});
      expect(result.duplicates, hasLength(1));
      expect(result.entries, hasLength(1));
    });
  });
}
