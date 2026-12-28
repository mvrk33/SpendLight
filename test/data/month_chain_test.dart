import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';

import 'package:spendlight/domain/reminder_plan.dart';

import 'settle.dart';

final calendar = MonthCalendar(const StartDay(1));
final february = calendar.containing(Day(2027, 2, 1));
final march = calendar.after(february);
final april = calendar.after(march);

/// A month has to come to the same amount wherever it is looked at from.
void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  test('a balance check says the same from the month after', () async {
    await store.setSalary(60000, period: february, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: february);
    await store.setSalaryState(SalaryState.received, period: march);
    // Rent of February is still open, so its money is still in the account.
    await store.addFixed(
      period: february,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
    );
    await store.startMonth(period: march, copy: const []);
    await store.decideCarry(march, decidedOn: 40000, carryIn: 40000);
    await store.checkBalance(
      period: march,
      day: Day(2027, 3, 10),
      inHand: 115000,
    );
    final today = Day(2027, 4, 2);
    final own = (await store.month(march, calendar)).summary(today);
    expect((own.untracked, own.left), (5000, 95000));
    final next = await store.month(april, calendar);
    expect(next.undecidedCarry(today), own.left);
  });

  test('Insights sees every month as its own screen does', () async {
    final january = calendar.before(february);
    await store.addFixed(
      period: february,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
    );
    await store.setSalary(60000, period: january, onlyThisMonth: false);
    for (final period in [january, february, march, april]) {
      await store.addEntry(
        amount: 700,
        day: period.start.addDays(3),
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await store.checkBalance(
        period: period,
        day: period.start.addDays(5),
        inHand: 50000,
      );
    }
    final today = Day(2027, 4, 20);
    final data = await store.watchInsights(april, calendar).first;
    expect(data.months, hasLength(6));
    expect(data.months.last.period, april);
    for (final seen in [data.before, ...data.months]) {
      final own = await store.month(seen.period, calendar);
      final (a, b) = (seen.summary(today), own.summary(today));
      expect(
        (a.left, a.needs, a.wants, a.savings, a.unsorted, a.byCategory.length),
        (b.left, b.needs, b.wants, b.savings, b.unsorted, b.byCategory.length),
        reason: seen.period.id,
      );
      expect(seen.needsSetup, own.needsSetup);
    }
    expect(data.oldest!.id.compareTo(january.id) <= 0, isTrue);
  });

  test('a paused look at the months catches up once', () async {
    var seen = 0;
    final looking = store.watchInsights(april, calendar).listen((_) => seen++);
    addTearDown(looking.cancel);
    Future<void> settle() => settleStreams();
    await settle();
    expect(seen, 1);
    looking.pause();
    for (var i = 0; i < 5; i++) {
      await store.addEntry(
        amount: 1,
        day: april.start,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await settle();
    }
    looking.resume();
    await settle();
    expect(seen, 2);
  });

  test('reminders are planned from what is saved and what will come', () async {
    final rent = await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
      dueDay: 20,
      reminder: BillReminder.automatic,
    );
    const settings = ReminderSettings(isOn: true);
    final today = Day(2027, 4, 12);
    Future<List<String>> plan() async => [
      for (final r in (await store.watchReminders(today, calendar).first).plan(
        settings,
        today,
      ))
        '${r.day}'.substring(5) + (r.bills.isEmpty ? '' : ' ${r.bills.length}'),
    ];
    // This month, the next two, their set-up days and the last notice.
    expect(await plan(), [
      '04-19 1',
      '05-01',
      '05-19 1',
      '06-01',
      '06-19 1',
      '07-01',
    ]);
    await store.markPaid(rent);
    expect((await plan()).first, '05-01');
    // A bill that was removed is not expected either.
    await store.deleteFixed(rent);
    expect(await plan(), isEmpty);
  });

  test('years of checks and leftovers stay quick, and stay right', () async {
    // The app offers a check every week, and a leftover every month.
    var period = calendar.step(april, -30);
    await store.setSalary(60000, period: period, onlyThisMonth: false);
    final today = Day(2027, 4, 20);
    await db.transaction(() async {
      while (period.start <= april.start) {
        await store.startMonth(period: period, copy: const []);
        await store.setSalaryState(
          SalaryState.received,
          period: period,
          // The next salary comes after the check, which is the hard case.
          receivedAt: period.end.toDateTime().millisecondsSinceEpoch * 2,
        );
        for (var i = 0; i < 20; i++) {
          await store.addEntry(
            amount: 100 + i,
            day: period.start.addDays(i),
            calendar: calendar,
            categoryId: 'builtin-fun',
          );
        }
        final left = (await store.month(
          period,
          calendar,
        )).undecidedCarry(today);
        if (left != null) {
          await store.decideCarry(period, decidedOn: left, carryIn: left);
        }
        await store.checkBalance(
          period: period,
          day: period.start.addDays(9),
          inHand: 40000,
        );
        period = calendar.after(period);
      }
    });
    final watch = Stopwatch()..start();
    final data = await store.month(april, calendar);
    for (var i = 0; i < 20; i++) {
      data
        ..summary(today)
        ..undecidedCarry(today);
    }
    // Far below a second. Adding it all up twice per month took hours.
    expect(watch.elapsedMilliseconds, lessThan(2000));
    final before = await store.month(calendar.before(april), calendar);
    expect(data.previous!.summary(today).left, before.summary(today).left);
  });

  group('settled before its month began', () {
    final may = calendar.after(april);
    final lastDay = april.lastDay;

    setUp(() async {
      await store.setSalary(60000, period: april, onlyThisMonth: false);
      await store.setSalaryState(SalaryState.received, period: april);
      await store.addEntry(
        amount: 10000,
        day: Day(2027, 4, 3),
        calendar: calendar,
      );
    });

    Future<String> rentOfMay() => store.addFixed(
      period: may,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
    );

    Future<void> expectLeft(int inApril, int inMay) async {
      final own = (await store.month(april, calendar)).summary(lastDay);
      expect((own.untracked, own.balanceAdjustment), (0, 0));
      expect(own.left, inApril);
      await store.decideCarry(may, decidedOn: own.left, carryIn: own.left);
      final next = await store.month(may, calendar);
      expect(next.summary(may.start).left, inMay);
      expect(next.undecidedCarry(may.start), isNull);
    }

    test('a salary counts once', () async {
      await store.setSalaryState(SalaryState.received, period: may);
      await store.checkBalance(period: april, day: lastDay, inHand: 110000);
      await expectLeft(50000, 110000);
    });

    test('a bill counts once', () async {
      await store.markPaid(await rentOfMay());
      await store.checkBalance(period: april, day: lastDay, inHand: 30000);
      await expectLeft(50000, 90000);
    });

    test('a bill two months ahead counts once', () async {
      final june = calendar.after(may);
      final fee = await store.addFixed(
        period: june,
        calendar: calendar,
        name: 'Fee',
        planned: 7000,
        categoryId: 'builtin-home',
      );
      await store.markPaid(fee);
      await store.checkBalance(period: april, day: lastDay, inHand: 43000);
      await expectLeft(50000, 110000);
    });

    test('such a bill cannot become spending', () async {
      await store.markPaid(await rentOfMay());
      await store.checkBalance(period: april, day: lastDay, inHand: 30000);
      final item = (await store.month(may, calendar)).fixed.single;
      expect(await store.canBeSpending(item), isFalse);
      await expectLater(
        store.moveFixedToSpending(item, may.start),
        throwsStateError,
      );
    });
  });

  test('a check never finds a gap when all is written down', () async {
    final random = Random(5);
    var id = 0;
    for (final startDay in [1, 25, 31, 1, 25, 31]) {
      final db = AppDatabase(NativeDatabase.memory());
      final store = LedgerStore(db);
      final calendar = MonthCalendar(StartDay.fromStored(startDay));
      final first = calendar.containing(Day(2027, 1, 10));
      final periods = [for (var i = 0; i < 4; i++) calendar.step(first, i)];
      DateTime at(Day day) => DateTime(
        day.year,
        day.month,
        day.day,
        1 + random.nextInt(22),
        random.nextInt(60),
      );
      Day dayIn(Period period) =>
          period.start.addDays(random.nextInt(period.length));

      await store.setSalary(60000, period: first, onlyThisMonth: false);
      final events = <({DateTime at, Future<void> Function(int) run})>[];
      var cash = 0;
      for (final period in periods) {
        // Up to three days early.
        final arrives = at(period.start.addDays(random.nextInt(9) - 3));
        events.add((
          at: arrives,
          run: (now) async {
            cash += 60000;
            await store.setSalaryState(
              SalaryState.received,
              period: period,
              receivedAt: now,
            );
          },
        ));
        for (var i = 0; i < 3; i++) {
          final amount = 1 + random.nextInt(9000);
          final bill = await store.addFixed(
            period: period,
            calendar: calendar,
            name: 'Bill $i',
            planned: amount,
            categoryId: 'builtin-home',
          );
          // From a few days early to well into the month after.
          events.add((
            at: at(period.start.addDays(random.nextInt(45) - 5)),
            run: (now) async {
              cash -= amount;
              await store.markPaid(bill, paidAt: now);
            },
          ));
        }
        for (var i = 0; i < 4; i++) {
          final amount = 1 + random.nextInt(3000);
          final day = dayIn(period);
          events.add((
            at: at(day),
            run: (now) async {
              cash -= amount;
              await store.addEntry(
                amount: amount,
                day: day,
                calendar: calendar,
                recordedAt: now,
              );
            },
          ));
        }
        for (final day in [dayIn(period), period.lastDay]) {
          events.add((
            at: at(day),
            run: (now) async {
              final left = (await store.month(
                period,
                calendar,
              )).undecidedCarry(day);
              if (left != null) {
                await store.decideCarry(period, decidedOn: left, carryIn: left);
              }
              await store.ensureMonth(period);
              await db
                  .into(db.balanceChecks)
                  .insert(
                    BalanceChecksCompanion.insert(
                      id: 'check ${id++}',
                      monthId: period.id,
                      day: day,
                      checkedAt: now,
                      inHand: cash,
                    ),
                  );
              final own = (await store.month(period, calendar)).summary(day);
              expect(
                (own.untracked, own.balanceAdjustment),
                (0, 0),
                reason: 'start $startDay, $day',
              );
            },
          ));
        }
      }
      events.sort((a, b) => a.at.compareTo(b.at));
      for (final event in events) {
        await event.run(event.at.millisecondsSinceEpoch);
      }

      // What came later changes nothing, and every page says the same.
      final today = calendar.after(periods.last).start;
      final insights = await store.watchInsights(periods.last, calendar).first;
      final earlier = await store.watchEarlier(periods.last, calendar).first;
      for (final period in periods) {
        final month = await store.month(period, calendar);
        final own = month.summary(today);
        expect((own.untracked, own.balanceAdjustment), (0, 0));
        for (final seen in [
          ...insights.months,
          ...earlier.months,
          ...await store.months(periods.last, 4, calendar),
          ?(await store.month(calendar.after(period), calendar)).previous,
        ]) {
          if (seen.period == period) {
            expect(seen.summary(today).left, own.left, reason: period.id);
          }
        }
      }
      await db.close();
    }
  });
}
