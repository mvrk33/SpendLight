import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/look.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';

final sampleToday = Day(2027, 5, 12);
final sampleCalendar = MonthCalendar(const StartDay(25));

/// Two months with a bit of everything, starting on the 25th.
Future<void> fillSample(AppDatabase db) async {
  final store = LedgerStore(db);
  final settings = SettingsStore(db);
  final calendar = sampleCalendar;
  final may = calendar.containing(sampleToday);
  final april = calendar.before(may);
  await settings.setCurrency('INR');
  await settings.setCalendar(calendar);
  await settings.changeLook(
    (_) => const Look(mode: LookMode.dark, trueBlack: true),
  );
  await settings.markSetUp();
  await store.setSalary(6000000, period: april, onlyThisMonth: false);
  await store.setSalary(6500050, period: may, onlyThisMonth: true);
  await store.setSalaryState(SalaryState.received, period: april);

  final pets = await CategoryStore(db)
      .add(name: '=Pets, "and" more', bucket: Bucket.want, icon: 'pets');
  final rent = await store.addFixed(
    period: april,
    calendar: calendar,
    name: 'Rent',
    planned: 1800000,
    categoryId: 'builtin-home',
    dueDay: 31,
  );
  await store.addFixed(
    period: april,
    calendar: calendar,
    name: '-Loan',
    planned: 700000,
    categoryId: 'builtin-loans',
    dueDay: 5,
    lastDay: Day(2027, 12, 31),
  );
  await store.markPaid(rent, actual: 1820000);
  final sources = await store.copySources(april);
  await store.startMonth(
    period: may,
    copy: [
      for (final row in CopyPlan.of(
        from: sources,
        to: may,
        calendar: calendar,
        existing: const {},
      ).ready)
        (row: row, planned: row.source.planned),
    ],
    carry: (decidedOn: 5000, carryIn: 5000),
  );
  final dinner = await store.addEntry(
    amount: 240000,
    day: april.lastDay,
    calendar: calendar,
    categoryId: 'builtin-eatingOut',
    note: '"Dinner"\nwith friends; €',
  );
  await store.saveMoneyBack(
    expenseId: dinner,
    amount: 160000,
    day: sampleToday,
    calendar: calendar,
  );
  await store.addEntry(
    amount: 12345,
    day: sampleToday,
    calendar: calendar,
    categoryId: pets,
    note: "'quoted",
  );
  await store.addEntry(
    kind: EntryKind.income,
    amount: 500000,
    day: sampleToday,
    calendar: calendar,
    note: '+Bonus',
  );
  final goals = GoalStore(db);
  await goals.setMonthlyAmount(1000000, period: april);
  await goals.setLimits({'want': 900000}, period: april);
  final trip = await goals.add(
    name: '=Goa trip',
    type: GoalType.trip,
    target: 3000000,
    opening: 200000,
    date: Day(2027, 12, 20),
  );
  await goals.setAside({trip: 700000}, period: april, day: april.start);
  await goals.setAside({trip: 300000}, period: may, day: may.start);
  final booking = await store.addEntry(
    amount: 500000,
    day: sampleToday,
    calendar: calendar,
    categoryId: 'builtin-fun',
    note: 'Hotel',
    goalId: trip,
    fromGoal: 400000,
  );
  await store.saveMoneyBack(
    expenseId: booking,
    amount: 50000,
    day: sampleToday,
    calendar: calendar,
  );
  await store.checkBalance(period: may, day: sampleToday, inHand: 4000000);
  // Removed rows are kept for Undo, but must never come back by themselves.
  await store.deleteEntry(
    await store.addEntry(
      amount: 99,
      day: sampleToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
    ),
  );
}

/// Every total of both months.
Future<List<Object?>> totals(AppDatabase db) async {
  final calendar = await SettingsStore(db).watchCalendar().first;
  final store = LedgerStore(db);
  final may = calendar.containing(sampleToday);
  return [
    for (final period in [calendar.before(may), may])
      await () async {
        final data = await store.watchMonth(period, calendar).first;
        final s = data.summary(sampleToday);
        return (
          '$period',
          s.moneyIn,
          s.fixedPaid,
          s.fixedOpen,
          s.everyday,
          s.untracked,
          s.balanceAdjustment,
          s.left,
          s.goals,
          s.paidFromGoals,
          '${s.needs}/${s.wants}/${s.unsorted}',
          data.entries.length,
          data.fixed.map((f) => '${f.name}${f.dueDate}${f.status}').join(),
          [
            for (final g in await GoalStore(db).all(period))
              '${g.goal.name} ${g.balance} ${g.missing}',
          ].join(),
        );
      }(),
  ];
}
