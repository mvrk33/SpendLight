import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';
import 'package:spendlight/domain/what_it_leaves.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final today = Day(2027, 4, 12);

Entry spent(int amount, {Day? day, int fromGoal = 0, int at = 100}) => Entry(
  id: '$amount',
  kind: EntryKind.expense,
  amount: amount,
  day: day ?? today,
  fromGoal: fromGoal,
  recordedAt: at,
);

void main() {
  group('the rule', () {
    WhatItLeaves? leaves(
      Entry expense, {
      int? salary = 20000,
      SalaryState state = SalaryState.received,
      BalanceCheck? check,
      List<Entry> entries = const [],
      Day? now,
    }) {
      MonthInput month(List<Entry> entries) => MonthInput(
        period: april,
        salary: salary,
        salaryState: state,
        check: check,
        entries: entries,
      );
      return WhatItLeaves.of(
        before: month(entries),
        after: month([expense, ...entries]),
        expense: expense,
        today: now ?? today,
      );
    }

    test('divides what is left over the days from tomorrow', () {
      final found = leaves(spent(2000))!;
      expect((found.kind, found.left), (Leaves.enough, 18000));
      // 13 to 30 April.
      expect(found.perDay, 1000);
    });

    test('has no daily part on the last day', () {
      final last = april.lastDay;
      final found = leaves(spent(2000, day: last), now: last)!;
      expect((found.left, found.perDay), (18000, null));
      final before = leaves(spent(2000), now: last.addDays(-1))!;
      expect(before.perDay, 18000);
    });

    test('can leave exactly nothing, or too little to divide', () {
      final none = leaves(spent(20000))!;
      expect((none.kind, none.left, none.perDay), (Leaves.enough, 0, null));
      expect(leaves(spent(19990))!.perDay, isNull);
    });

    test('says how much is too much, once', () {
      final found = leaves(spent(21200))!;
      expect((found.kind, found.over), (Leaves.tooMuch, 1200));
      expect(found.perDay, isNull);
      expect(leaves(spent(100), entries: [spent(20001)]), isNull);
      expect(leaves(spent(100), entries: [spent(20000)])!.over, 100);
    });

    test('knows when a goal pays all of it', () {
      final all = leaves(spent(5000, fromGoal: 5000))!;
      expect((all.kind, all.left), (Leaves.goalPays, 20000));
      final part = leaves(spent(5000, fromGoal: 3000))!;
      expect((part.kind, part.left), (Leaves.enough, 18000));
    });

    test('needs a salary that is not late', () {
      expect(leaves(spent(100), salary: null), isNull);
      expect(leaves(spent(100), state: SalaryState.late), isNull);
      expect(leaves(spent(100), state: SalaryState.expected), isNotNull);
    });

    test('is only for this month, up to today', () {
      expect(leaves(spent(100, day: Day(2027, 3, 31))), isNull);
      expect(leaves(spent(100, day: today.addDays(1))), isNull);
      expect(leaves(spent(100), now: Day(2027, 5, 1)), isNull);
      expect(leaves(spent(100, day: april.start)), isNotNull);
    });

    test('is silent on the day of a check with money missing', () {
      BalanceCheck found(int inHand) =>
          BalanceCheck(inHand: inHand, day: today, at: 50);
      expect(leaves(spent(100), check: found(19000)), isNull);
      expect(leaves(spent(100), check: found(20000))!.left, 19900);
      // Extra money leaves nothing to explain.
      expect(leaves(spent(100), check: found(20500))!.left, 20400);
      // The day before, it was part of what is missing, so nothing changes.
      final yesterday = spent(100, day: today.addDays(-1));
      expect(leaves(yesterday, check: found(19000))!.left, 19000);
    });
  });

  group('with a saved month', () {
    late AppDatabase db;
    late LedgerStore store;
    late GoalStore goals;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      store = LedgerStore(db);
      goals = GoalStore(db);
      await store.setSalary(60000, period: april, onlyThisMonth: false);
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Rent',
        planned: 8000,
        categoryId: 'builtin-home',
        dueDay: 5,
      );
    });
    tearDown(() => db.close());

    Future<MonthData> month() => store.month(april, calendar);
    int now() => DateTime.now().millisecondsSinceEpoch;

    /// Compares what was said with what the month shows after really saving.
    Future<int> trySaving(
      int amount, {
      Day? day,
      String? goalId,
      int fromGoal = 0,
    }) async {
      final data = await month();
      final at = now();
      final said = data.whatItLeaves(
        amount: amount,
        day: day ?? today,
        today: today,
        at: at,
        fromGoal: fromGoal,
        categoryId: 'builtin-fun',
      )!;
      expect(
        (await month()).entries,
        hasLength(data.entries.length),
        reason: 'trying saves nothing',
      );
      await store.addEntry(
        amount: amount,
        day: day ?? today,
        calendar: calendar,
        categoryId: 'builtin-fun',
        goalId: goalId,
        fromGoal: fromGoal,
      );
      expect((await month()).summary(today).left, said.left);
      return said.left;
    }

    /// Checks the balance, with [gap] less in hand than expected.
    Future<void> check({required Day day, int gap = 0}) async {
      await store.setSalaryState(SalaryState.received, period: april);
      final expected = (await month()).input().expectedAt(
        BalanceCheck(inHand: 0, day: day, at: now()),
      );
      await store.checkBalance(period: april, day: day, inHand: expected - gap);
      // What is saved next must be later than the check.
      final checkedAt = (await month()).check!.checkedAt;
      while (now() <= checkedAt) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
    }

    test('it equals what is left after saving', () async {
      expect(await trySaving(2000), 50000);
      expect(await trySaving(50000), 0);
      expect(await trySaving(300), -300);
    });

    test('also when a goal pays a part or all of it', () async {
      final trip = await goals.add(
        name: 'Goa',
        type: GoalType.trip,
        target: 24000,
        opening: 4000,
      );
      expect(await trySaving(5000, goalId: trip, fromGoal: 3000), 50000);
      expect(await trySaving(1000, goalId: trip, fromGoal: 1000), 50000);
    });

    test('also around an earlier balance check', () async {
      await check(day: today.addDays(-2), gap: 700);
      expect(await trySaving(2000), 49300);
      // It explains a part of what was missing, and then more than that. What
      // was in hand that day stays the same.
      expect(await trySaving(500, day: today.addDays(-3)), 49300);
      expect(await trySaving(500, day: today.addDays(-3)), 49300);
    });

    test('also on the day of a check that fitted', () async {
      await check(day: today);
      expect(await trySaving(2000), 50000);
    });

    test('nothing is said where the app asks a question first', () async {
      WhatItLeaves? said(MonthData data, {int amount = 100, String? id}) =>
          data.whatItLeaves(
            amount: amount,
            day: today,
            today: today,
            at: now(),
            categoryId: id,
          );
      expect(said(await month(), id: 'builtin-cardBill'), isNull);
      expect(said(await month(), amount: 0), isNull);
      expect(said(await month()), isNotNull);
      await check(day: today, gap: 700);
      final data = await month();
      expect(mayBeMissing(data.input(), today), isTrue);
      expect(mayBeMissing(data.input(), today.addDays(-1)), isFalse);
      expect(said(data), isNull);
    });

    // Each start day has its own database, because a month keeps its dates.
    for (final (seed, startDay) in [
      const StartDay(1),
      const StartDay(25),
      StartDay.last,
    ].indexed) {
      test('whatever happened, with months from day ${startDay.day}', () async {
        final random = Random(seed);
        final calendar = MonthCalendar(startDay);
        final month = calendar.containing(today);
        await store.setSalary(60000, period: month, onlyThisMonth: true);
        // Its own month before, with a bill that stays open.
        final before = calendar.before(month);
        await store.setSalary(60000, period: before, onlyThisMonth: false);
        await store.addFixed(
          period: before,
          calendar: calendar,
          name: 'बिजली',
          planned: 900,
          categoryId: 'builtin-utilities',
        );
        await store.decideCarry(month, decidedOn: 59100, carryIn: 59100);
        final trip = await goals.add(
          name: 'கோவா',
          type: GoalType.trip,
          target: 500000,
          opening: 400000,
        );
        final bill = await store.addFixed(
          period: month,
          calendar: calendar,
          name: 'వాడక',
          planned: 7000,
          categoryId: 'builtin-home',
          goalId: trip,
          fromGoal: 2000,
        );
        Day someDay() =>
            month.start.addDays(random.nextInt(today.daysSince(month.start)));
        var said = 0;

        for (var i = 0; i < 40; i++) {
          final data = await store.month(month, calendar);
          final expenses = data.entries
              .where((e) => e.kind == EntryKind.expense)
              .toList();
          final amount = 1 + random.nextInt(4000);
          switch (random.nextInt(9)) {
            case 0:
              await store.addEntry(
                amount: amount,
                day: someDay(),
                calendar: calendar,
                kind: EntryKind.income,
              );
            case 1 when expenses.isNotEmpty:
              final expense = expenses[random.nextInt(expenses.length)];
              final back = await store.cameBackFor(expense.id);
              if (back < expense.amount) {
                await store.saveMoneyBack(
                  expenseId: expense.id,
                  amount: expense.amount - back,
                  day: today,
                  calendar: calendar,
                );
              }
            case 2 when expenses.isNotEmpty:
              await store.deleteEntry(
                expenses[random.nextInt(expenses.length)].id,
              );
            case 3:
              await goals.addMove(
                trip,
                kind: GoalMoveKind.values[random.nextInt(2)],
                amount: 1 + random.nextInt(300),
                period: month,
                day: someDay(),
              );
            case 4:
              await store.markPaid(bill, actual: 6000 + random.nextInt(2000));
            case 5:
              await store.markSkipped(bill);
            case 6:
              await store.setSalaryState(
                SalaryState.values[random.nextInt(3)],
                period: month,
              );
            case 7:
              await store.checkBalance(
                period: month,
                day: random.nextBool() ? today : someDay(),
                inHand: 60000 + random.nextInt(60000),
              );
          }

          final now = await store.month(month, calendar);
          final day = random.nextBool() ? today : someDay();
          final fromGoal = [0, amount ~/ 2, amount][random.nextInt(3)];
          final at = DateTime.now().millisecondsSinceEpoch + 1;
          final found = now.whatItLeaves(
            amount: amount,
            day: day,
            today: today,
            at: at,
            fromGoal: fromGoal,
          );
          final id = await store.addEntry(
            amount: amount,
            day: day,
            calendar: calendar,
            goalId: trip,
            fromGoal: fromGoal,
            recordedAt: at,
          );
          final after = (await store.month(month, calendar)).summary(today);
          if (found != null) {
            said++;
            expect(found.left, after.left, reason: 'step $i');
            expect(found.kind == Leaves.tooMuch, after.isOver);
          } else {
            expect(
              now.salaryState == SalaryState.late ||
                  now.summary(today).isOver ||
                  mayBeMissing(now.input(), day),
              isTrue,
              reason: 'step $i',
            );
          }
          if (random.nextBool()) await store.deleteEntry(id);
        }
        expect(said, greaterThan(10));
      });
    }

    test('trying changes every total of the month as saving does', () async {
      final data = await month();
      final tried = data.summary(today, trying: spent(500, fromGoal: 200));
      final now = data.summary(today);
      expect(tried.left, now.left - 300);
      expect(tried.spentToday, now.spentToday + 300);
      expect(tried.paidFromGoals, now.paidFromGoals + 200);
      // The headline stays the same all day.
      expect(tried.perDay, now.perDay);
    });

    test('a longer month after a new start day counts to its end', () async {
      final longer = MonthCalendar(const StartDay(1))
          .changedTo(const StartDay(10), today);
      final period = longer.containing(today);
      expect(period.end, Day(2027, 5, 10));
      await store.changeStartDay(
        const StartDay(10),
        calendar: calendar,
        today: today,
      );
      final data = await store.month(period, longer);
      WhatItLeaves? on(Day day) =>
          data.whatItLeaves(amount: 2000, day: day, today: day, at: now());
      final left = data.summary(today).left - 2000;
      // 13 April to 9 May.
      expect(on(today)!.perDay, left ~/ 27);
      expect(on(Day(2027, 5, 9))!.perDay, isNull);
      expect(on(Day(2027, 5, 10)), isNull);
    });

    test('of a bill with friends the whole amount leaves, or none', () async {
      final data = await store.month(april, calendar);
      WhatItLeaves say({required int lending, int fromGoal = 0}) =>
          data.whatItLeaves(
            amount: 300,
            lending: lending,
            fromGoal: fromGoal,
            day: today,
            today: today,
            at: now(),
          )!;
      final left = data.summary(today).left;
      expect(say(lending: 900).left, left - 1200);
      // A friend paid, so nothing has left yet.
      expect(say(lending: -300).left, left);
      expect(say(lending: 0, fromGoal: 300).kind, Leaves.goalPays);
      // The goal pays the own share, and the rest is lent all the same.
      expect(say(lending: 900, fromGoal: 300).kind, Leaves.enough);
    });

    test('an income that varies needs no fixed salary amount', () async {
      await store.setSalary(0, period: april, onlyThisMonth: true);
      await store.addEntry(
        amount: 12000,
        day: today,
        calendar: calendar,
        kind: EntryKind.income,
      );
      expect(await trySaving(1000), 3000);
      expect(await trySaving(3500), -500);
    });

    test('nothing is said before the month is set up', () async {
      final may = calendar.after(april);
      final data = await store.month(may, calendar);
      expect(data.needsSetup, isTrue);
      expect(
        data.whatItLeaves(
          amount: 100,
          day: may.start,
          today: may.start,
          at: now(),
        ),
        isNull,
      );
    });
  });
}
