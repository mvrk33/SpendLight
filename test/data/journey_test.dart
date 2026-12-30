import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';

import '../app/pump_app.dart';

/// Several months in a row, with amounts that were worked out by hand.
void main() {
  late AppDatabase db;
  late LedgerStore store;
  final calendar = MonthCalendar(const StartDay(1));
  final april = calendar.containing(Day(2027, 4, 1));
  final may = calendar.after(april);
  final june = calendar.after(may);
  final july = calendar.after(june);

  setUp(() {
    db = memoryDatabase();
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  Future<int> left(Period month, [Day? on]) async =>
      (await store.month(month, calendar)).summary(on ?? month.start).left;

  Future<List<String>> bills(Period month) async => [
    for (final bill in (await store.month(month, calendar)).fixed) bill.name,
  ];

  Future<void> copyInto(Period month) async => store.startMonth(
    period: month,
    copy: [
      for (final row in CopyPlan.of(
        from: await store.copySources(calendar.before(month)),
        to: month,
        calendar: calendar,
        existing: {
          for (final item in (await store.month(month, calendar)).fixed)
            item.seriesId,
        },
      ).ready)
        (row: row, planned: row.source.planned),
    ],
  );

  test(
    'payments that come once or three times leave when they are over',
    () async {
      await store.setSalary(5000000, period: april, onlyThisMonth: false);
      Future<String> plan(
        String name,
        int amount,
        BillRhythm rhythm, {
        Day? lastDay,
      }) => store.addFixed(
        period: april,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-other',
        dueDay: rhythm.dueDay,
        rhythm: rhythm.isOrdinary ? null : rhythm,
        lastDay: lastDay,
      );
      await plan('Rent', 1500000, const BillRhythm.monthly(5));
      await plan('Bike service', 150000, BillRhythm.once(Day(2027, 4, 20)));
      await plan('Insurance', 320000, BillRhythm.once(Day(2027, 6, 3)));
      // April, May and June.
      await plan(
        'Gold',
        500000,
        const BillRhythm.monthly(10),
        lastDay: Day(2027, 6, 10),
      );

      expect(
        await bills(april),
        unorderedEquals(['Rent', 'Bike service', 'Gold']),
      );
      // 50,000 less 15,000, 1,500 and 5,000.
      expect(await left(april), 2850000);

      await copyInto(may);
      expect(await bills(may), unorderedEquals(['Rent', 'Gold']));
      expect(await left(may), 3000000);
      await copyInto(june);
      expect(await bills(june), unorderedEquals(['Rent', 'Gold', 'Insurance']));
      // 50,000 less 15,000, 5,000 and 3,200.
      expect(await left(june), 2680000);
      await copyInto(july);
      expect(await bills(july), ['Rent']);
      expect(await left(july), 3500000);
    },
  );

  test('a gift that is saved for is paid without touching the month', () async {
    await store.setSalary(5000000, period: april, onlyThisMonth: false);
    final goals = GoalStore(db);
    final gift = await goals.add(
      name: 'Gift',
      type: GoalType.gift,
      target: 300000,
      date: Day(2027, 6, 15),
    );
    for (final month in [april, may, june]) {
      await goals.setAside(
        {gift: 100000},
        period: month,
        day: month.start.addDays(2),
      );
      // Only this month's part leaves it.
      expect(await left(month), 4900000, reason: month.id);
    }
    await store.addEntry(
      amount: 320000,
      day: Day(2027, 6, 14),
      calendar: calendar,
      categoryId: 'builtin-gifts',
      note: 'Watch',
      goalId: gift,
      fromGoal: 300000,
    );
    // 200 more than was saved comes out of June.
    expect(await left(june, Day(2027, 6, 14)), 4880000);
    expect((await goals.one(gift, june))!.balance, 0);
  });

  test('an expense that becomes the payment of a bill counts once', () async {
    await store.setSalary(5000000, period: april, onlyThisMonth: false);
    final bill = await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Coaching',
      planned: 200000,
      categoryId: 'builtin-family',
      dueDay: 8,
    );
    final expense = await store.addEntry(
      amount: 210000,
      day: Day(2027, 4, 9),
      calendar: calendar,
      categoryId: 'builtin-other',
      note: 'Ravi Kumar',
    );
    expect(await left(april), 5000000 - 200000 - 210000);
    final undo = await store.payWithEntry(billId: bill, entryId: expense);
    // What was really paid, and nothing beside it.
    expect(await left(april), 5000000 - 210000);
    await store.undoPayWithEntry(undo!);
    expect(await left(april), 5000000 - 200000 - 210000);
  });
}
