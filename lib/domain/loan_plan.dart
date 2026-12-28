/// How a loan with a monthly payment, the EMI, goes down to nothing.
///
/// Banks count the interest of a month on what is still owed: the balance times
/// a twelfth of the yearly rate. The rest of the EMI lowers the balance. All
/// interest is rounded to whole minor units, month by month. A bank may count
/// days or round otherwise, so its own figure is always the right one.
library;

import 'dart:math';

import 'calendar.dart';

/// The interest of one month. [rate] is for a year, in hundredths of a percent,
/// so 850 is 8.5 %.
int loanInterest(int balance, int rate) =>
    (balance * rate + _wholeYear ~/ 2) ~/ _wholeYear;

/// 100 % in hundredths of a percent, times twelve months.
const _wholeYear = 10000 * 12;

// What has been paid so far

/// Money that went to the bank: an EMI, or something extra.
final class LoanPayment {
  const LoanPayment({
    required this.id,
    required this.day,
    required this.amount,
    this.isExtra = false,
  }) : assert(amount >= 0);

  /// Of the bill or the expense.
  final String id;
  final Day day;
  final int amount;

  /// Lowers the balance by all of it. An EMI first pays the interest of its
  /// month.
  final bool isExtra;
}

/// What a payment did to the loan.
final class LoanStep {
  const LoanStep(this.payment, {required this.before, required this.interest});

  final LoanPayment payment;

  /// Owed before it.
  final int before;
  final int interest;

  /// Owed after it. An EMI below the interest makes the loan grow.
  int get balance => max(0, before + interest - payment.amount);

  /// How much less is owed. Below zero when the loan has grown.
  int get paidOff => before - balance;
}

/// Every payment since a known [balance], in order. Nothing of this is stored,
/// so a payment that is changed or taken back corrects all that came after it.
List<LoanStep> loanSteps({
  required int balance,
  required int rate,
  required Iterable<LoanPayment> payments,
}) {
  final sorted = [...payments]
    ..sort((a, b) {
      final byDay = a.day.compareTo(b.day);
      if (byDay != 0) return byDay;
      // The interest of an EMI is that of the month before its day.
      if (a.isExtra != b.isExtra) return a.isExtra ? 1 : -1;
      return a.id.compareTo(b.id);
    });
  final steps = <LoanStep>[];
  var owed = balance;
  for (final payment in sorted) {
    final step = LoanStep(
      payment,
      before: owed,
      interest: payment.isExtra ? 0 : loanInterest(owed, rate),
    );
    steps.add(step);
    owed = step.balance;
  }
  return steps;
}

/// When the next EMI comes.
///
/// It is after [asOf], the day the balance is known for, and in a month after
/// that of [lastPaid], the due date of the latest EMI that was paid. One that is
/// overdue still counts for this month, but never for a month that is over:
/// what was not paid then can only be paid from now on.
Day nextLoanPayment({
  required Day asOf,
  required Day today,
  required int dueDay,
  Day? lastPaid,
}) {
  Day inMonthOf(Day day, [int later = 0]) =>
      Day.clamped(day.year, day.month + later, dueDay);
  var next = inMonthOf(asOf);
  if (next <= asOf) next = inMonthOf(asOf, 1);
  if (lastPaid != null && lastPaid > asOf) {
    next = _later(next, inMonthOf(lastPaid, 1));
  }
  return _later(next, inMonthOf(today));
}

Day _later(Day a, Day b) => a > b ? a : b;

// What is still to come

/// One EMI that is still to be paid.
final class LoanMonth {
  const LoanMonth({
    required this.day,
    required this.payment,
    required this.interest,
    required this.balance,
  });

  final Day day;

  /// The last one is as much as is still owed, mostly less than the others.
  final int payment;
  final int interest;

  /// Owed after it.
  final int balance;
}

enum LoanEnd {
  /// It is paid off one day, or already is.
  reached,

  /// The EMI does not even cover the interest.
  never,

  /// After more than [LoanSchedule.longest] months, which nobody can plan with.
  tooFar,
}

/// Every EMI until a loan is paid off.
final class LoanSchedule {
  const LoanSchedule._(this.balance, this.end, this.months);

  /// Pays [payment] every month from [first] on, the same day of each month.
  /// [dueDay] brings the 31st back after a short month.
  factory LoanSchedule.of({
    required int balance,
    required int rate,
    required int payment,
    required Day first,
    int? dueDay,
  }) => LoanSchedule._build(
    balance: balance,
    rate: rate,
    first: first,
    dueDay: dueDay,
    paymentOf: (_, _) => payment,
  );

  /// [paymentOf] tells what is paid in a month, counted from 0, with what is
  /// owed before it.
  factory LoanSchedule._build({
    required int balance,
    required int rate,
    required Day first,
    required int? dueDay,
    required int Function(int month, int balance) paymentOf,
  }) {
    final months = <LoanMonth>[];
    var owed = balance;
    while (owed > 0) {
      final index = months.length;
      if (index == longest) {
        return LoanSchedule._(balance, LoanEnd.tooFar, const []);
      }
      final interest = loanInterest(owed, rate);
      final payment = paymentOf(index, owed);
      if (payment <= interest) {
        return LoanSchedule._(balance, LoanEnd.never, const []);
      }
      final due = owed + interest;
      final paid = isLittle(due - payment, payment) ? due : payment;
      owed += interest - paid;
      months.add(
        LoanMonth(
          day: Day.clamped(
            first.year,
            first.month + index,
            dueDay ?? first.day,
          ),
          payment: paid,
          interest: interest,
          balance: owed,
        ),
      );
    }
    return LoanSchedule._(balance, LoanEnd.reached, months);
  }

  /// A hundred years.
  static const longest = 1200;

