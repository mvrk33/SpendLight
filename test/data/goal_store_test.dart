import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/goal_plan.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final may = calendar.after(april);
final today = Day(2027, 4, 12);

void main() {
  late AppDatabase db;
  late GoalStore goals;
  late LedgerStore ledger;
  late String trip;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    goals = GoalStore(db);
    ledger = LedgerStore(db);
    await ledger.setSalary(60000, period: april, onlyThisMonth: false);
    trip = await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 24000,
      opening: 4000,
    );
  });
  tearDown(() => db.close());

  Future<MonthSummary> summary([Period? period]) async =>
      (await ledger.month(period ?? april, calendar)).summary(today);
  Future<GoalView> view([String? id]) async =>
      (await goals.one(id ?? trip, april))!;
  Future<String> move(GoalMoveKind kind, int amount, {Period? period}) =>
      goals.addMove(
        trip,
        kind: kind,
        amount: amount,
        period: period ?? april,
        day: (period ?? april).start,
      );
  Future<String> buy(int amount, int fromGoal) => ledger.addEntry(
    amount: amount,
    day: today,
    calendar: calendar,
    categoryId: 'builtin-fun',
    goalId: trip,
    fromGoal: fromGoal,
  );

  test('setting aside counts once, and what was there before never', () async {
    expect((await summary()).left, 60000);
    await move(GoalMoveKind.setAside, 10000);
    expect((await summary()).left, 50000);
    expect(((await view()).balance, (await view()).missing), (14000, 10000));
    await move(GoalMoveKind.takeOut, 2000);
    expect((await summary()).left, 52000);
    expect((await view()).balance, 12000);
  });

  test('a goal is deleted with its history, and comes back whole', () async {
    await move(GoalMoveKind.setAside, 10000);
    await move(GoalMoveKind.takeOut, 2000);
    expect((await summary()).left, 52000);
    final moves = await goals.deleteWithMoves(trip);
    expect(moves, hasLength(2));
    expect(await goals.one(trip, april), isNull);
    expect((await summary()).left, 60000);
    await goals.undoDelete(trip, moves!);
    expect((await summary()).left, 52000);
    expect((await view()).balance, 12000);
  });

  test('one that has paid for something stays', () async {
    await move(GoalMoveKind.setAside, 10000);
    await buy(3000, 3000);
    expect(await goals.deleteWithMoves(trip), isNull);
    expect((await view()).balance, 11000);
  });

  test('a purchase from a goal takes nothing more from the month', () async {
    await move(GoalMoveKind.setAside, 13000);
    await buy(7000, 7000);
    expect((await summary()).left, 47000);
    expect((await view()).balance, 10000);
    // Paying the deposit is progress, not a step back.
    expect((await view()).missing, 7000);
    await buy(12000, 10000);
    expect((await summary()).left, 45000);
    expect((await summary()).paidFromGoals, 17000);
  });

  test('no goal ever pays or gives back more than it has', () async {
    await expectLater(
      buy(9000, 9000),
      throwsA(isA<NotEnoughInGoalException>()),
    );
    expect(await db.select(db.entries).get(), isEmpty);
    await expectLater(
      move(GoalMoveKind.takeOut, 4001),
      throwsA(isA<NotEnoughInGoalException>()),
    );
    final aside = await move(GoalMoveKind.setAside, 5000);
    await buy(9000, 9000);
    // The money is spent, so setting it aside cannot be undone any more.
    await expectLater(
      goals.removeMoves([aside]),
      throwsA(isA<NotEnoughInGoalException>()),
    );
    expect((await view()).balance, 0);
  });

  test('money back returns to the goal first', () async {
    await move(GoalMoveKind.setAside, 3000);
    final id = await buy(10000, 7000);
    expect((await summary()).left, 54000);
    Future<String> back(int amount, {String? id_}) => ledger.saveMoneyBack(
      id: id_,
      expenseId: id,
      amount: amount,
      day: today,
      calendar: calendar,
    );
    final first = await back(5000);
    expect(((await view()).balance, (await summary()).left), (5000, 54000));
    await back(4000);
    expect(((await view()).balance, (await summary()).left), (7000, 56000));
    // Changing one of them shares it out again.
    await back(1000, id_: first);
    expect(((await view()).balance, (await summary()).left), (5000, 54000));
  });

  test('a yearly bill saved for monthly costs its price once', () async {
    final insurance = await goals.add(
      name: 'Insurance',
      type: GoalType.yearly,
      target: 1200,
      repeatMonths: 12,
      date: Day(2028, 3, 10),
    );
    var taken = 0;
    var period = april;
    for (var i = 0; i < 12; i++) {
      await goals.setAside({insurance: 100}, period: period, day: period.start);
      if (i == 11) {
        final bill = await ledger.addFixed(
          period: period,
          calendar: calendar,
          name: 'Insurance',
          planned: 1200,
          categoryId: 'builtin-health',
          goalId: insurance,
          fromGoal: 1200,
        );
        expect((await view(insurance)).balance, 0);
        await ledger.markPaid(bill);
      }
      final s = await summary(period);
      taken += s.moneyIn - s.left;
      period = calendar.after(period);
    }
    expect(taken, 1200);
    expect((await view(insurance)).balance, 0);
  });

  test('moving money between goals leaves the month alone', () async {
    final gift = await goals.add(
      name: 'Gift',
      type: GoalType.gift,
      target: 5000,
    );
    await goals.transfer(
      from: trip,
      to: gift,
      amount: 4000,
      period: april,
      day: today,
    );
    expect((await summary()).left, 60000);
    expect(((await view()).balance, (await view(gift)).balance), (0, 4000));
  });

  test('the next round starts with what was left over', () async {
    final id = await goals.add(
      name: 'Insurance',
      type: GoalType.yearly,
      target: 1000,
      opening: 1100,
      repeatMonths: 12,
      date: Day(2028, 2, 29),
    );
    final next = (await goals.startNext(
      await view(id),
      period: april,
      day: today,
    ))!.id;
    final view_ = await view(next);
    expect((view_.balance, view_.goal.date), (1100, Day(2029, 2, 28)));
    expect((await view(id)).goal.state, GoalState.done);
    expect((await view(id)).balance, 0);
    expect((await summary()).left, 60000);
  });

  test('taking the monthly amount back leaves later changes alone', () async {
    await goals.setMonthly(trip, 3800);
    await goals.update(
      trip,
      name: 'Goa and Hampi',
      type: GoalType.trip,
      target: 80000,
      opening: 4000,
      date: null,
      monthly: 3800,
      repeatMonths: null,
    );
    await goals.undoMonthly(trip, from: 3800, to: null);
    var goal = (await view()).goal;
    expect(
      (goal.name, goal.target, goal.monthly),
      ('Goa and Hampi', 80000, null),
    );
    // Another amount since then is not touched.
    await goals.setMonthly(trip, 5000);
    await goals.undoMonthly(trip, from: 3800, to: null);
    goal = (await view()).goal;
    expect(goal.monthly, 5000);
  });

  test('a used goal is kept, an unused one can go', () async {
    await move(GoalMoveKind.setAside, 100);
    expect(await goals.deleteIfUnused(trip), isFalse);
    final idea = await goals.add(name: 'Idea', type: GoalType.want, target: 1);
    expect(await goals.deleteIfUnused(idea), isTrue);
    expect((await goals.all(april)).map((g) => g.goal.id), [trip]);
  });

  test('amounts and limits change from a month on', () async {
    await goals.setMonthlyAmount(10000, period: april);
    await goals.setMonthlyAmount(12000, period: may);
    await goals.setLimits({'want': 9000, 'need': 30000}, period: april);
    await goals.setLimits({'want': null}, period: may);
    final a = await ledger.month(april, calendar);
    final m = await ledger.month(may, calendar);
    expect((a.goalAmount, m.goalAmount), (10000, 12000));
    expect(a.limits, {'want': 9000, 'need': 30000});
    expect(m.limits, {'need': 30000});
    // Limits warn, and never change what is left.
    expect(a.summary(today).left, 60000);
  });

  test('money set aside after a balance check was still in hand', () async {
    await ledger.setSalaryState(SalaryState.received, period: april);
    await ledger.checkBalance(period: april, day: today, inHand: 60000);
    expect((await summary()).left, 60000);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await goals.setAside({trip: 5000}, period: april, day: today);
    final s = await summary();
    expect((s.untracked, s.balanceAdjustment, s.left), (0, 0, 55000));
  });

  test('a new month can set money aside, and undo takes it back', () async {
    final start = await ledger.startMonth(
      period: may,
      copy: const [],
      setAside: {trip: 3000},
    );
    expect((await summary(may)).goals, 3000);
    await ledger.undoStart(start);
    expect((await summary(may)).goals, 0);
    expect((await view()).balance, 4000);
  });

  test('money back that a goal needs cannot simply be deleted', () async {
    await move(GoalMoveKind.setAside, 1000);
    final expense = await buy(5000, 5000);
    final back = await ledger.saveMoneyBack(
      expenseId: expense,
      amount: 3000,
      day: today,
      calendar: calendar,
    );
    expect((await view()).balance, 3000);
    await buy(2000, 2000);
    await expectLater(
      ledger.deleteEntry(back),
      throwsA(isA<NotEnoughInGoalException>()),
    );
    // Nothing of the refused change stays behind.
    expect((await view()).balance, 1000);
  });

  test(
    'a bill opened again takes its goal money again, or not at all',
    () async {
      final id = await ledger.addFixed(
        period: april,
        calendar: calendar,
        name: 'Flight',
        planned: 4000,
        categoryId: 'builtin-fun',
        goalId: trip,
        fromGoal: 4000,
      );
      expect((await view()).balance, 0);
      await ledger.markSkipped(id);
      expect((await view()).balance, 4000);
      await buy(1000, 1000);
      await expectLater(
        ledger.markOpen(id),
        throwsA(isA<NotEnoughInGoalException>()),
      );
      expect((await ledger.fixedItem(id))!.status, FixedStatus.skipped);
    },
  );

  test('what was saved before cannot shrink below what was spent', () async {
    await buy(3000, 3000);
    await expectLater(
      goals.update(
        trip,
        name: 'Goa',
        type: GoalType.trip,
        target: 24000,
        opening: 2000,
        date: null,
        monthly: null,
        repeatMonths: null,
      ),
      throwsA(isA<NotEnoughInGoalException>()),
    );
    expect((await view()).goal.opening, 4000);
  });

  test('the history shows everything that changed a goal', () async {
    await move(GoalMoveKind.setAside, 2000);
    final expense = await buy(3000, 2500);
    await ledger.saveMoneyBack(
      expenseId: expense,
      amount: 500,
      day: today,
      calendar: calendar,
    );
    final history = await goals.watchHistory(trip).first;
    expect(
      {for (final event in history) (event.kind, event.amount)},
      {
        (GoalEventKind.setAside, 2000),
        (GoalEventKind.expense, 2500),
        (GoalEventKind.moneyBack, 500),
      },
    );
    var sum = 4000;
    for (final event in history) {
      sum += event.isIn ? event.amount : -event.amount;
    }
    expect((await view()).balance, sum);
  });

  test('money taken out of a full goal is missing again', () async {
    final full = await goals.add(
      name: 'Fridge',
      type: GoalType.need,
      target: 24000,
      opening: 24000,
      monthly: 2000,
    );
    await goals.addMove(
      full,
      kind: GoalMoveKind.takeOut,
      amount: 5000,
      period: april,
      day: today,
    );
    final planned = (await view(full)).planned;
    expect((planned.missing, planned.setAsideNow), (5000, 0));
    final share = GoalPlan.of(
      [planned],
      amount: 2000,
      now: april,
      calendar: calendar,
    ).shares.single;
    expect((share.suggested, share.reachedIn!.id), (2000, '2027-06'));
  });

  test('income for a goal changes, goes and comes back with it', () async {
    final id = await ledger.addEntry(
      kind: EntryKind.income,
      amount: 50000,
      day: today,
      calendar: calendar,
      toGoal: trip,
    );
    Future<void> change(int amount, Day day) => ledger.updateEntry(
      id,
      amount: amount,
      day: day,
      calendar: calendar,
      categoryId: null,
      note: '',
    );
    await change(5000, today);
    expect((await view()).balance, 9000);
    expect((await summary()).left, 60000);
    await change(5000, Day(2027, 5, 2));
    expect(((await summary()).left, (await summary(may)).left), (60000, 60000));

    final ids = await ledger.deleteEntry(id);
    expect((await view()).balance, 4000);
    expect((await summary(may)).left, 60000);
    await ledger.restoreEntries(ids);
    expect((await view()).balance, 9000);

    // Spent meanwhile, so it cannot go.
    await buy(9000, 9000);
    await expectLater(
      ledger.deleteEntry(id),
      throwsA(isA<NotEnoughInGoalException>()),
    );
    expect((await summary(may)).extraIncome, 5000);
  });

  test('a goal that was deleted comes back with its money', () async {
    final empty = await goals.add(
      name: 'Bike',
      type: GoalType.want,
      target: 9000,
    );
    Future<int?> balance() async => (await goals.one(empty, april))?.balance;

    final income = await ledger.addEntry(
      kind: EntryKind.income,
      amount: 5000,
      day: today,
      calendar: calendar,
      toGoal: empty,
    );
    final ids = await ledger.deleteEntry(income);
    expect(await goals.deleteIfUnused(empty), isTrue);
    await ledger.restoreEntries(ids);
    expect(await balance(), 5000);

    await ledger.deleteEntry(income);
    final move = await goals.addMove(
      empty,
      kind: GoalMoveKind.setAside,
      amount: 700,
      period: april,
      day: today,
    );
    await goals.removeMoves([move]);
    expect(await goals.deleteIfUnused(empty), isTrue);
    await goals.restoreMoves([move]);
    expect(await balance(), 700);
  });

  test('a set-aside taken back by hand stays away', () async {
    final id = await ledger.addEntry(
      kind: EntryKind.income,
      amount: 5000,
      day: today,
      calendar: calendar,
      toGoal: trip,
    );
    await goals.removeMoves([(await ledger.moveOfIncome(id))!.id]);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await ledger.restoreEntries(await ledger.deleteEntry(id));
    expect((await view()).balance, 4000);
  });

  test('goal amounts and limits lock the currency too', () async {
    final empty = AppDatabase(NativeDatabase.memory());
    addTearDown(empty.close);
    final store = LedgerStore(empty);
    expect(await store.hasAmounts(), isFalse);
    await GoalStore(empty).setMonthlyAmount(5000, period: april);
    expect(await store.hasAmounts(), isTrue);
    await GoalStore(empty).setMonthlyAmount(0, period: april);
    expect(await store.hasAmounts(), isFalse);
    await GoalStore(empty).setLimits({'want': 5000}, period: april);
    expect(await store.hasAmounts(), isTrue);
  });

  test(
    'the next round is never in the past, starts once and is undone',
    () async {
      final id = await goals.add(
        name: 'Water',
        type: GoalType.yearly,
        target: 3000,
        opening: 1000,
        date: Day(2025, 1, 31),
        repeatMonths: 3,
      );
      final old = await view(id);
      final next = (await goals.startNext(old, period: april, day: today))!;
      // 30 April, because it is counted from the 31st.
      expect((await view(next.id)).goal.date, Day(2027, 4, 30));
      expect((await view(next.id)).balance, 1000);
      expect(await goals.startNext(old, period: april, day: today), isNull);
      expect(await goals.all(april), hasLength(3));

      await goals.undoNext(old, next);
      expect(await goals.one(next.id, april), isNull);
      expect((await view(id)).goal.state, GoalState.active);
      expect((await view(id)).balance, 1000);
    },
  );

  test('money for an open bill is kept, not spent', () async {
    final id = await ledger.addFixed(
      period: april,
      calendar: calendar,
      name: 'Flight',
      planned: 3000,
      categoryId: 'builtin-fun',
      goalId: trip,
      fromGoal: 3000,
    );
    expect(((await view()).spent, (await view()).reserved), (3000, 3000));
    expect(
      (await goals.watchHistory(trip).first).single.kind,
      GoalEventKind.openBill,
    );
    await ledger.markPaid(id);
    expect(((await view()).spent, (await view()).reserved), (3000, 0));
  });

  test(
    'a planned set-aside lowers the preview, whatever was checked',
    () async {
      await ledger.setSalaryState(SalaryState.received, period: april);
      await ledger.checkBalance(period: april, day: today, inHand: 59000);
      final data = await ledger.month(april, calendar);
      expect(data.summary(today).left, 59000);
      expect(data.summary(today, setAside: 3000).left, 56000);
    },
  );

  test('a repeat due on the 31st returns to the 31st', () async {
    var id = await goals.add(
      name: 'Water',
      type: GoalType.yearly,
      target: 3000,
      date: Day(2027, 1, 31),
      repeatMonths: 3,
    );
    final dates = <String>[];
    for (final day in [Day(2027, 2, 5), Day(2027, 5, 5), Day(2027, 8, 5)]) {
      final next = await goals.startNext(
        await view(id),
        period: calendar.containing(day),
        day: day,
      );
      id = next!.id;
      dates.add('${(await view(id)).goal.date}');
    }
    expect(dates, ['2027-04-30', '2027-07-31', '2027-10-31']);
  });
}
