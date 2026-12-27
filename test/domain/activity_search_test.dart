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
    expect(parse('a ' * 5000).words, hasLength(100));
  });

  group('days', () {
    final from25 = MonthCalendar(const StartDay(25));
    String days(
      Set<int> months,
      Set<int> years, {
      MonthCalendar? calendar,
      Day? oldest,
    }) => daysMeant(
      months: months,
      years: years,
      calendar: calendar ?? from25,
      oldest: oldest ?? Day(2025, 11, 3),
      newest: Day(2027, 4, 12),
    ).map((range) => '${range.from}..${range.until}').join(' ');

    test('of a month are those of the calendar and of the heading', () {
      expect(days({4}, {}), '2026-03-25..2026-05-01 2027-03-25..2027-05-01');
      expect(
        days({4}, {2026}, calendar: MonthCalendar(const StartDay(1))),
        '2026-04-01..2026-05-01',
      );
    });

    test('of a month in a year are not those of its neighbours', () {
      expect(days({12}, {2026}), '2026-11-25..2027-01-01');
      expect(days({1}, {2027}), '2026-12-25..2027-02-01');
      expect(days({}, {2026}), '2025-12-25..2027-01-01');
      expect(days({}, {1500}), '');
    });

    test('of a longer month belong to both of its names', () {
      final changed = MonthCalendar(const StartDay(1))
          .changedTo(const StartDay(25), Day(2026, 4, 10));
      final long = changed.containing(Day(2026, 5, 10));
      expect(long.secondLabel?.month, 5, reason: '$long');
      expect(days({5}, {2026}, calendar: changed), '${long.start}..2026-06-01');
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
