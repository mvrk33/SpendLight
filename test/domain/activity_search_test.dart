import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/activity_search.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/money.dart';
import 'package:spendlight/domain/spending_history.dart';

const months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July', //
  'August', 'September', 'October', 'November', 'December',
];

ActivitySearch parse(
  String text, {
  Map<String, String> categories = const {},
  List<String> names = months,
  bool isHidden = false,
}) => parseSearch(
  text,
  categories: categories,
  months: names,
  over: const {'over'},
  under: const {'under'},
  amountOf: isHidden ? null : (text) => parseMinor(text, exponent: 2),
);

void main() {
  group('words', () {
    test('may mean several things at once', () {
      final [petrol, may, year, amount] = parse(' petrol  may 2026 1,500 ')
          .words;
      expect((petrol.text, petrol.year), ('petrol', null));
      expect(petrol.months, isEmpty);
      expect(may.text, 'may');
      expect(may.months, {5});
      expect((year.text, year.year, year.amount), ('2026', 2026, 202600));
      expect(
        (amount.text, amount.year, amount.amount),
        ('1,500', null, 150000),
      );
      expect(parse('  ').isEmpty, isTrue);
    });

    test('name a month in full or with three letters', () {
      expect(parse('APRIL').words.single.months, {4});
      expect(parse('Apr').words.single.months, {4});
      expect(parse('apri').words.single.months, isEmpty);
      expect(parse('ap').words.single.months, isEmpty);
    });

    test('name a month in Hindi in full only', () {
      final names = [...months]..[2] = 'मार्च';
      expect(parse('मार्च', names: names).words.single.months, {3});
      expect(parse('मार', names: names).words.single.months, isEmpty);
    });

    test('name a month in another language as well', () {
      final names = [for (var i = 1; i <= 12; i++) 'महीना$i', ...months];
      expect(parse('april', names: names).words.single.months, {4});
      expect(parse('महीना12', names: names).words.single.months, {12});
    });

    test('begin a word of a category', () {
      const categories = {
        'out': 'Eating out',
        'home': 'Rent & home',
        'co': 'Co-op',
        'hi': 'किराना सामान',
        'fr': 'Épicerie',
      };
      Set<String> ids(String text) =>
          parse(text, categories: categories).words.single.categoryIds;
      expect(ids('eat'), {'out'});
      expect(ids('OUT'), {'out'});
      expect(ids('ating'), isEmpty);
      expect(ids('o'), {'out', 'co'});
      expect(ids('co-op'), {'co'});
      expect(ids('सामान'), {'hi'});
      expect(ids('épi'), {'fr'});
      // Means itself, not a pattern.
      expect(ids('.*'), isEmpty);
      expect(ids('('), isEmpty);
    });

    test('are tried in each way they are usually written', () {
      // SQLite does this by itself for A to Z.
      expect(parse('petrol').words.single.spellings, hasLength(1));
      expect(
        parse('édith').words.single.spellings,
        containsAll(['édith', 'Édith']),
      );
      expect(parse('ÉDITH').words.single.spellings, contains('édith'));
      expect(parse('चाय').words.single.spellings, {'चाय'});
      expect(parse('🍕').words.single.spellings, {'🍕'});
    });

    test('with a dot below are the same on every keyboard', () {
      const joined = 'पढ\u093Cाई';
      const single = 'प\u095Dाई';
      for (final typed in [joined, single]) {
        expect(parse(typed).words.single.spellings, {joined, single});
        for (final name in [joined, single]) {
          final word = parse(
            typed,
            categories: {'school': name},
            names: [...months]..[1] = name,
          ).words.single;
          expect(word.categoryIds, {'school'});
          expect(word.months, {2});
        }
      }
      // Bengali, Punjabi and Odia.
      for (final (one, two) in [
        ('\u09DF', '\u09AF\u09BC'),
        ('\u0A5B', '\u0A1C\u0A3C'),
        ('\u0B5C', '\u0B21\u0B3C'),
      ]) {
        expect(parse(one).words.single.spellings, {one, two});
        expect(parse(two).words.single.spellings, {one, two});
      }
    });

    test('with a vowel in two parts are the same on every keyboard', () {
      for (final (one, two) in [
        ('দো', 'দো'),
        ('கோ', 'கோ'),
        ('ಹೋ', 'ಹೋ'),
        ('കൊ', 'കൊ'),
      ]) {
        for (final typed in [one, two]) {
          expect(
            parse(typed, categories: {'a': one}).words.single.categoryIds,
            {'a'},
          );
          expect(parse(typed).words.single.spellings, contains(one));
        }
        expect(parse(one).words.single.spellings, contains(two));
      }
    });

    test('may be any sign', () {
      for (var code = 0x21; code < 0x7F; code++) {
        final sign = String.fromCharCode(code);
        final word = parse(sign, categories: {'a': 'x $sign'}).words.single;
        expect(word.categoryIds, {'a'}, reason: sign);
      }
    });

    test('are not made of what nobody can see', () {
      expect(parse('क्\u200Dष').words.single.text, 'क्ष');
      expect(parse('\u200C').isEmpty, isTrue);
    });
  });

  group('amounts', () {
    test('over and under are conditions', () {
      final range = parse('petrol over 1000 under 2,000');
      expect(range.words.single.text, 'petrol');
      expect((range.over, range.under), (100000, 200000));
      expect(parse('Over ₹500').over, 50000);
      expect(parse('₹500').words.single.amount, 50000);
      final strict = parse('over 100 over 200 under 900 under 800');
      expect((strict.over, strict.under), (20000, 80000));
    });

    test('are read with the marks people put beside them', () {
      for (final text in [
        '₹500', '₹ 500', '500 ₹', 'Rs 500', 'rs.500', 'Rs. 500', '500rs', //
        'INR 500', '500/-', '₹500/-', '500 /-',
      ]) {
        final search = parse(text);
        expect(search.words.single.amount, 50000, reason: text);
        expect(search.saysWhat, isFalse, reason: text);
        expect(parse('over $text').over, 50000, reason: text);
        expect(parse('over $text').words, isEmpty, reason: text);
      }
      // Beside anything else they are ordinary words.
      expect(parse('rs').words.single.text, 'rs');
      expect(parse('₹ petrol').words, hasLength(2));
      expect(parse('parsley').words.single.amount, isNull);
      final hidden = parse('₹ 500', isHidden: true);
      expect([for (final w in hidden.words) w.amount], [null, null]);
    });

    test('over is known on every keyboard', () {
      for (final typed in ['\u095B्यादा', 'ज\u093C्यादा']) {
        final search = parseSearch(
          '$typed 500',
          categories: const {},
          months: months,
          over: const {'\u095B्यादा'},
          under: const {},
          amountOf: int.tryParse,
        );
        expect(search.over, 500);
      }
    });

    test('over and under follow in every language of India', () {
      for (final (text, over) in [
        ('500 पेक्षा जास्त', 'जास्त'),
        ('500 এর বেশি', 'বেশি'),
        ('500-এর বেশি', 'বেশি'),
        ('500க்கு மேல்', 'மேல்'),
        ('500 కంటే ఎక్కువ', 'ఎక్కువ'),
        ('500 કરતાં વધુ', 'વધુ'),
        ('500ಕ್ಕಿಂತ ಹೆಚ್ಚು', 'ಹೆಚ್ಚು'),
        ('500ൽ കൂടുതൽ', 'കൂടുതൽ'),
        ('500 ਤੋਂ ਵੱਧ', 'ਵੱਧ'),
      ]) {
        final search = parseSearch(
          text,
          categories: const {},
          months: months,
          over: {over},
          under: const {},
          amountOf: int.tryParse,
        );
        expect(search.over, 500, reason: text);
        expect(search.words, isEmpty, reason: text);
      }
    });

    test('over and under can follow, as they do in Hindi', () {
      ActivitySearch read(String text) => parseSearch(
        text,
        categories: const {},
        months: months,
        over: const {'ज़्यादा', 'ऊपर', 'zyada', 'over'},
        under: const {'कम', 'kam', 'under'},
        amountOf: int.tryParse,
      );
      for (final text in [
        '500 से ज़्यादा',
        '500 ऊपर',
        '500 se zyada',
        'ज़्यादा 500',
        'over 500', //
      ]) {
        expect(read(text).over, 500, reason: text);
        expect(read(text).words, isEmpty, reason: text);
      }
      final range = read('चाय 100 से ज़्यादा 500 से कम');
      expect((range.over, range.under), (100, 500));
      expect(range.words.single.text, 'चाय');
      // The word belongs to the amount after it.
      final mixed = read('2026 under 500');
      expect(mixed.under, 500);
      expect(mixed.words.single.text, '2026');
      expect(read('500 से').words, hasLength(2));
      // "At least" and "at most" are made of the same two words.
      for (final text in ['कम से कम 500', 'kam se kam 500']) {
        expect(read(text).over, 500, reason: text);
        expect(read(text).under, isNull, reason: text);
        expect(read(text).words, isEmpty, reason: text);
      }
      final most = read('चाय ज़्यादा से ज़्यादा 500');
      expect((most.over, most.under), (null, 500));
      expect(most.words.single.text, 'चाय');
    });

    test('follow the currency and the region', () {
      SearchWord read(String text, int exponent) => parseSearch(
        text,
        categories: const {},
        months: months,
        over: const {},
        under: const {},
        amountOf: (text) => parseMinor(
          text,
          exponent: exponent,
          decimalSeparator: ',',
          groupSeparator: '.',
        ),
      ).words.single;
      expect(read('¥1.500', 0).amount, 1500);
      expect(read('15,5', 0).amount, isNull);
      expect(read('1.500 €', 2).amount, 150000);
      expect(read('1,250', 3).amount, 1250);
      expect(read('0', 0).amount, isNull);
      expect(read('-5', 0).amount, isNull);
      expect(read('9' * 200, 0).amount, isNull);
    });

    test('over without an amount is a word', () {
      expect(parse('over').words.single.text, 'over');
      expect(parse('over petrol').words, hasLength(2));
    });

    test('mean nothing while they are hidden', () {
      final search = parse('over 1000 1500', isHidden: true);
      expect((search.over, search.under), (null, null));
      expect([for (final w in search.words) w.text], ['over', '1000', '1500']);
      expect(search.words.every((w) => w.amount == null), isTrue);
    });
  });

  test('only a word of text can have a last time', () {
    expect(parse('petrol april').saysWhat, isTrue);
    expect(parse('100%').saysWhat, isTrue);
    for (final text in ['april', '2026', '1500', 'over 1000', '']) {
      expect(parse(text).saysWhat, isFalse, reason: text);
    }
  });

  test('a pasted page is cut, and never in the middle of a sign', () {
    final search = parse('🍕' * 5000);
    expect(search.words.single.text, '🍕' * 200);
    expect(parse('a ' * 5000).words, hasLength(1));
  });

  group('days', () {
    final from25 = MonthCalendar(const StartDay(25));

    /// The first and the last of each run of days that are meant.
    String days(Set<int> months, Set<int> years, {MonthCalendar? calendar}) {
      final meant = daysMeant(
        [
          for (
            var day = Day(2025, 11, 3);
            day <= Day(2027, 5, 12);
            day = day.addDays(1)
          )
            day,
        ],
        months: months,
        years: years,
        calendar: calendar ?? from25,
      );
      return [
        for (final day in meant) ...[
          if (!meant.contains(day.addDays(-1))) '$day',
          if (!meant.contains(day.addDays(1))) '..$day ',
        ],
      ].join().trim();
    }

    test('of a month are those of the calendar and of the heading', () {
      expect(days({4}, {}), '2026-03-25..2026-04-30 2027-03-25..2027-04-30');
      expect(
        days({4}, {2026}, calendar: MonthCalendar(const StartDay(1))),
        '2026-04-01..2026-04-30',
      );
      expect(
        days({3}, {2026}, calendar: MonthCalendar(StartDay.last)),
        '2026-02-28..2026-03-31',
      );
    });

    test('of a month in a year are not those of its neighbours', () {
      expect(days({12}, {2026}), '2026-11-25..2026-12-31');
      expect(days({1}, {2027}), '2026-12-25..2027-01-31');
      expect(days({}, {2026}), '2025-12-25..2026-12-31');
      expect(days({}, {1500}), '');
    });

    test('of a longer month belong to both of its names', () {
      final changed = MonthCalendar(const StartDay(1))
          .changedTo(const StartDay(25), Day(2026, 4, 10));
      final long = changed.containing(Day(2026, 5, 10));
      expect(long.secondLabel?.month, 5, reason: '$long');
      expect(days({5}, {2026}, calendar: changed), '${long.start}..2026-05-31');
    });
  });

  group('often used notes', () {
    final today = Day(2027, 4, 12);
    var count = 0;
    PastExpense spent(String note, int ago) => PastExpense(
      id: '${count++}',
      monthId: '2027-04',
      day: today.addDays(-ago),
      amount: 100,
      note: note,
      categoryId: null,
    );
    List<String> often(List<PastExpense> expenses) => [
      for (final note in oftenUsedNotes(
        SpendingHistory(
          expenses..sort((a, b) => b.day.compareTo(a.day)),
          coversFrom: Day(2026, 4, 1),
        ),
        today: today,
      ))
        '${note.key}/${note.label}',
    ];

    test('need three times in half a year', () {
      expect(often([spent('Chai', 1), spent('Chai', 2)]), isEmpty);
      expect(often([spent('Chai!', 1), spent('Chai', 2), spent('Chai', 179)]), [
        'chai/Chai',
      ]);
      expect(
        often([spent('Chai', 1), spent('Chai', 2), spent('Chai', 180)]),
        isEmpty,
      );
      expect(
        often([spent('Chai', 1), spent('Chai', 2), spent('Chai', -3)]),
        isEmpty,
      );
      expect(often([for (var i = 0; i < 5; i++) spent('', i)]), isEmpty);
    });

    test('are at most five, the most used first', () {
      final notes = ['a', 'b', 'c', 'd', 'e', 'f'];
      expect(
        often([
          for (final (index, note) in notes.indexed)
            for (var i = 0; i < 3 + index; i++) spent(note, i + 1),
        ]),
        ['f/f', 'e/e', 'd/d', 'c/c', 'b/b'],
      );
    });
  });
}
