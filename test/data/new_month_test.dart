import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final may = calendar.after(april);
final june = calendar.after(may);
final inMay = Day(2027, 5, 3);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  Future<MonthData> month(Period period) =>
      store.watchMonth(period, calendar).first;

  Future<String> bill(String name, int amount, {Day? lastDay}) =>
      store.addFixed(
        period: april,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-home',
        dueDay: 31,
        lastDay: lastDay,
      );

  Future<CopyPlan> planFor(Period to, {Period? from}) async => CopyPlan.of(
    from: await store.copySources(from ?? april),
    to: to,
    calendar: calendar,
    existing: {for (final i in (await month(to)).fixed) i.seriesId},
  );

  Future<MonthStart> start(
    Period to, {
    Period? from,
    ({int decidedOn, int carryIn})? carry,
  }) async => store.startMonth(
    period: to,
    copy: [
      for (final row in (await planFor(to, from: from)).ready)
        (row: row, planned: row.source.planned),
    ],
    carry: carry,
  );

  test('copies everything as unpaid, with this month\'s dates', () async {
    await store.markPaid(await bill('Rent', 8000), actual: 8200);
    await store.markSkipped(await bill('Gym', 1000));
    expect((await month(may)).needsSetup, isTrue);

    expect((await start(may)).added, 2);
    final data = await month(may);
    expect(data.needsSetup, isFalse);
    expect(data.fixed.map((i) => (i.name, i.planned, i.status, i.actual)), [
      ('Rent', 8000, FixedStatus.open, null),
      ('Gym', 1000, FixedStatus.open, null),
    ]);
    expect(data.fixed.first.dueDate, Day(2027, 5, 31));
    // The month copied from is unchanged.
    expect((await month(april)).fixed.first.actual, 8200);
  });

  test('copying twice, or from an old screen, adds nothing', () async {
    await bill('Rent', 8000);
    final old = await planFor(may);
    final copy = [
      for (final row in old.ready) (row: row, planned: row.source.planned),
    ];
    await Future.wait([
      store.startMonth(period: may, copy: copy),
      store.startMonth(period: may, copy: copy),
    ]);
    expect((await month(may)).fixed, hasLength(1));
    expect((await start(may)).added, 0);
  });

  test('editing one month never changes another', () async {
    await bill('Rent', 8000);
    await start(may);
    final item = (await month(may)).fixed.single;
    await store.updateFixed(
      item,
      calendar: calendar,
      today: may.start,
      name: 'New flat',
      planned: 9000,
      categoryId: 'builtin-family',
      dueDay: 3,
      lastDay: null,
    );
    final before = (await month(april)).fixed.single;
    expect((before.name, before.planned), ('Rent', 8000));
    expect(before.dueDate, Day(2027, 4, 30));
    expect((await month(may)).fixed.single.dueDate, Day(2027, 5, 3));
  });

  test('a deleted bill can be copied again', () async {
    await bill('Rent', 8000);
    await start(may);
    final item = (await month(may)).fixed.single;
    await store.markPaid(item.id, actual: 1);
    await store.deleteFixed(item.id);
    expect((await start(may)).added, 1);
    final again = (await month(may)).fixed.single;
    expect(
      (again.planned, again.status, again.actual),
      (8000, FixedStatus.open, null),
    );
  });

  test('undo takes back that copy and nothing else', () async {
    await bill('Rent', 8000);
    await bill('Phone', 500);
    final mine = await store.addFixed(
      period: may,
      calendar: calendar,
      name: 'Course',
      planned: 700,
      categoryId: 'builtin-other',
    );
    final started = await start(may, carry: (decidedOn: 2300, carryIn: 2300));
    final rent = (await month(may)).fixed.firstWhere((i) => i.name == 'Rent');
    // Paid since the copy, so taking it back would lose something.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await store.markPaid(rent.id);

    await store.undoStart(started);
    final data = await month(may);
    expect(data.fixed.map((i) => i.name).toSet(), {'Rent', 'Course'});
    expect(data.fixed.map((i) => i.id), contains(mine));
    expect((data.carryIn, data.carryDecidedOn, data.isSetUp), (0, null, false));
  });

  test('a loan stops after its last month', () async {
    await bill('Loan', 7000, lastDay: may.lastDay);
    await bill('Rent', 8000);
    await start(may);
    expect((await month(may)).fixed, hasLength(2));
    await start(june, from: may);
    expect((await month(june)).fixed.single.name, 'Rent');
  });

  test('a month can be started after months were missed', () async {
    await bill('Rent', 8000);
    final september = calendar.containing(Day(2027, 9, 1));
    final data = await month(september);
    expect(data.copySources, [april]);
    expect(data.needsSetup, isTrue);
    await start(september, from: data.copySources.first);
    expect((await month(september)).fixed, hasLength(1));
  });

  group('leftover money', () {
    Future<void> finishApril({required int spent}) async {
      await store.setSalary(20000, period: april, onlyThisMonth: false);
      await bill('Rent', 8000);
      await store.addEntry(
        amount: spent,
        day: Day(2027, 4, 9),
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await start(may);
    }

    test('is asked about, and changes nothing until decided', () async {
      await finishApril(spent: 9700);
      final data = await month(may);
      expect(data.undecidedCarry(inMay), 2300);
      expect(data.summary(inMay).left, 12000);
      // While April is still running there is nothing to decide.
      expect(data.undecidedCarry(Day(2027, 4, 20)), isNull);
    });

    test('an overspend starts the month lower', () async {
      await finishApril(spent: 14300);
      expect((await month(may)).undecidedCarry(inMay), -2300);
      await store.decideCarry(may, decidedOn: -2300, carryIn: -2300);
      final data = await month(may);
      expect(data.summary(inMay).left, 9700);
      expect(data.undecidedCarry(inMay), isNull);
      expect((await month(april)).summary(inMay).left, -2300);
    });

    test('asks again when the month before changes later', () async {
      await finishApril(spent: 9700);
      await store.decideCarry(may, decidedOn: 2300, carryIn: 2300);
      await store.addEntry(
        amount: 300,
        day: Day(2027, 4, 30),
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      final data = await month(may);
      expect(data.undecidedCarry(inMay), 2000);
      // Not changed silently.
      expect(data.carryIn, 2300);
    });
  });

  test('salary that is late is left out until it arrives', () async {
    await store.setSalary(20000, period: may, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.late, period: may);
    expect((await month(may)).summary(inMay).left, 0);
    await store.setSalaryState(SalaryState.received, period: may);
    final summary = (await month(may)).summary(inMay);
    expect((summary.left, summary.salaryNotReceived), (20000, 0));
    expect((await month(june)).salaryState, SalaryState.expected);
  });

  test('undo of a start keeps a leftover choice made after it', () async {
    await bill('Rent', 8000);
    final started = await start(may);
    await store.decideCarry(may, decidedOn: 2300, carryIn: 2300);
    await store.undoStart(started);
    expect((await month(may)).carryIn, 2300);
  });

  test('a leftover is passed on through a month without entries', () async {
    await store.setSalary(20000, period: april, onlyThisMonth: false);
    await bill('Rent', 8000);
    await store.startMonth(
      period: may,
      copy: const [],
      carry: (decidedOn: 12000, carryIn: 12000),
    );
    expect((await month(june)).undecidedCarry(Day(2027, 6, 2)), 32000);
  });

  test(
    'a bill for the 30th stays when months will start on the last day',
    () async {
      final today = Day(2027, 6, 1);
      final before = MonthCalendar(const StartDay(25));
      await SettingsStore(db).setCalendar(before);
      for (final (name, rhythm) in [
        ('Rent', const BillRhythm.monthly(30)),
        ('Maid', BillRhythm(BillRepeat.month, 1, Day(2027, 5, 30), dueDay: 30)),
        ('Milk', BillRhythm(BillRepeat.week, 1, Day(2027, 5, 26))),
      ]) {
        await store.addFixed(
          period: before.containing(today),
          calendar: before,
          name: name,
          planned: 8000,
          categoryId: 'builtin-home',
          rhythm: rhythm,
        );
      }
      Future<Map<String, List<Day>>> after(StartDay day) async {
        await store.changeStartDay(
          day,
          calendar: await SettingsStore(db).calendar(),
          today: today,
        );
        final now = await SettingsStore(db).calendar();
        final data = await store.month(now.containing(today), now);
        final dates = <String, List<Day>>{};
        for (final item in data.fixed) {
          (dates[item.name] ??= []).add(item.dueDate!);
        }
        return dates;
      }

      final (may30, june29, june30) = (
        Day(2027, 5, 30),
        Day(2027, 6, 29),
        Day(2027, 6, 30),
      );
      final first = await after(const StartDay(1));
      expect(first['Rent'], [may30, june30]);
      expect(first['Maid'], [may30, june30]);
      expect(first['Milk'], contains(june30));
      // The 30th of June is in the next month then, which has one of July.
      final last = await after(StartDay.last);
      expect(last['Rent'], [may30, june29]);
      expect(last['Maid'], [may30, june29]);
      expect(last['Milk'], isNot(contains(june30)));
      expect(last['Milk'], hasLength(first['Milk']!.length - 1));
    },
  );

  group('starting months on another day', () {
    final today = Day(2027, 5, 10);
    Future<StartDayChange> change(int day, {MonthCalendar? from, Day? on}) =>
        store.changeStartDay(
          StartDay(day),
          calendar: from ?? calendar,
          today: on ?? today,
        );
    Future<MonthCalendar> stored() => SettingsStore(db).watchCalendar().first;

    setUp(() async {
      await store.setSalary(60000, period: may, onlyThisMonth: false);
      await store.addFixed(
        period: may,
        calendar: calendar,
        name: 'Rent',
        planned: 8000,
        categoryId: 'builtin-home',
        dueDay: 5,
      );
    });

    test('adds a bill that falls twice, and says so first', () async {
      final plan = await store.planStartDay(
        const StartDay(28),
        calendar: calendar,
        today: today,
      );
      final extra = (plan as StartDayAllowed).extra.single;
      expect(
        (extra.name, extra.amount, extra.date),
        ('Rent', 8000, Day(2027, 6, 5)),
      );
      expect((await month(may)).fixed, hasLength(1));

      await change(28);
      final after = await stored();
      final data = await store.watchMonth(after.containing(today), after).first;
      expect(data.period, Period(Day(2027, 5, 1), Day(2027, 6, 28)));
      expect(data.fixed.map((i) => i.dueDate), [
        Day(2027, 5, 5),
        Day(2027, 6, 5),
      ]);
      expect(data.summary(today).left, 44000);

      // And takes it away again when the month is shortened.
      expect(await change(1, from: after), isA<StartDayAllowed>());
      expect((await month(may)).fixed.single.dueDate, Day(2027, 5, 5));
    });

    test('editing the second payment keeps it in its own month', () async {
      await change(28);
      final after = await stored();
      final second =
          (await store.watchMonth(after.containing(today), after).first)
              .fixed
              .last;
      await store.updateFixed(
        second,
        calendar: after,
        today: today,
        name: 'Rent',
        planned: 8000,
        categoryId: 'builtin-home',
        dueDay: 6,
        lastDay: null,
      );
      expect((await store.fixedItem(second.id))!.dueDate, Day(2027, 6, 6));
    });

    test('waits while a longer month is in its last weeks', () async {
      await change(28);
      final after = await stored();
      final again = await change(1, from: after, on: Day(2027, 6, 10));
      expect(
        (again as StartDayBlocked).problem,
        StartDayProblem.alreadyChanging,
      );
      expect(again.from, Day(2027, 6, 28));
      expect((await stored()).toStored(), after.toStored());
    });

    test('does not strand spending outside a shortened month', () async {
      await change(28);
      final after = await stored();
      await store.addEntry(
        amount: 500,
        day: Day(2027, 6, 10),
        calendar: after,
        categoryId: 'builtin-fun',
      );
      final back = await change(1, from: after);
      expect((back as StartDayBlocked).problem, StartDayProblem.laterDaysInUse);
    });

    test('is stopped by a later month in use, not by an empty one', () async {
      final id = await store.addEntry(
        amount: 500,
        day: Day(2027, 6, 2),
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      final blocked = await change(28);
      expect(
        (blocked as StartDayBlocked).problem,
        StartDayProblem.laterMonthInUse,
      );
      await store.deleteEntry(id);
      expect(await change(28), isA<StartDayAllowed>());
      final after = await stored();
      expect(
        (await store.watchMonth(after.containing(Day(2027, 6, 2)), after).first)
            .period
            .end,
        Day(2027, 6, 28),
      );
    });
  });

  test('the currency unlocks when the only amount is taken back', () async {
    expect(await store.watchHasAmounts().first, isFalse);
    final id = await store.addEntry(
      amount: 180,
      day: inMay,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    expect(await store.watchHasAmounts().first, isTrue);
    await store.deleteEntry(id);
    expect(await store.watchHasAmounts().first, isFalse);
  });

  test('a bill that ends later on its own page is due again', () async {
    await bill('Rent', 8000);
    await bill('Loan', 7000, lastDay: april.lastDay);
    await start(may);
    expect((await month(may)).fixed.map((i) => i.name), ['Rent']);
    Future<void> endOn(Day? lastDay, {int planned = 7000}) async {
      final loan = (await month(april)).fixed
          .firstWhere((i) => i.name == 'Loan');
      await store.updateFixed(
        loan,
        calendar: calendar,
        today: Day(2027, 4, 20),
        name: loan.name,
        planned: planned,
        categoryId: loan.categoryId,
        dueDay: 30,
        lastDay: lastDay,
      );
    }

    Future<List<int>> inMay() async => [
      for (final i in (await month(may)).fixed)
        if (i.name == 'Loan') i.planned,
    ];

    // As it is from now on, and only once.
    await endOn(Day(2027, 12, 31), planned: 7500);
    expect(await inMay(), [7500]);
    await endOn(null);
    expect(await inMay(), [7500]);
    expect((await month(april)).fixed, hasLength(2));
  });

  test(
    'a later end changes nothing before it or in a month that is over',
    () async {
      await bill('Rent', 8000);
      await bill('Loan', 7000, lastDay: april.lastDay);
      await start(may);
      final loan = (await month(april)).fixed
          .firstWhere((i) => i.name == 'Loan');
      Future<void> endOn(Day lastDay, Day today) => store.updateFixed(
        loan,
        calendar: calendar,
        today: today,
        name: loan.name,
        planned: loan.planned,
        categoryId: loan.categoryId,
        dueDay: 30,
        lastDay: lastDay,
      );
      // Still ends before it is due in May.
      await endOn(Day(2027, 5, 10), Day(2027, 5, 2));
      expect((await month(may)).fixed, hasLength(1));
      await endOn(Day(2027, 12, 31), Day(2027, 6, 1));
      expect((await month(may)).fixed, hasLength(1));
    },
  );
}