  /// Whether [rest], still owed after an EMI, is paid along with it. Banks round
  /// the EMI to whole rupees and settle that in the last one. As a month of its
  /// own, half of all loans would end a month later here than at the bank.
  static bool isLittle(int rest, int payment) => rest * 20 <= payment;

  /// Owed before the first EMI.
  final int balance;
  final LoanEnd end;

  /// Empty when nothing is owed, and when there is no [end] to speak of.
  final List<LoanMonth> months;

  bool get hasEnd => end == LoanEnd.reached;

  /// The day of the last EMI. Null without an end, or when nothing is owed.
  Day? get last => months.lastOrNull?.day;

  /// All interest that is still to be paid. Null when it never ends.
  int? get interest =>
      hasEnd ? months.fold<int>(0, (sum, month) => sum + month.interest) : null;
}

/// The smallest EMI that pays off [balance] in [months] months.
int emiFor({required int balance, required int rate, required int months}) {
  assert(months > 0);
  if (balance <= 0) return 0;
  bool isEnough(int payment) => _isPaidIn(months, balance, rate, payment);

  // The usual formula comes within a hair of it, and the months decide. That
  // keeps the rounding of decimals out of the result.
  final monthly = rate / _wholeYear;
  final guess = rate == 0
      ? balance / months
      : balance * monthly / (1 - pow(1 + monthly, -months));
  var most = max(1, guess.round());
  var step = 1;
  while (!isEnough(most)) {
    most += step;
    step *= 2;
  }
  step = 1;
  var least = most - step;
  while (least > 0 && isEnough(least)) {
    most = least;
    step *= 2;
    least = most - step;
  }
  least = max(least, 0);
  // [least] is too little, and [most] is enough.
  while (most - least > 1) {
    final middle = (least + most) ~/ 2;
    isEnough(middle) ? most = middle : least = middle;
  }
  return most;
}

bool _isPaidIn(int months, int balance, int rate, int payment) {
  var owed = balance;
  for (var i = 0; i < months; i++) {
    final next = owed + loanInterest(owed, rate) - payment;
    if (next <= 0) return true;
    // It only grows from here.
    if (next >= owed) return false;
    owed = next;
  }
  return false;
}

// Paying more

enum ExtraRhythm { once, monthly }

/// What a bank does with an extra payment.
enum ExtraUse {
  /// The EMI stays, and the loan ends sooner.
  sooner,

  /// The end stays, and the EMI becomes smaller.
  smaller,
}

/// What paying extra would change. Only to try out: nothing of it is stored.
final class ExtraEffect {
  const ExtraEffect._(this.before, this.after, this.payment);

  /// [extra] is paid now, before the EMI on [first], or on top of every EMI.
  ///
  /// Null when the end is to stay the same and there is none.
  static ExtraEffect? of({
    required int balance,
    required int rate,
    required int payment,
    required Day first,
    required int extra,
    required ExtraRhythm rhythm,
    required ExtraUse use,
    int? dueDay,
  }) {
    assert(extra >= 0);
    LoanSchedule schedule(int balance, int payment) => LoanSchedule.of(
      balance: balance,
      rate: rate,
      payment: payment,
      first: first,
      dueDay: dueDay,
    );
    final before = schedule(balance, payment);
    final rest = max(0, balance - extra);
    switch ((use, rhythm)) {
      case (ExtraUse.sooner, ExtraRhythm.once):
        return ExtraEffect._(before, schedule(rest, payment), payment);
      case (ExtraUse.sooner, ExtraRhythm.monthly):
        return ExtraEffect._(
          before,
          schedule(balance, payment + extra),
          payment,
        );
      case (ExtraUse.smaller, _) when before.months.isEmpty:
        return null;
      case (ExtraUse.smaller, ExtraRhythm.once):
        final smaller = emiFor(
          balance: rest,
          rate: rate,
          months: before.months.length,
        );
        return ExtraEffect._(before, schedule(rest, smaller), smaller);
      case (ExtraUse.smaller, ExtraRhythm.monthly):
        // Worked out again after every extra payment, for the months that are
        // left then.
        final count = before.months.length;
        var next = payment;
        final after = LoanSchedule._build(
          balance: balance,
          rate: rate,
          first: first,
          dueDay: dueDay,
          paymentOf: (month, owed) {
            final emi = month == 0
                ? payment
                : emiFor(balance: owed, rate: rate, months: count - month);
            if (month == 1) next = emi;
            return emi + extra;
          },
        );
        return ExtraEffect._(before, after, after.months.length < 2 ? 0 : next);
    }
  }

  final LoanSchedule before;
  final LoanSchedule after;

  /// The EMI after the first extra payment, without anything extra. Zero when
  /// that already pays off everything.
  final int payment;

  /// How many EMIs fewer. Null when one of the two never ends.
  int? get monthsSaved => before.hasEnd && after.hasEnd
      ? before.months.length - after.months.length
      : null;

  /// Null when one of the two never ends. A lower EMI for a tiny extra payment
  /// can cost a little, and this is then below zero.
  int? get interestSaved => switch ((before.interest, after.interest)) {
    (final before?, final after?) => before - after,
    _ => null,
  };
}

/// The last day of the month in which the EMI of [last] falls: how a bill keeps
/// its last payment.
Day loanBillEnd(
  Day last, {
  required int dueDay,
  required MonthCalendar calendar,
}) {
  final month = calendar.containing(last);
  // Where months start on their last day, the 30th can count a day earlier.
  for (final period in [calendar.before(month), month]) {
    for (final date in calendar.dueDatesIn(period, dueDay)) {
      if (date.year == last.year && date.month == last.month) {
        return period.lastDay;
      }
    }
  }
  return month.lastDay;
}
