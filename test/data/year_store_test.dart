import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/year_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/year_review.dart';

import 'sample_data.dart';

void main() {
  final calendar = MonthCalendar(const StartDay(1));
  final today = Day(2027, 4, 12);
  late AppDatabase db;
  late LedgerStore ledger;
  late YearStore store;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    ledger = LedgerStore(db);
    store = YearStore(db);
  });
  tearDown(() => db.close());

  Period month(int number, [int year = 2027]) =>
      calendar.containing(Day(year, number, 1));

  Future<String> spend(int amount, Day day, {String? goal, int fromGoal = 0}) =>
      ledger.addEntry(
        amount: amount,
        day: day,
        calendar: calendar,
        categoryId: 'builtin-fun',
        note: '$amount',
        goalId: goal,
        fromGoal: fromGoal,
      );

  test('an empty app has no year to choose', () async {
    final data = await store.load(null, calendar, today);
    expect(data.year, 2027);
    expect(data.firstYear, isNull);
    expect(data.months, isEmpty);
    expect(data.expenses, isEmpty);
  });

  test('reads the months there are, and the same ones a year before', () async {
    await spend(1, Day(2025, 11, 3));
    await spend(2, Day(2026, 2, 3));
    await spend(3, Day(2027, 2, 3));
    final now = await store.load(null, calendar, today);
    expect((now.firstYear, now.year, now.lastYear), (2025, 2027, 2027));
    expect(
      [for (final m in now.months) m.period.id],
      ['2027-01', '2027-02', '2027-03', '2027-04'],
    );
    expect(
      [for (final m in now.before) m.period.id],
      ['2026-01', '2026-02', '2026-03', '2026-04'],
    );
    // Nothing from before there was anything.
    final first = await store.load(2025, calendar, today);
    expect([for (final m in first.months) m.period.id], ['2025-11', '2025-12']);
    expect(first.before, isEmpty);
    final second = await store.load(2026, calendar, today);
    expect(second.months, hasLength(12));
    expect(
      [for (final m in second.before) m.period.id],
      ['2025-11', '2025-12'],
    );
  });

  test('compares all months of a year with a new start day', () async {
    final changed = MonthCalendar(const StartDay(10))
        .changedTo(const StartDay(20), Day(2027, 3, 12));
    for (final day in [Day(2026, 1, 12), Day(2027, 1, 12)]) {
      await ledger.addEntry(
        amount: 5,
        day: day,
        calendar: changed,
        categoryId: 'builtin-fun',
      );
    }
    final data = await store.load(2027, changed, Day(2027, 12, 25));
    expect([for (final m in data.months) m.period.id], hasLength(11));
    expect(data.before.first.period.id, '2026-01');
    expect(data.before.first.entries, hasLength(1));
  });

  test('begins with the year that has just ended in January', () async {
    await spend(1, Day(2026, 5, 3));
    final january = Day(2027, 1, 20);
    expect((await store.load(null, calendar, january)).year, 2026);
    expect((await store.load(2027, calendar, january)).year, 2027);
    expect((await store.load(null, calendar, Day(2027, 2, 1))).year, 2027);
    // The first month of all is all there is.
    expect((await store.load(null, calendar, Day(2026, 5, 9))).year, 2026);
  });

  test('its months are those of the Month screen', () async {
    await fillSample(db);
    final data = await store.load(null, sampleCalendar, sampleToday);
    for (final month in data.months) {
      final alone = await ledger.month(month.period, sampleCalendar);
      final (a, b) = (month.summary(sampleToday), alone.summary(sampleToday));
      expect(a.left, b.left, reason: '${month.period}');
      expect(a.untracked, b.untracked);
      expect(a.byCategory, b.byCategory);
    }
  });

  test('the biggest expenses are what they really cost', () async {
    final goal = await GoalStore(db)
        .add(name: 'Phone', type: GoalType.want, target: 5000, opening: 5000);
    final returned = await spend(9000, Day(2026, 6, 1));
    // Back in another year.
    await ledger.saveMoneyBack(
      expenseId: returned,
      amount: 8500,
      day: Day(2027, 1, 2),
      calendar: calendar,
    );
    await spend(7000, Day(2026, 7, 1), goal: goal, fromGoal: 4000);
    await ledger.deleteEntry(await spend(99999, Day(2026, 7, 2)));
    for (final amount in [100, 200, 300, 400]) {
      await spend(amount, Day(2026, 8, 1));
    }
    await spend(88888, Day(2027, 1, 1));
    final data = await store.load(2026, calendar, today);
    expect(
      [for (final e in data.expenses) (e.amount, e.fromGoal)],
      [(7000, 4000), (500, 0), (400, 0), (300, 0), (200, 0)],
    );
  });

  test('bills are read with the year before, and only once paid', () async {
    Future<void> bill(Period period, int? paid) async {
      final id = await ledger.addFixed(
        period: period,
        calendar: calendar,
        name: 'Net',
        planned: 100,
        categoryId: 'builtin-utilities',
      );
      if (paid != null) await ledger.markPaid(id, actual: paid);
    }

    await bill(month(12, 2025), 90);
    await bill(month(12, 2026), 110);
    await bill(month(2), 120);
    await bill(month(3), null);
    final data = await store.load(2027, calendar, today);
    expect(
      [for (final p in data.paidBills) (p.period.id, p.amount, p.planned)],
      [('2026-12', 110, 100), ('2027-02', 120, 100)],
    );
    expect((await store.load(2025, calendar, today)).paidBills, hasLength(1));
  });

  group('bills with a rhythm of their own', () {
    Future<String> yearly(Period period, Day first) => ledger.addFixed(
      period: period,
      calendar: calendar,
      name: 'Insurance',
      planned: 1200000,
      categoryId: 'builtin-health',
      rhythm: BillRhythm(BillRepeat.month, 12, first, dueDay: first.day),
    );

    test('are known by the years in which they come', () async {
      final item = await yearly(month(3, 2026), Day(2026, 3, 10));
      final data = await store.load(2027, calendar, today);
      final id = (await ledger.fixedItem(item))!.seriesId;
      // Not paid yet in either year.
      expect(data.yearlyBills, {
        id: {2026, 2028},
      });
      await ledger.markPaid(item, actual: 1100000);
      final paid = (await store.load(2027, calendar, today)).paidBills.single;
      expect(
        (paid.amount, paid.day, paid.rhythm.isYearly),
        (1100000, Day(2026, 3, 10), true),
      );
      await ledger.endBill(id, from: today);
      expect((await store.load(2027, calendar, today)).yearlyBills, {
        id: {2026},
      });
    });

    test('that are only kept for later are in no month', () async {
      final item = await yearly(month(2), Day(2027, 9, 1));
      expect((await ledger.fixedItem(item))!.occurrence, 0);
      final data = await store.load(2027, calendar, today);
      expect(data.paidBills, isEmpty);
      expect(data.firstYear, isNull);
      // Also when somebody has set it to paid in a file.
      await db.customStatement("UPDATE fixed_items SET status = 'paid'");
      expect((await store.load(2027, calendar, today)).paidBills, isEmpty);
    });
  });

  test('goals come with everything that moved, oldest first', () async {
    final goals = GoalStore(db);
    final id = await goals.add(name: 'Trip', type: GoalType.trip, target: 500);
    await goals.setAside({id: 300}, period: month(2), day: Day(2027, 2, 9));
    await goals.setAside(
      {id: 200},
      period: month(12, 2026),
      day: Day(2026, 12, 9),
    );
    final data = await store.load(null, calendar, today);
    expect([for (final m in data.goals.single.moves) m.charge], [200, 300]);
    expect(finishedGoals(data.goals, 2027).single.period, month(2));
  });

  test('looks again after a change', () async {
    final sums = store
        .watch(2027, calendar, today)
        .map((data) => data.expenses.length);
    final seen = expectLater(sums, emitsThrough(1));
    await spend(5, Day(2027, 1, 5));
    await seen;
  });

  test('looks again when something is lent or a rhythm changes', () async {
    await spend(5, Day(2027, 1, 5));
    final item = await ledger.addFixed(
      period: month(1),
      calendar: calendar,
      name: 'Insurance',
      planned: 100,
      categoryId: 'builtin-health',
      rhythm: BillRhythm(BillRepeat.month, 12, Day(2027, 1, 9)),
    );
    final seen = <(int, int)>[];
    final listening = store.watch(2027, calendar, today).listen((data) {
      final lent = data.months.first.summary(today).lent;
      seen.add((lent, data.yearlyBills.values.firstOrNull?.length ?? 0));
    });
    Future<void> rest() =>
        Future<void>.delayed(const Duration(milliseconds: 60));
    await rest();
    await DebtStore(db).add(
      name: 'Ravi',
      kind: DebtMoveKind.lent,
      amount: 700,
      day: Day(2027, 1, 6),
      calendar: calendar,
    );
    await rest();
    await ledger.endBill(
      (await ledger.fixedItem(item))!.seriesId,
      from: Day(2027, 2, 1),
    );
    await rest();
    await listening.cancel();
    expect(seen.toSet(), {(0, 2), (700, 2), (700, 1)});
  });
}
