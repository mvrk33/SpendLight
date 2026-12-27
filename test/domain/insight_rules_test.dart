import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/insight_rules.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final march = calendar.before(april);
final february = calendar.before(march);

Entry spend(
  int amount,
  Day day, {
  String? category = 'food',
  Bucket? bucket = Bucket.need,
  EntryKind kind = EntryKind.expense,
  int fromGoal = 0,
}) => Entry(
  id: '$day$amount$category',
  kind: kind,
  amount: amount,
  day: day,
  categoryId: category,
  bucket: bucket,
  fromGoal: fromGoal,
);

InsightMonth month(
  Period period,
  List<Entry> entries, {
  List<FixedItem> fixed = const [],
  bool needsSetup = false,
  Day? today,
}) => InsightMonth(
  period: period,
  summary: MonthSummary.of(
    MonthInput(period: period, salary: 1000, entries: entries, fixed: fixed),
    today: today ?? Day(2027, 4, 12),
  ),
  isEmpty: entries.isEmpty && fixed.isEmpty,
  needsSetup: needsSetup,
  hasSpending: entries.any((e) => e.amount > e.fromGoal),
);

void main() {
  group('blocks', () {
    CategoryBlocks blocks(Map<String?, int> amounts, {int most = 6}) =>
        CategoryBlocks.of(
          month(april, [
            for (final MapEntry(key: id, value: amount) in amounts.entries)
              spend(
                amount.abs(),
                april.start,
                category: id,
                kind: amount < 0 ? EntryKind.moneyBack : EntryKind.expense,
              ),
          ]).summary,
          const ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'],
          most: most,
        );

    test('small categories share one', () {
      final b = blocks({
        'a': 500, 'b': 250, 'c': 200, 'd': 30, 'e': 20, //
      });
      expect(b.shown, ['a', 'b', 'c']);
      expect(b.folded, ['d', 'e']);
      expect(b.foldedAmount, 50);
    });

    test('a single small one keeps its own', () {
      final b = blocks({'a': 900, 'b': 90, 'c': 10});
      expect(b.shown, ['a', 'b', 'c']);
      expect(b.folded, isEmpty);
      expect(b.foldedAmount, 0);
    });

    test('never more than there is room for, and nothing is lost', () {
      final random = Random(3);
      for (var run = 0; run < 300; run++) {
        final amounts = {
          for (var i = 0; i < random.nextInt(9); i++)
            'abcdefgh'[i]: 1 + random.nextInt(run.isEven ? 1000 : 10),
        };
        for (var most = 3; most <= 6; most++) {
          final b = blocks(amounts, most: most);
          expect(
            b.shown.length + (b.folded.isEmpty ? 0 : 1),
            lessThanOrEqualTo(most),
          );
          expect(b.folded.length, isNot(1));
          expect(
            b.shown.fold(b.foldedAmount, (sum, id) => sum + amounts[id]!),
            amounts.values.fold(0, (a, b) => a + b),
          );
        }
      }
    });

    test('money that came back has no size', () {
      final b = blocks({'a': 500, null: 100, 'b': -40});
      expect(b.shown, ['a', null]);
      expect(b.negative, ['b']);
    });
  });

  test('every way of adding a month up gives the same', () {
    final random = Random(7);
    for (var run = 0; run < 200; run++) {
      final m = month(
        april,
        [
          for (var i = 0; i < random.nextInt(20); i++)
            spend(
              1 + random.nextInt(900),
              april.start.addDays(random.nextInt(30)),
              category: ['a', 'b', 'c', null][random.nextInt(4)],
              bucket: [...Bucket.values, null][random.nextInt(3)],
              kind: random.nextInt(4) == 0
                  ? EntryKind.moneyBack
                  : EntryKind.expense,
            ),
        ],
        fixed: [
          for (var i = 0; i < random.nextInt(4); i++)
            FixedItem(
              id: '$i',
              name: '$i',
              planned: random.nextInt(900),
              categoryId: 'a',
              bucket: Bucket.need,
            ),
        ],
      );
      final s = m.summary;
      expect(
        s.inCategories(s.byCategory.keys) + s.untracked,
        s.billsAndSpending,
      );
      expect(s.needs + s.wants + s.unsorted, s.billsAndSpending);
      expect(s.everydayThrough(april.lastDay), s.everyday);
    }
  });

  group('category bars', () {
    test('largest first, negatives apart, nothing for zero', () {
      final m = month(april, [
        spend(300, april.start, category: 'a'),
        spend(500, april.start, category: 'b'),
        spend(300, april.start, category: 'c'),
        spend(50, april.start, category: 'd', kind: EntryKind.moneyBack),
        spend(20, april.start, category: 'e', fromGoal: 20),
      ]);
      final bars = CategoryBars.of(m.summary, ['c', 'a', 'b', 'd', 'e']);
      expect(bars.shown, ['b', 'c', 'a']);
      expect(bars.negative, ['d']);
      expect(bars.folded, isEmpty);
      expect(bars.longest, 500);
      expect(bars.top(m.summary), 'b');
    });

    test('a tie names nobody', () {
      final m = month(april, [
        spend(300, april.start, category: 'a'),
        spend(300, april.start, category: 'b'),
      ]);
      expect(CategoryBars.of(m.summary, const []).top(m.summary), isNull);
    });

    test('from thirteen on, the smallest become one row of two or more', () {
      InsightMonth of(int count) => month(april, [
        for (var i = 1; i <= count; i++)
          spend(i * 10, april.start, category: 'c$i'),
      ]);
      expect(CategoryBars.of(of(12).summary, const []).folded, isEmpty);
      final bars = CategoryBars.of(of(13).summary, const []);
      expect(bars.shown, hasLength(11));
      expect(bars.folded, ['c2', 'c1']);
      expect(bars.foldedAmount, 30);
      expect(
        CategoryBars.of(of(13).summary, const [], isFolded: false).shown,
        hasLength(13),
      );
    });
  });

  group('pace', () {
    Pace pace(InsightMonth now, InsightMonth before, Day today, {Day? first}) =>
        Pace.of(now, before: before, today: today, firstLogged: first);
    final full = month(march, [
      for (var day = 1; day <= 31; day++) spend(10, Day(2027, 3, day)),
    ]);

    test('compares the same number of finished days', () {
      final now = month(april, [
        for (var day = 1; day <= 12; day++) spend(20, Day(2027, 4, day)),
      ]);
      final p = pace(now, full, Day(2027, 4, 12));
      expect(
        (p.days, p.amount, p.beforeDays, p.beforeAmount),
        (11, 220, 11, 110),
      );
    });

    test('finished months of about the same length are compared whole', () {
      final feb = month(february, [spend(5, Day(2027, 2, 28))]);
      final p = pace(full, feb, Day(2027, 4, 12));
      expect(
        (p.days, p.amount, p.beforeDays, p.beforeAmount),
        (31, 310, 28, 5),
      );
      final now = month(april, [spend(7, Day(2027, 4, 30))]);
      final whole = pace(now, full, Day(2027, 5, 3));
      expect((whole.days, whole.beforeDays), (30, 31));
      expect(whole.beforeAmount, 310);
    });

    test('after a much longer month only the same days count', () {
      final long = month(Period(Day(2027, 1, 30), Day(2027, 4, 1)), [
        for (var i = 0; i < 61; i++) spend(10, Day(2027, 1, 30).addDays(i)),
      ]);
      final now = month(april, [spend(7, Day(2027, 4, 3))]);
      final p = pace(now, long, Day(2027, 5, 3));
      expect((p.days, p.beforeDays, p.beforeAmount), (30, 30, 300));
      final other = pace(long, now, Day(2027, 6, 1));
      expect(other.reason, NoPace.longerMonth);
    });

    test('says why there is nothing to compare', () {
      final now = month(april, [spend(20, Day(2027, 4, 2))]);
      expect(pace(now, full, Day(2027, 4, 3)).reason, NoPace.tooEarly);
      expect(
        pace(now, month(march, []), Day(2027, 4, 9)).reason,
        NoPace.nothingBefore,
      );
      expect(
        pace(now, full, Day(2027, 4, 9), first: Day(2027, 3, 4)).reason,
        NoPace.startedPartway,
      );
      expect(
        pace(now, full, Day(2027, 4, 9), first: Day(2027, 3, 3)).reason,
        isNull,
      );
      // Alone, also what was logged today counts.
      expect(pace(now, full, Day(2027, 4, 2)).amount, 20);
    });
  });

  test('only a month with bills and spending is the whole story', () {
    final today = Day(2027, 4, 12);
    MonthState state(InsightMonth m, {Day? first}) =>
        stateOf(m, today: today, firstLogged: first);
    final rent = [
      const FixedItem(id: 'r', name: 'Rent', planned: 100, categoryId: 'home'),
    ];
    final spent = [spend(5, Day(2027, 3, 9))];
    expect(state(month(march, [])), MonthState.empty);
    expect(state(month(april, spent)), MonthState.soFar);
    expect(state(month(march, spent, needsSetup: true)), MonthState.notSetUp);
    expect(state(month(march, [], fixed: rent)), MonthState.nothingLogged);
    expect(
      state(month(march, spent, fixed: rent), first: Day(2027, 3, 9)),
      MonthState.startedPartway,
    );
    expect(
      state(month(march, spent, fixed: rent), first: Day(2027, 3, 1)),
      MonthState.full,
    );
  });

  test('a purchase that a goal paid was logged all the same', () {
    final m = InsightMonth(
      period: march,
      summary: month(march, [spend(5, march.start, fromGoal: 5)]).summary,
      isEmpty: false,
      needsSetup: false,
      hasSpending: false,
      hasGoalPurchases: true,
    );
    expect(
      stateOf(m, today: Day(2027, 4, 12), firstLogged: null),
      MonthState.full,
    );
  });
}
