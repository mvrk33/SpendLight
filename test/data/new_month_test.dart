import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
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

  Future<String> bill(String name, int amount, {String? lastMonth}) =>
      store.addFixed(
        period: april,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-home',
        dueDay: 31,
        lastMonth: lastMonth,
      );

  Future<CopyPlan> planFor(Period to, {Period? from}) async => CopyPlan.of(
    from: await store.copySources(from ?? april),
    to: to,
    startDay: const StartDay(1),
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
      period: may,
      calendar: calendar,
      name: 'New flat',
      planned: 9000,
      categoryId: 'builtin-family',
      dueDay: 3,
      lastMonth: null,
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
    await bill('Loan', 7000, lastMonth: '2027-05');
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

  test('data from the version before is kept when upgrading', () async {
    final folder = await Directory.systemTemp.createTemp('spendlight_v2');
    addTearDown(() => folder.delete(recursive: true));
    final file = File(p.join(folder.path, 'v2.db'));

    final first = AppDatabase(NativeDatabase(file));
    final before = LedgerStore(first);
    await before.setSalary(20000, period: april, onlyThisMonth: false);
    await before.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 8000,
      categoryId: 'builtin-home',
    );
    // Back to how version 2 looked.
    for (final (table, column) in [
      ('budget_months', 'is_set_up'),
      ('budget_months', 'carry_in'),
      ('budget_months', 'carry_decided_on'),
      ('fixed_series', 'last_month'),
      ('fixed_items', 'batch_id'),
    ]) {
      await first.customStatement('ALTER TABLE $table DROP COLUMN $column');
    }
    await first.customStatement('PRAGMA user_version = 2');
    await first.close();

    final second = AppDatabase(NativeDatabase(file));
    final data = await LedgerStore(second).watchMonth(april, calendar).first;
    expect(data.summary(inMay).left, 12000);
    expect((data.carryIn, data.isSetUp), (0, false));
    await second.close();
  });
}
