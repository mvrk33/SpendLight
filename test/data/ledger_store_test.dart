import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

const startDay = StartDay(1);
final calendar = MonthCalendar(startDay);
final april = Period.startingIn(2027, 4, startDay);
final may = Period.startingIn(2027, 5, startDay);
final today = Day(2027, 4, 12);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  Future<MonthData> month([Period? period]) =>
      store.watchMonth(period ?? april, calendar).first;
  Future<MonthSummary> summary([Period? period]) async =>
      (await month(period)).summary(today);
  Future<String> rent({int planned = 8000}) => store.addFixed(
    period: april,
    calendar: calendar,
    name: 'Rent',
    planned: planned,
    categoryId: 'builtin-home',
    dueDay: 31,
  );
  Future<String> spend(int amount, {Day? day}) => store.addEntry(
    amount: amount,
    day: day ?? today,
    calendar: calendar,
    categoryId: 'builtin-groceries',
  );
  Future<void> salary(int amount, Period from, {bool only = false}) =>
      store.setSalary(amount, period: from, onlyThisMonth: only);

  test('looking at a month saves nothing', () async {
    expect((await month()).isEmpty, isTrue);
    expect(await db.select(db.budgetMonths).get(), isEmpty);
  });

  test('a raise never changes earlier months', () async {
    await salary(50000, april);
    await salary(60000, may);
    expect((await month()).salary, 50000);
    expect((await month(may)).salary, 60000);
    expect((await month(Period.startingIn(2027, 9, startDay))).salary, 60000);
    expect((await month(Period.startingIn(2027, 3, startDay))).salary, isNull);
  });

  test('a one-month salary does not reach the next month', () async {
    await salary(50000, april);
    await salary(42000, april, only: true);
    expect((await month()).salary, 42000);
    expect((await month(may)).salary, 50000);
  });

  test('paying, correcting and skipping a fixed expense', () async {
    await salary(60000, april);
    final id = await rent();
    expect((await summary()).left, 52000);
    await store.markPaid(id);
    expect((await summary()).left, 52000);
    await store.markPaid(id, actual: 8200);
    expect((await summary()).left, 51800);
    await store.markOpen(id);
    expect((await summary()).left, 52000);
    await store.markSkipped(id);
    expect((await summary()).left, 60000);
  });

  test('a due day of 31 is shown as 30 April', () async {
    await rent();
    expect((await month()).fixed.single.dueDate, Day(2027, 4, 30));
    expect((await store.seriesOf((await month()).fixed.single)).dueDay, 31);
  });

  test('removing a paid bill can keep the payment', () async {
    await salary(60000, april);
    final id = await rent();
    await store.markPaid(id, actual: 8200);
    await store.moveFixedToSpending((await month()).fixed.single, today);
    final data = await month();
    expect(data.fixed, isEmpty);
    expect(data.entries.single.note, 'Rent');
    expect(data.summary(today).left, 51800);
  });

  test('an expense goes to the month of its date, and can be undone', () async {
    final id = await spend(180, day: Day(2027, 5, 2));
    expect((await month()).entries, isEmpty);
    expect((await month(may)).entries.single.amount, 180);
    await store.deleteEntry(id);
    expect((await month(may)).entries, isEmpty);
    await store.restoreEntries([id]);
    expect((await month(may)).entries, hasLength(1));
    await store.updateEntry(
      id,
      amount: 200,
      day: today,
      calendar: calendar,
      categoryId: 'builtin-fun',
      note: 'Cinema',
    );
    expect((await month(may)).entries, isEmpty);
    expect((await summary()).wants, 200);
  });

  test('the open month updates after every change', () async {
    final lefts = store
        .watchMonth(april, calendar)
        .map((m) => m.summary(today).left);
    final seen = expectLater(
      lefts,
      emitsInOrder([0, emitsThrough(60000), emitsThrough(59820)]),
    );
    await pumpEventQueue();
    await salary(60000, april);
    await pumpEventQueue();
    await spend(180);
    await seen;
  });

  test('the database itself refuses impossible values', () async {
    await expectLater(spend(0), throwsA(anything));
    await expectLater(spend(-5), throwsA(anything));
    expect((await month()).entries, isEmpty);

    await rent();
    final row = (await month()).fixed.single;
    await expectLater(
      db
          .into(db.fixedItems)
          .insert(row.copyWith(id: 'copy').toCompanion(false)),
      throwsA(anything),
      reason: 'the same expense twice in one month',
    );
  });

  group('money back', () {
    late String dinner;

    setUp(() async {
      await salary(60000, april);
      dinner = await store.addEntry(
        amount: 2400,
        day: today,
        calendar: calendar,
        categoryId: 'builtin-eatingOut',
      );
    });

    Future<String> back(int amount, {Day? day, String? id}) =>
        store.saveMoneyBack(
          id: id,
          expenseId: dinner,
          amount: amount,
          day: day ?? today,
          calendar: calendar,
        );

    test('lowers its own category and is not income', () async {
      await back(1600);
      final data = await month();
      final s = data.summary(today);
      expect((s.moneyIn, s.spent, s.wants), (60000, 800, 800));
      expect(data.cameBack, {dinner: 1600});
    });

    test('counts when it comes, so a finished month stays', () async {
      await back(2400, day: Day(2027, 5, 3));
      expect((await summary()).spent, 2400);
      expect((await month()).cameBack, {dinner: 2400});
      expect((await summary(may)).spent, -2400);
    });

    test('is never more than the expense', () async {
      final first = await back(1600);
      await expectLater(back(900), throwsA(isA<MoreCameBackException>()));
      await back(800);
      await expectLater(
        back(1700, id: first),
        throwsA(isA<MoreCameBackException>()),
      );
      await expectLater(
        store.updateEntry(
          dinner,
          amount: 2000,
          day: today,
          calendar: calendar,
          categoryId: 'builtin-fun',
          note: '',
        ),
        throwsA(isA<MoreCameBackException>()),
      );
      expect((await summary()).spent, 0);
    });

    test('goes and returns together with its expense', () async {
      await back(1600);
      final ids = await store.deleteEntry(dinner);
      expect((await month()).entries, isEmpty);
      await store.restoreEntries(ids);
      expect((await summary()).spent, 800);
    });
  });

  group('balance check', () {
    test('counts what was forgotten, and undo takes it all back', () async {
      await salary(20000, april);
      final id = await rent(planned: 6600);
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Loan',
        planned: 4000,
        categoryId: 'builtin-loans',
      );
      await store.addEntry(
        amount: 4000,
        day: today,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      final undo = await store.checkBalance(
        period: april,
        day: today,
        inHand: 7100,
        alsoPaid: {id},
        salaryArrived: true,
      );
      var s = await summary();
      expect((s.untracked, s.left, s.salaryNotReceived), (2300, 3100, 0));

      final forgotten = await spend(800, day: Day(2027, 4, 9));
      s = await summary();
      expect((s.untracked, s.left), (1500, 3100));
      await store.deleteEntry(forgotten);
      expect((await summary()).untracked, 2300);

      await store.undoBalance(undo);
      final data = await month();
      expect(data.check, isNull);
      expect(data.salaryState, SalaryState.expected);
      expect(data.fixed.every((i) => i.status == FixedStatus.open), isTrue);
      expect((await summary()).left, 5400);
    });

    test('cash and card bills are neither needs nor wants', () async {
      await store.addEntry(
        amount: 500,
        day: today,
        calendar: calendar,
        categoryId: 'builtin-cash',
      );
      final s = await summary();
      expect((s.wants, s.needs, s.unsorted), (0, 0, 500));
    });
  });
}
