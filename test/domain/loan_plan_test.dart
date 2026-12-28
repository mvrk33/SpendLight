import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/loan_plan.dart';
import 'package:spendlight/domain/money.dart';

final first = Day(2027, 5, 10);

LoanSchedule schedule(
  int balance, {
  int rate = 850,
  int payment = 867824,
  Day? from,
  int? dueDay,
}) => LoanSchedule.of(
  balance: balance,
  rate: rate,
  payment: payment,
  first: from ?? first,
  dueDay: dueDay,
);

/// Everything adds up, whatever the numbers are.
void expectWhole(LoanSchedule plan) {
  expect(plan.hasEnd, isTrue);
  var owed = plan.balance;
  for (final month in plan.months) {
    expect(month.payment, greaterThan(0));
    expect(month.balance, owed + month.interest - month.payment);
    expect(month.balance, lessThan(owed));
    owed = month.balance;
  }
  expect(owed, 0);
  expect(
    plan.months.fold(0, (sum, m) => sum + m.payment),
    plan.balance + plan.interest!,
  );
}

void main() {
  group('interest of a month', () {
    test('is a twelfth of the yearly rate, rounded half up', () {
      // 8.5 % of ₹10,00,000 is ₹85,000 a year.
      expect(loanInterest(100000000, 850), 708333);
      expect(loanInterest(120000, 100), 100);
      expect(loanInterest(60, 100), 0);
      expect(loanInterest(600, 100), 1);
      expect(loanInterest(599, 100), 0);
      expect(loanInterest(5000000, 0), 0);
    });

    test('is exact for the largest amount and rate', () {
      expect(loanInterest(maxAmountMinor, 10000), 833333333333);
    });
  });

  group('schedule', () {
    test('of a loan over 20 years', () {
      final plan = schedule(100000000);
      expectWhole(plan);
      // As every EMI calculator has it: ₹8,678.23 for 240 months.
      expect(plan.months, hasLength(240));
      expect(plan.last, Day(2047, 4, 10));
      expect(plan.interest, closeTo(108277600, 500));
      expect(plan.months.first.interest, 708333);
      expect(plan.months.first.balance, 100000000 - (867824 - 708333));
    });

    test('ends with what is left, not with a whole EMI', () {
      final plan = schedule(250000, rate: 1200, payment: 100000);
      expect(
        [for (final m in plan.months) (m.interest, m.payment, m.balance)],
        [(2500, 100000, 152500), (1525, 100000, 54025), (540, 54565, 0)],
      );
      expect(plan.interest, 4565);
      expectWhole(plan);
    });

    test('has no month more for what the bank rounded off the EMI', () {
      // ₹8,678 instead of ₹8,678.23 leaves ₹145.89 after 240 months.
      final plan = schedule(100000000, payment: 867800);
      expectWhole(plan);
      expect(plan.months, hasLength(240));
      expect(plan.last, Day(2047, 4, 10));
      expect(plan.months.last.payment, 867800 + 14589);
      // More than a twentieth is a month of its own.
      expect(
        [
          for (final m in schedule(205000, rate: 0, payment: 100000).months)
            m.payment,
        ],
        [100000, 105000],
      );
      expect(
        [
          for (final m in schedule(205001, rate: 0, payment: 100000).months)
            m.payment,
        ],
        [100000, 100000, 5001],
      );
    });

    test('takes as long as the bank says, with an EMI in whole rupees', () {
      for (final (balance, rate, months) in [
        (50000000, 1050, 36),
        (80000000, 925, 60),
        (250000000, 875, 180),
        (500000000, 840, 240),
        (750000000, 900, 300),
        (15000000, 1400, 24),
      ]) {
        final exact = emiFor(balance: balance, rate: rate, months: months);
        for (final payment in [
          exact - exact % 100,
          exact - exact % 100 + 100,
        ]) {
          final plan = schedule(balance, rate: rate, payment: payment);
          expect(plan.months, hasLength(months), reason: '$balance $payment');
        }
      }
    });

    test('works without interest', () {
      final plan = schedule(100000, rate: 0, payment: 30000);
      expect(
        [for (final m in plan.months) m.payment],
        [30000, 30000, 30000, 10000],
      );
      expect(plan.interest, 0);
      expectWhole(plan);
    });

    test('brings the 31st back after a short month', () {
      final plan = schedule(
        100000,
        rate: 0,
        payment: 25000,
        from: Day(2027, 1, 31),
        dueDay: 31,
      );
      expect(
        [for (final m in plan.months) '${m.day}'],
        ['2027-01-31', '2027-02-28', '2027-03-31', '2027-04-30'],
      );
    });

    test('has nothing to pay when nothing is owed', () {
      final plan = schedule(0);
      expect((plan.end, plan.last, plan.interest), (LoanEnd.reached, null, 0));
    });

    test('never ends when the EMI does not cover the interest', () {
      // The interest of the first month is ₹7,083.33.
      for (final payment in [1, 700000, 708333]) {
        final plan = schedule(100000000, payment: payment);
        expect(plan.end, LoanEnd.never, reason: '$payment');
        expect(plan.months, isEmpty);
        expect((plan.last, plan.interest), (null, null));
      }
      expect(schedule(100000000, payment: 708334).end, isNot(LoanEnd.never));
    });

    test('says so when it takes more than a hundred years', () {
      expect(schedule(maxAmountMinor, rate: 0, payment: 1).end, LoanEnd.tooFar);
      expect(schedule(1201, rate: 0, payment: 1).end, LoanEnd.tooFar);
      expect(schedule(1200, rate: 0, payment: 1).months, hasLength(1200));
    });

    test('adds up for any loan', () {
      final random = Random(7);
      for (var i = 0; i < 300; i++) {
        final balance = 1 + random.nextInt(1 << 31);
        final rate = random.nextInt(4000);
        final months = 1 + random.nextInt(360);
        expectWhole(
          schedule(
            balance,
            rate: rate,
            payment: emiFor(balance: balance, rate: rate, months: months),
          ),
        );
      }
    });
  });

  group('EMI for a number of months', () {
    test('is what a calculator says', () {
      // The calculator's ₹8,678.23 leaves a few paise after 240 months.
      expect(emiFor(balance: 100000000, rate: 850, months: 240), 867824);
      expect(emiFor(balance: 100000, rate: 0, months: 3), 33334);
      expect(emiFor(balance: 100000, rate: 1200, months: 1), 101000);
      expect(emiFor(balance: 0, rate: 850, months: 12), 0);
      expect(emiFor(balance: 1, rate: 850, months: 1200), 1);
    });

    test('is the smallest that is enough', () {
      // Counted here to the last paisa, as a month of its own.
      int? monthsOf(int balance, int rate, int payment) {
        var owed = balance;
        for (var month = 1; month <= 1200; month++) {
          owed += loanInterest(owed, rate) - payment;
          if (owed <= 0) return month;
        }
        return null;
      }

      final random = Random(3);
      final cases = [
        for (var i = 0; i < 300; i++)
          (
            1 + random.nextInt(1 << 32),
            random.nextInt(10001),
            1 + random.nextInt(480),
          ),
        (maxAmountMinor, 1, 1),
        (maxAmountMinor, 10000, 1200),
        (maxAmountMinor, 0, 1200),
        (5, 10000, 1200),
      ];
      for (final (balance, rate, months) in cases) {
        final emi = emiFor(balance: balance, rate: rate, months: months);
        final reason = '$balance at $rate in $months';
        final plan = schedule(balance, rate: rate, payment: emi);
        expect(plan.hasEnd, isTrue, reason: reason);
        expect(plan.months.length, lessThanOrEqualTo(months), reason: reason);
        if (emi == 1) continue;
        expect(
          monthsOf(balance, rate, emi - 1),
          anyOf(isNull, greaterThan(months)),
          reason: reason,
        );
      }
    });
  });

  group('what was paid', () {
    LoanPayment emi(Day day, int amount) =>
        LoanPayment(id: 'emi $day', day: day, amount: amount);
    LoanPayment extra(Day day, int amount) =>
        LoanPayment(id: 'extra $day', day: day, amount: amount, isExtra: true);

    test('lowers the balance by all but the interest', () {
      final steps = loanSteps(
        balance: 1000000,
        rate: 1200,
        payments: [emi(Day(2027, 6, 10), 100000), emi(first, 100000)],
      );
      expect(
        [for (final s in steps) (s.interest, s.paidOff, s.balance)],
        [(10000, 90000, 910000), (9100, 90900, 819100)],
      );
    });

    test('and by all of it when it was extra', () {
      final steps = loanSteps(
        balance: 1000000,
        rate: 1200,
        payments: [
          extra(first, 200000),
          emi(first, 100000),
          emi(Day(2027, 6, 10), 100000),
        ],
      );
      expect([for (final s in steps) s.payment.isExtra], [false, true, false]);
      // The EMI of the same day still has the interest of the whole month.
      expect([for (final s in steps) s.balance], [910000, 710000, 617100]);
      expect(steps[1].interest, 0);
    });

    test('goes no lower than nothing', () {
      final steps = loanSteps(
        balance: 5000,
        rate: 1200,
        payments: [emi(first, 100000), extra(first, 7000)],
      );
      expect(
        [for (final s in steps) (s.paidOff, s.balance)],
        [(5000, 0), (0, 0)],
      );
    });

    test('lets the loan grow when it was less than the interest', () {
      final step = loanSteps(
        balance: 1000000,
        rate: 1200,
        payments: [emi(first, 4000)],
      ).single;
      expect((step.paidOff, step.balance), (-6000, 1006000));
    });

    test('follows the schedule when every EMI is paid', () {
      final plan = schedule(10000000, payment: 250000);
      final steps = loanSteps(
        balance: 10000000,
        rate: 850,
        payments: [for (final m in plan.months) emi(m.day, m.payment)],
      );
      expect(
        [for (final s in steps) s.balance],
        [for (final m in plan.months) m.balance],
      );
    });
  });

  group('next EMI', () {
    Day next({required Day asOf, int dueDay = 10, Day? today, Day? lastPaid}) =>
        nextLoanPayment(
          asOf: asOf,
          today: today ?? Day(2027, 4, 12),
          dueDay: dueDay,
          lastPaid: lastPaid,
        );

    test('comes after the day the balance is from', () {
      expect(next(asOf: Day(2027, 4, 12)), Day(2027, 5, 10));
      expect(next(asOf: Day(2027, 4, 10)), Day(2027, 5, 10));
      expect(next(asOf: Day(2027, 4, 9)), Day(2027, 4, 10));
      expect(next(asOf: Day(2027, 4, 12), dueDay: 15), Day(2027, 4, 15));
    });

    test('comes in the month after the latest one that was paid', () {
      Day after(Day lastPaid) =>
          next(asOf: Day(2027, 4, 1), lastPaid: lastPaid);
      expect(after(Day(2027, 4, 10)), Day(2027, 5, 10));
      // Ticked early.
      expect(after(Day(2027, 5, 10)), Day(2027, 6, 10));
      expect(
        next(
          asOf: Day(2027, 1, 5),
          today: Day(2027, 3, 1),
          dueDay: 31,
          lastPaid: Day(2027, 2, 28),
        ),
        Day(2027, 3, 31),
      );
    });

    test('is never in a month that is over', () {
      expect(next(asOf: Day(2026, 11, 2)), Day(2027, 4, 10));
      expect(
        next(asOf: Day(2026, 11, 2), lastPaid: Day(2026, 12, 10)),
        Day(2027, 4, 10),
      );
    });
  });

  group('paying extra', () {
    const balance = 100000000;
    ExtraEffect effect(
      int extra,
      ExtraRhythm rhythm,
      ExtraUse use, {
      int balance = balance,
      int rate = 850,
      int payment = 867824,
    }) => ExtraEffect.of(
      balance: balance,
      rate: rate,
      payment: payment,
      first: first,
      extra: extra,
      rhythm: rhythm,
      use: use,
    )!;

    test('once, with the same EMI', () {
      final it = effect(10000000, ExtraRhythm.once, ExtraUse.sooner);
      expectWhole(it.after);
      expect(it.after.balance, 90000000);
      expect(it.payment, 867824);
      expect(it.monthsSaved, 240 - it.after.months.length);
      // By the formula 187.9 months are left.
      expect(it.monthsSaved, 52);
      expect(it.interestSaved, it.before.interest! - it.after.interest!);
      expect(it.interestSaved, greaterThan(20000000));
    });

    test('once, with the same end', () {
      final it = effect(10000000, ExtraRhythm.once, ExtraUse.smaller);
      expectWhole(it.after);
      expect(it.monthsSaved, 0);
      expect(it.payment, emiFor(balance: 90000000, rate: 850, months: 240));
      // A tenth less is owed, so a tenth less is paid.
      expect(it.payment, closeTo(867824 * 0.9, 1));
      expect(it.interestSaved, closeTo(it.before.interest! * 0.1, 500));
    });

    test('every month, with the same EMI', () {
      final it = effect(100000, ExtraRhythm.monthly, ExtraUse.sooner);
      expectWhole(it.after);
      expect(it.after.months.first.payment, 967824);
      expect(
        it.after.months,
        hasLength(schedule(balance, payment: 967824).months.length),
      );
      expect(it.monthsSaved, greaterThan(40));
      expect(it.payment, 867824);
    });

    test('every month, with the same end', () {
      final it = effect(100000, ExtraRhythm.monthly, ExtraUse.smaller);
      expectWhole(it.after);
      expect(it.after.months.first.payment, 967824);
      expect(it.payment, lessThan(867824));
      expect(it.after.months[1].payment, it.payment + 100000);
      // Every month a little less.
      for (var i = 1; i < it.after.months.length; i++) {
        expect(
          it.after.months[i].payment,
          lessThanOrEqualTo(it.after.months[i - 1].payment),
        );
      }
      expect(it.monthsSaved, inInclusiveRange(0, 12));
      // It saves something, but less than ending sooner does.
      final sooner = effect(100000, ExtraRhythm.monthly, ExtraUse.sooner);
      expect(it.interestSaved, greaterThan(0));
      expect(it.interestSaved, lessThan(sooner.interestSaved!));
    });

    test('nothing changes nothing', () {
      for (final rhythm in ExtraRhythm.values) {
        final it = effect(0, rhythm, ExtraUse.sooner);
        expect((it.monthsSaved, it.interestSaved), (0, 0));
      }
    });

    test('everything at once ends it', () {
      for (final use in ExtraUse.values) {
        for (final extra in [balance, balance + 1, maxAmountMinor]) {
          final it = effect(extra, ExtraRhythm.once, use);
          expect(it.after.months, isEmpty);
          expect(it.after.hasEnd, isTrue);
          expect(it.monthsSaved, 240);
          expect(it.interestSaved, it.before.interest);
        }
        final it = effect(maxAmountMinor, ExtraRhythm.monthly, use);
        expect(it.after.months, hasLength(1));
        expectWhole(it.after);
      }
    });

    test('works without interest', () {
      final it = effect(
        50000,
        ExtraRhythm.once,
        ExtraUse.smaller,
        balance: 100000,
        rate: 0,
        payment: 10000,
      );
      expect((it.payment, it.monthsSaved, it.interestSaved), (5000, 0, 0));
      expect(
        effect(
          10000,
          ExtraRhythm.monthly,
          ExtraUse.sooner,
          balance: 100000,
          rate: 0,
          payment: 10000,
        ).monthsSaved,
        5,
      );
    });

    test('can end a loan that never would', () {
      final it = effect(
        100000,
        ExtraRhythm.monthly,
        ExtraUse.sooner,
        payment: 700000,
      );
      expect(it.before.end, LoanEnd.never);
      expect(it.after.hasEnd, isTrue);
      expect((it.monthsSaved, it.interestSaved), (null, null));
      // There is no end that could stay the same.
      expect(
        ExtraEffect.of(
          balance: balance,
          rate: 850,
          payment: 700000,
          first: first,
          extra: 100000,
          rhythm: ExtraRhythm.once,
          use: ExtraUse.smaller,
        ),
        isNull,
      );
    });

    test('is quick enough to follow the keys, also for the longest loan', () {
      final watch = Stopwatch()..start();
      final it = effect(
        1,
        ExtraRhythm.monthly,
        ExtraUse.smaller,
        balance: maxAmountMinor,
        rate: 10,
        payment: emiFor(balance: maxAmountMinor, rate: 10, months: 1200),
      );
      expectWhole(it.after);
      expect(watch.elapsedMilliseconds, lessThan(2000));
    });
  });

  group('end of the bill', () {
    test('is the last day of the month with the last EMI', () {
      Day end(Day last, int dueDay, StartDay start) =>
          loanBillEnd(last, dueDay: dueDay, calendar: MonthCalendar(start));
      expect(end(Day(2031, 5, 10), 10, const StartDay(1)), Day(2031, 5, 31));
      expect(end(Day(2031, 5, 10), 10, const StartDay(25)), Day(2031, 5, 24));
      expect(end(Day(2031, 5, 28), 28, const StartDay(25)), Day(2031, 6, 24));
      // The bill for the 30th comes a day earlier there, in the month before.
      expect(end(Day(2031, 4, 30), 30, StartDay.last), Day(2031, 4, 29));
      expect(end(Day(2031, 5, 30), 30, StartDay.last), Day(2031, 5, 30));
    });

    test('leaves room for exactly the last EMI', () {
      for (final start in [
        for (var day = 1; day <= 28; day++) StartDay(day),
        StartDay.last,
      ]) {
        final calendar = MonthCalendar(start);
        for (var dueDay = 1; dueDay <= 31; dueDay++) {
          final last = Day.clamped(2028, 2, dueDay);
          final end = loanBillEnd(last, dueDay: dueDay, calendar: calendar);
          var month = calendar.containing(Day(2027, 11, 1));
          final dates = <Day>[];
          for (var i = 0; i < 8; i++) {
            dates.addAll(
              calendar.dueDatesIn(month, dueDay).where((d) => d <= end),
            );
            month = calendar.after(month);
          }
          expect(dates.last.month, 2, reason: '$dueDay from ${start.day}');
        }
      }
    });
  });
}
