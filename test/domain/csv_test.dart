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

    test('a space may stand between the separator and a quote', () {
      expect(
        readCsv('12/04/2027, "Sofa, blue", "1,00,000.00"\n').single.cells,
        ['12/04/2027', 'Sofa, blue', '1,00,000.00'],
      );
      // Quotes within a text are only text.
      expect(readCsv('Cable 5" long,20\n').single.cells, [
        'Cable 5" long',
        '20',
      ]);
    });

    test('knows the real line number of every row', () {
      final rows = readCsv('a,b\n"x\ny",1\n\n\nz,2\n');
      expect(rows.map((r) => r.line), [1, 2, 6]);
    });

    test('no cell can run as a formula, and nothing is lost', () {
      for (final text in [
        '=1+1', '+1', '-1', '@SUM(A1)', '\t=1', '\uFF1D1', //
        "'already", "''", 'normal', '', "a;=1+1;b", "x;'=1", 'a\t-5', ';;',
      ]) {
        final safe = protectText(text);
        expect(safe.startsWith(RegExp('[=+@\t\uFF1D-]')), isFalse);
        expect(safe, isNot(matches(RegExp('[;\t][=+@-]'))));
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
        ('April 12, 2027', DateOrder.dayFirst),
        ('12 April 2027', DateOrder.dayFirst),
        ('2027-04-12T08:00:00Z', DateOrder.yearFirst),
        ('12 अप्रैल 2027', DateOrder.dayFirst),
        ('12-अप्रै॰-27', DateOrder.dayFirst),
        ('१२/०४/२०२७', DateOrder.dayFirst),
      ]) {
        expect(readDate(text, order), day, reason: text);
      }
    });

    test('with every month in Hindi', () {
      for (final (index, name) in [
        'जनवरी', 'फ़रवरी', 'मार्च', 'अप्रैल', 'मई', 'जून', //
        'जुलाई', 'अगस्त', 'सितंबर', 'अक्तूबर', 'नवंबर', 'दिसंबर',
      ].indexed) {
        final day = Day(2027, index + 1, 5);
        expect(readDate('5 $name 2027', DateOrder.dayFirst), day, reason: name);
      }
      for (final short in ['जन॰', 'फ\u093Cर॰', 'जुल॰', 'अक्टू॰']) {
        expect(readDate('5 $short 2027', DateOrder.dayFirst), isNotNull);
      }
      expect(readDate('5 किराना 2027', DateOrder.dayFirst), isNull);
    });

    test('impossible ones are refused', () {
      for (final text in [
        '', '31/02/2027', '2027-13-01', 'today', '12/04', //
        '12/04 18:30', '12 Apr 09:15', 'Closing Balance 1500.00',
        'UBER TRIP 1234', 'Mon Apr 12 2027',
      ]) {
        expect(readDate(text, DateOrder.dayFirst), isNull, reason: text);
      }
    });

    test('long month names are not taken for years', () {
      for (final (name, month) in [('June', 6), ('July', 7), ('Sept', 9)]) {
        expect(
          readDate('$name 5, 2026', DateOrder.dayFirst),
          Day(2026, month, 5),
        );
        expect(
          readDate('$name 5, 26', DateOrder.dayFirst),
          Day(2026, month, 5),
        );
      }
    });

    test('short years are not taken for the first number', () {
      expect(
        guessDateOrder(['01/04/26', '15/04/26', '30/04/26']),
        DateOrder.dayFirst,
      );
      expect(guessDateOrder(['04/01/26', '04/15/26']), DateOrder.monthFirst);
    });

    test('one odd row does not decide the order', () {
      expect(
        guessDateOrder(['04/05/2026', '04/13/2026', '', 'Total']),
        DateOrder.monthFirst,
      );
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

    test('reads what Indian banks write', () {
      int? amount(String text, {SpentSign spent = SpentSign.positive}) {
        final entry = plan('1/4/2027,"$text",A,', spent: spent).entries;
        if (entry.isEmpty) return null;
        return entry.single.isIncome
            ? entry.single.amount
            : -entry.single.amount;
      }

      expect(amount('Rs. 500'), -50000);
      expect(amount('Rs. 1,250.50'), -125050);
      expect(amount('Rs. 500/-'), -50000);
      expect(amount('500/-'), -50000);
      expect(amount('1,00,000.00'), -10000000);
      expect(amount('1,250.00 Dr'), -125000);
      expect(amount('60,000.00 Cr'), 6000000);
      expect(amount('60,000.00CR.'), 6000000);
      expect(amount('रु. 500'), -50000);
      expect(amount('१,२५० रुपये'), -125000);
      expect(amount('12 अप्रैल 202'), isNull);
      expect(hasBankMark('60,000.00 Cr'), isTrue);
      expect(hasBankMark('Rs. 500'), isFalse);
      expect(amount('Cr 500'), 50000);
      expect(amount('500 Credit'), 50000);
      expect(amount('Dr. 500'), -50000);
      // Spent, said twice. What a credit with a minus is, only the bank knows.
      expect(amount('-500.00 Dr'), -50000);
      expect(amount('-500.00 Cr'), isNull);
    });

    test('another column can say what was spent', () {
      final result = ImportPlan.of(
        readCsv(
          '1/4/2027,250,DR\n1/4/2027,5000,Credit\n1/4/2027,-20,Debit\n'
          '1/4/2027,30,\n1/4/2027,40,Fee\n1/4/2027,-50,CR\n'
          '1/4/2027,60 Cr,DR\n1/4/2027,70 Cr,CR\n1/4/2027,,DR\n',
        ),
        const ImportColumns(
          date: 0,
          amount: 1,
          direction: 2,
          order: DateOrder.dayFirst,
          spent: SpentSign.column,
        ),
        exponent: 2,
      );
      expect(result.entries.map((e) => (e.amount, e.isIncome)), [
        (25000, false),
        (500000, true),
        (2000, false),
        (7000, true),
      ]);
      expect(result.rejected, [
        for (final line in [4, 5, 6, 7])
          (line: line, reason: RejectReason.amount),
        (line: 9, reason: RejectReason.noAmount),
      ]);
      expect(isDirectionColumn(['DR', 'Cr.', 'debited']), isTrue);
      expect(isDirectionColumn(['DR', 'Food']), isFalse);
      expect(isDirectionColumn([]), isFalse);
    });

    test('lines above the names of the columns are left out', () {
      const table = 'Date,Text,Debit,Credit\n1/4/2027,Tea,20,\n';
      List<CsvRow> read(String text) => readTable(text);
      for (final start in [
        'Account statement\n\n',
        'Account Name:,RAJ\nFrom,1/4/2027,To,30/4/2027\n',
        'Statement; April; 2027\n',
        'Account No,12345,Branch,Pune\nName,Raj\n',
      ]) {
        final rows = read('$start$table');
        // It could be a payment.
        if (start.contains('12345')) {
          expect(rows, hasLength(4));
          continue;
        }
        expect(rows.first.cells.first, 'Date', reason: start);
        expect(rows, hasLength(2));
        expect(rows.first.line, '\n'.allMatches(start).length + 1);
      }
      expect(read('sep=;\nDate;Text;Sum\n1/4/2027;Tea;1,50\n').first.line, 2);
      // Rows that cannot be read are never left out without a word.
      expect(read('Date,Sum\nsoon,5\n1/4/2027,20\n'), hasLength(3));
      expect(read('soon,Tea,5\n1/4/2027,Tea,20\n'), hasLength(2));
      expect(read('soon,Tea,5\nA,B,C\n1/4/2027,Tea,20\n'), hasLength(3));
    });

    test('Unicode text from Excel is read', () {
      const text = 'Date\tचाय\n';
      List<int> bytes({required bool isBig}) => [
        for (final unit in [0xFEFF, ...text.codeUnits])
          ...isBig ? [unit >> 8, unit & 255] : [unit & 255, unit >> 8],
      ];
      expect(decodeUtf16(bytes(isBig: false)), text);
      expect(decodeUtf16(bytes(isBig: true)), text);
      expect(decodeUtf16('Date'.codeUnits), isNull);
      expect(decodeUtf16([]), isNull);
    });

    test('dates and numbers in words never pass for money', () {
      for (final text in [
        '01/04/26',
        '12 Apr 2027',
        '2027-04-12',
        '12 34 56',
        'A1B2',
        '1 2',
      ]) {
        final result = plan('1/4/2027,$text,A,');
        expect(result.entries, isEmpty, reason: text);
      }
      expect(plan("1/4/2027,-1 250.50,A,").entries.single.amount, 125050);
      expect(plan("1/4/2027,-1'250.50,A,").entries.single.amount, 125050);
    });

    test('a dot for thousands is not read as a decimal sign', () {
      expect(guessDecimal(['15.000', '250.000'], exponent: 2), ',');
      expect(guessDecimal(['15.000', '12.50'], exponent: 2), '.');
      expect(guessDecimal(['1.234,5'], exponent: 2), ',');
      expect(guessDecimal(['15.250'], exponent: 3), '.');
      expect(guessDecimal(['1,250', '300'], exponent: 2), '.');
      // Whatever was chosen, a thousandfold mistake is refused.
      expect(plan('1/4/2027,-15.000,A,').entries, isEmpty);
      expect(
        plan('1/4/2027;-15.000;A;', decimal: ',').entries.single.amount,
        1500000,
      );
    });

    test('text from old Windows programs keeps its signs', () {
      expect(
        decodeWindows([0x32, 0x30, 0x80, 0x20, 0x96, 0x20, 0x4D, 0xFC, 0x92]),
        '20\u20AC \u2013 M\u00FC\u2019',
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
        (line: 4, reason: RejectReason.noAmount),
        (line: 5, reason: RejectReason.amount),
      ]);
    });

    test('a long note is never cut through an emoji', () {
      final start = 'a' * 199;
      final entry = plan('1/4/2027,-5,$start\u{1F600},\n').entries.single;
      expect(entry.note, start);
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
