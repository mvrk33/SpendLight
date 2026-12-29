import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart' show builtInCategories;
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/indian_letters.dart';
import 'package:spendlight/domain/note_memory.dart';
import 'package:spendlight/domain/spending_history.dart';
import 'package:spendlight/domain/starter_words.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/domain/usual_expenses.dart';

final today = Day(2027, 4, 12);

var _count = 0;
PastExpense spent(
  String note, {
  int ago = 1,
  int amount = 2000,
  String? category = 'food',
  int? at,
  int fromGoal = 0,
  bool hasMoneyBack = false,
  bool isForLoan = false,
  bool isSplit = false,
}) => PastExpense(
  id: '${_count++}',
  monthId: '2027-04',
  day: today.addDays(-ago),
  amount: amount,
  note: note,
  categoryId: category,
  minuteOfDay: at,
  fromGoal: fromGoal,
  hasMoneyBack: hasMoneyBack,
  isForLoan: isForLoan,
  isSplit: isSplit,
);

SpendingHistory history(List<PastExpense> expenses) => SpendingHistory(
  expenses..sort((a, b) => b.day.compareTo(a.day)),
  coversFrom: Day(2026, 4, 1),
);

void main() {
  group('usual expenses', () {
    List<UsualExpense> usual(
      List<PastExpense> expenses, {
      Day? day,
      int minute = 600,
    }) => usualExpenses(
      history(expenses),
      today: today,
      day: day ?? today,
      minute: minute,
      offered: const {'food', 'groceries', 'transport'},
    );
    List<PastExpense> chai(List<int> newestFirst) => [
      for (final (i, amount) in newestFirst.indexed)
        spent('Chai', ago: i + 1, amount: amount),
    ];

    test('leave out what is paid extra on a loan', () {
      expect(
        usual([
          for (var ago = 1; ago <= 4; ago++)
            spent('Car loan', ago: ago, isForLoan: true),
        ]),
        isEmpty,
      );
    });

    test('come after four different days', () {
      expect(usual(chai([2000, 2000, 2000])), isEmpty);
      final [found] = usual(chai([2000, 2000, 2000, 2000]));
      expect((found.label, found.amount, found.days), ('Chai', 2000, 4));
      // Four on one day are one occasion.
      expect(usual([for (var i = 0; i < 4; i++) spent('Chai')]), isEmpty);
    });

    test('never fill in a price that has changed', () {
      for (final (amounts, expected) in [
        ([20, 25, 20, 25, 20], 20),
        ([25, 25, 20, 20, 20], null),
        ([25, 25, 25, 20, 20], 25),
        ([10, 20, 30, 40, 50], null),
      ]) {
        expect(
          usual(chai(amounts)).single.amount,
          expected,
          reason: '$amounts',
        );
      }
    });

    test('follow a correction of the category at once', () {
      final expenses = chai([2000, 2000, 2000, 2000]);
      expenses[0] = spent('chai', category: 'groceries');
      expect(usual(expenses).single.categoryId, 'groceries');
    });

    test('fit the time of day, around midnight too', () {
      final expenses = [
        for (var i = 1; i <= 5; i++) ...[
          spent('Chai', ago: i, at: 8 * 60 + 5),
          spent('Snacks', ago: i, at: 18 * 60),
          spent('Late bus', ago: i, at: 23 * 60 + 50, category: 'transport'),
        ],
      ];
      expect(usual(expenses, minute: 8 * 60).first.label, 'Chai');
      expect(usual(expenses, minute: 18 * 60).first.label, 'Snacks');
      expect(usual(expenses, minute: 10).first.label, 'Late bus');
    });

    test('leave out what is old, planned, done or special', () {
      expect(
        usual([for (var i = 22; i < 28; i++) spent('Chai', ago: i)]),
        isEmpty,
      );
      expect(
        usual([for (var i = -5; i < 0; i++) spent('Chai', ago: i)]),
        isEmpty,
      );
      final daily = chai([2000, 2000, 2000, 2000]);
      expect(usual([...daily, spent('Chai', ago: 0)]), isEmpty);
      final twice = [
        ...daily,
        ...chai([2000, 2000, 2000, 2000]),
      ];
      expect(usual([...twice, spent('Chai', ago: 0)]), hasLength(1));
      for (final odd in [
        () => spent('Hotel', fromGoal: 5),
        () => spent('Shoes', hasMoneyBack: true),
        () => spent('Dinner', isSplit: true),
        () => spent('ATM', category: 'cash'),
      ]) {
        expect(usual([for (var i = 0; i < 6; i++) odd()]), isEmpty);
      }
    });

    test('without a note need the same amount', () {
      expect(
        usual([for (var i = 1; i < 6; i++) spent('', ago: i)]).single.amount,
        2000,
      );
      expect(
        usual([for (var i = 1; i < 6; i++) spent('', ago: i, amount: i)]),
        isEmpty,
      );
    });
  });

  group('notes', () {
    const offered = {'transport', 'food', 'groceries', 'shopping'};
    RememberedCategory? found(
      List<PastExpense> expenses,
      String note, {
      Set<String> offered = offered,
      String? Function(String key)? builtIn,
      bool isOnceEnough = false,
    }) => categoryFor(
      history(expenses),
      note,
      isOnceEnough: isOnceEnough,
      offered: offered,
      builtIn: builtIn ?? (key) => {'eatingOut': 'food'}[key] ?? key,
    );

    test('remember their category, and a correction counts at once', () {
      final petrol = [
        for (var i = 1; i <= 4; i++)
          spent('Petrol', ago: i, category: 'transport'),
      ];
      final always = found(petrol, 'petrol')!;
      expect(always.categoryId, 'transport');
      expect((always.reason, always.times), (MemoryReason.always, 4));
      final moved = [
        for (var i = 1; i <= 2; i++)
          spent('Petrol', ago: i, category: 'shopping'),
        for (var i = 3; i <= 12; i++)
          spent('Petrol', ago: i, category: 'transport'),
      ];
      final corrected = found(moved, 'Petrol')!;
      expect(corrected.categoryId, 'shopping');
      // Two of twelve are not "mostly".
      expect((corrected.reason, corrected.times), (MemoryReason.always, 2));
      final once = [...petrol, spent('Petrol', ago: 5, category: 'shopping')];
      expect(found(once, 'Petrol')!.reason, MemoryReason.mostly);
    });

    test('once is enough where the category is only filled in', () {
      RememberedCategory? once(List<PastExpense> past, String note) =>
          found(past, note, isOnceEnough: true);
      final kunafa = [spent('Kunafa')];
      expect(found(kunafa, 'kunafa'), isNull);
      expect(once(kunafa, 'kunafa')!.categoryId, 'food');
      expect(once(kunafa, 'kunafa with nuts')!.categoryId, 'food');
      // More than what the word usually means.
      final chai = [spent('Chai', category: 'groceries')];
      expect(once(chai, 'chai')!.categoryId, 'groceries');
      // The later one is a correction.
      final moved = [
        spent('Kunafa', category: 'shopping'),
        spent('Kunafa', ago: 5),
      ];
      expect(once(moved, 'kunafa')!.categoryId, 'shopping');
      final split = [
        for (final (i, c) in ['food', 'shopping', 'groceries'].indexed)
          spent('Amazon', ago: i + 1, category: c),
      ];
      expect(once(split, 'amazon'), isNull);
      expect(once([], 'kunafa'), isNull);
    });

    test('the likeliest categories come first', () {
      final past = [
        for (var i = 1; i <= 3; i++) spent('a', ago: i, category: 'shopping'),
        spent('b', category: 'transport'),
        // Too long ago.
        for (var i = 61; i <= 70; i++) spent('c', ago: i, category: 'food'),
      ];
      expect(
        likelyCategories(history(past), [
          'food',
          'groceries',
          'transport',
          'shopping',
        ], today: today),
        ['shopping', 'transport', 'food', 'groceries'],
      );
    });

    test('stay silent when it is split on purpose', () {
      final amazon = [
        for (final (i, c) in ['food', 'shopping', 'groceries', 'food'].indexed)
          spent('Amazon', ago: i + 1, category: c),
      ];
      expect(found(amazon, 'amazon'), isNull);
      final milk = [
        for (final (i, c) in ['food', 'groceries', 'food', 'groceries'].indexed)
          spent('Milk', ago: i + 1, category: c),
      ];
      // Not even the word list may answer then.
      expect(found(milk, 'milk'), isNull);
    });

    test('go on from a known note, in whole words', () {
      final past = [
        for (var i = 1; i <= 3; i++)
          spent('Petrol', ago: i, category: 'transport'),
        for (var i = 1; i <= 3; i++) spent('Pe', ago: i),
      ];
      expect(found(past, 'petrol shell')!.about, 'Petrol');
      expect(found(past, 'pet food'), isNull);
    });

    test('learn nothing about people', () {
      final past = [
        for (final (i, n) in [
          'Coffee with Anu',
          'Lunch Anu',
          'Anu cake',
        ].indexed)
          spent(n, ago: i + 1),
      ];
      expect(found(past, 'Anu birthday shoes')?.about, isNot('Anu'));
      expect(found(past, 'Anu'), isNull);
    });

    test('know clear words from the first day', () {
      expect(found([], 'chai')!.categoryId, 'food');
      expect(found([], 'chai')!.reason, MemoryReason.word);
      expect(found([], 'petrol lunch'), isNull);
      expect(found([], 'दो चाय')!.categoryId, 'food');
      expect(found([], 'carpet'), isNull);
      expect(found([], 'metro'), isNull);
      // Renamed or archived categories are not meant by them.
      expect(found([], 'chai', builtIn: (_) => null), isNull);
      expect(found([], 'chai', offered: const {}), isNull);
      final keys = {for (final (key, _) in builtInCategories) key};
      expect(starterWords.values.toSet().difference(keys), isEmpty);
    });

    test('know clear words of Hindi, however they are typed', () {
      for (final (note, category) in [
        ('दूध', 'groceries'),
        ('Doodh', 'groceries'),
        ('सब्\u095Bी', 'groceries'),
        ('सब्ज\u093Cी', 'groceries'),
        ('सब्जी', 'groceries'),
        ('दवाइयाँ', 'health'),
        ('bijli', 'utilities'),
        ('कपड़े', 'shopping'),
      ]) {
        String? id;
        found(
          [],
          note,
          builtIn: (key) {
            id = key;
            return null;
          },
        );
        expect(id, category, reason: note);
      }
      // And of every other language of the app.
      for (final (note, category) in [
        ('भाजीपाला', 'groceries'),
        ('तांदूळ', 'groceries'),
        ('ওষুধ', 'health'),
        ('oshudh', 'health'),
        ('கே.எஃப்.சி பால்', 'groceries'),
        ('வாடகை', 'home'),
        ('కూరగాయలు', 'groceries'),
        ('శ్రీ మందులు', 'health'),
        ('વીજળી', 'utilities'),
        ('ಶಾಲೆ', 'family'),
        // The l at the end, on a new and on an old keyboard.
        ('പാൽ', 'groceries'),
        ('പാല്\u200D', 'groceries'),
        ('ਦੁੱਧ', 'groceries'),
        ('ਦੁਧ', 'groceries'),
        ('ਸਬਜ\u0A3Cੀ', 'groceries'),
      ]) {
        String? id;
        found(
          [],
          note,
          builtIn: (key) {
            id = key;
            return null;
          },
        );
        expect(id, category, reason: note);
      }
      // They are looked up without the dots that many people leave out.
      for (final word in starterWords.keys) {
        expect(plainLetters(word), word);
      }
      expect(starterWords, isNot(contains('किराया')));
    });

    test('complete themselves', () {
      final past = [
        for (var i = 1; i <= 3; i++) spent('Petrol', ago: i),
        for (var i = 1; i <= 2; i++) spent('Pet food', ago: i),
        spent('Pets toy'),
        for (var i = 1; i <= 2; i++) spent('किराना', ago: i),
        for (var i = 200; i <= 205; i++) spent('Petunia', ago: i),
      ];
      List<String> next(String typed) =>
          completeNote(history(past), typed, today: today);
      expect(next('p'), isEmpty);
      expect(next('pet'), ['Petrol', 'Pet food']);
      expect(next('foo'), ['Pet food']);
      expect(next('किर'), ['किराना']);
      expect(next('petrol'), isEmpty);
    });

    test('are found quickly in years of them', () {
      final many = history([
        for (var i = 0; i < 6000; i++)
          spent('Thing ${i % 700} a${i % 700}', ago: i % 360),
      ]);
      final watch = Stopwatch()..start();
      for (var i = 0; i < 50; i++) {
        completeNote(many, 'thi', today: today);
        categoryFor(
          many,
          'thing a7 more',
          offered: offered,
          builtIn: (_) => null,
        );
      }
      expect(watch.elapsedMilliseconds / 50, lessThan(10));
    });
  });

  group('choices', () {
    test('are read kindly and keep no words', () {
      for (final odd in [
        null,
        5,
        'x',
        {'off': 3, 'no': []},
        {
          'off': ['new'],
        },
      ]) {
        final read = SuggestionChoices.fromStored(odd);
        expect(SuggestionKind.values.every(read.wants), isTrue);
      }
      final choices = const SuggestionChoices()
          .turned(SuggestionKind.usual, on: false)
          .sayingNo(SuggestionKind.notes, 'therapy', today)
          .answered(today);
      final stored = choices.toStored(today);
      expect('$stored', isNot(contains('therapy')));
      final again = SuggestionChoices.fromStored(stored);
      expect(again.wants(SuggestionKind.usual), isFalse);
      expect(again.saidNo(SuggestionKind.notes, 'therapy'), isTrue);
      expect(again.saidNo(SuggestionKind.monthly, 'therapy'), isFalse);
      expect(again.answeredOn, today);
      expect(again.afresh.saidNo(SuggestionKind.notes, 'therapy'), isFalse);
      expect(again.afresh.wants(SuggestionKind.usual), isFalse);
    });

    test('forget a No after more than a year', () {
      final old = const SuggestionChoices()
          .sayingNo(SuggestionKind.notes, 'a', today.addDays(-401))
          .sayingNo(SuggestionKind.notes, 'b', today.addDays(-399));
      final again = SuggestionChoices.fromStored(old.toStored(today));
      expect(again.saidNo(SuggestionKind.notes, 'a'), isFalse);
      expect(again.saidNo(SuggestionKind.notes, 'b'), isTrue);
    });
  });
}
