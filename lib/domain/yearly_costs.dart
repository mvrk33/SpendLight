/// Finds costs that come once a year, early enough to save for them.
library;

import 'calendar.dart';
import 'indian_letters.dart';
import 'money.dart';
import 'note_key.dart';
import 'spending_history.dart';
import 'suggestions.dart';

final class YearlyCost {
  const YearlyCost({
    required this.id,
    required this.about,
    required this.name,
    required this.amount,
    required this.paidOn,
    required this.years,
  });

  /// [payment] as something to save for again, whichever way it was found.
  factory YearlyCost.of(PastPayment payment, {required Day today}) {
    final isFresh = today.daysSince(payment.day) <= _freshFor;
    return YearlyCost(
      id: payment.id,
      about: isFresh ? payment.key : payment.id,
      name: payment.name.trim(),
      amount: payment.amount,
      paidOn: payment.day,
      years: isFresh ? 0 : 1,
    );
  }

  /// Of the expense or the bill it was paid as.
  final String id;

  /// What a No to it is stored under, with [SuggestionKind.yearly].
  /// Store one as well when a goal was made of it, which can have another name.
  final String about;

  /// As the user wrote it.
  final String name;

  /// What was paid then. Never raised by a guess.
  final int amount;
  final Day paidOn;

  /// In how many of the last two years it was paid around this time. Zero when
  /// it was paid just now.
  final int years;

  /// When it comes again, if that is every [months]. Always counted from the
  /// day it was paid, and never before [today].
  Day next(Day today, {int months = 12}) {
    for (var step = months; ; step += months) {
      final date = Day.clamped(paidOn.year, paidOn.month + step, paidOn.day);
      if (date >= today) return date;
    }
  }
}

/// An expense or a paid bill of about a year ago.
final class PastPayment {
  PastPayment({
    required this.id,
    required this.monthId,
    required this.day,
    required this.amount,
    required this.name,
    this.builtIn,
  }) : key = noteKey(name);

  final String id;
  final String monthId;
  final Day day;
  final int amount;

  /// The note, or the name of the bill.
  final String name;

  /// See [noteKey].
  final String key;

  /// The key of its category, if that is a built-in one.
  final String? builtIn;
}

/// That a note or a bill was there on a day. [isPaid] is false for an open bill
/// and for an expense that had money back.
typedef Occurrence = ({String key, String monthId, Day day, bool isPaid});

/// What has to be known to say which costs may come again.
final class YearAgo {
  const YearAgo({this.payments = const [], this.seen = const []});

  /// Paid in [yearAgoWindow], without goal money and money back.
  final List<PastPayment> payments;

  /// Everything since [yearlySeenFrom] that has the key of one of [payments],
  /// with the payments themselves.
  final List<Occurrence> seen;
}

const _soonest = 14;
const _latest = 90;
const _freshFor = 7;
const _askEvery = 7;
const _moves = 21;
const _most = 2;

/// Whole words. Left out on purpose: premium (petrol, coffee), policy,
/// admission, membership and tuition alone, which are often something else.
const _words = [
  'insurance', 'lic', 'school fees', 'college fees', 'property tax', //
  'house tax', 'road tax', 'amc', 'annual maintenance', 'policy premium',
  'vehicle service', 'car service', 'bike service', 'renewal',
  // Hindi, in both ways in which it is typed.
  'बीमा', 'इंश्योरेंस', 'एलआईसी', 'स्कूल फीस', 'स्कूल की फीस', 'कॉलेज फीस',
  'कॉलेज की फीस', 'प्रॉपर्टी टैक्स', 'संपत्ति कर', 'हाउस टैक्स', 'गृह कर',
  'रोड टैक्स', 'गाडी की सर्विस', 'कार की सर्विस', 'कार सर्विस',
  'बाइक की सर्विस',
  'बाइक सर्विस',
  'रिन्यूअल',
  'bima',
  'beema',
  'school ki fees',
  'college ki fees', 'gaadi ki service', 'car ki service', 'bike ki service',
];

/// They can hold anything.
const _leftOut = {'cash', 'cardBill'};

bool _isYearlyWord(String key) {
  final plain = ' ${plainLetters(key)} ';
  return _words.any((word) => plain.contains(' $word '));
}

bool _isPlanned(String name, Iterable<String> planned) =>
    planned.any((other) => matchNames(name, other) != NameMatch.none);

Day _monthsBefore(Day day, int months) =>
    Day.clamped(day.year, day.month - months, day.day);

/// When something was paid that may come again in 14 to 90 days.
Period yearAgoWindow(Day today) {
  final then = _monthsBefore(today, 12);
  return Period(then.addDays(_soonest), then.addDays(_latest + 1));
}

/// Far enough back to see the same cost two years ago.
Day yearlySeenFrom(Day today) => _monthsBefore(today, 25);

/// The smallest amount worth saving for a year ahead. [salary] is above zero.
int leastYearlyAmount(int salary) => ceilDiv(salary, 20);

/// A cost paid in the last days that probably comes again in a year, to ask
/// about once. [planned] holds the names of all goals that are not done and of
/// this month's bills. A No to any yearly cost keeps this quiet for a week.
YearlyCost? yearlyCostJustPaid(
  SpendingHistory history, {
  required Day today,
  required MonthCalendar calendar,
  required int? salary,
  required Iterable<String> planned,
  required SuggestionChoices choices,
}) {
  if (salary == null || salary <= 0) return null;
  if (!choices.wants(SuggestionKind.yearly)) return null;
  if (choices.saidNoLately(SuggestionKind.yearly, today, days: _askEvery)) {
    return null;
  }
  // The oldest first, so that a question stays until it is answered.
  for (final expense in history.newestFirst.reversed) {
    final age = today.daysSince(expense.day);
    if (age < 0 || age > _freshFor) continue;
    if (expense.fromGoal > 0 || expense.hasMoneyBack) continue;
    if (expense.amount * 100 < salary) continue;
    if (!_isYearlyWord(expense.key)) continue;
    if (choices.saidNo(SuggestionKind.yearly, expense.key)) continue;
    if (_isPlanned(expense.note, planned)) continue;
    if (_isMonthly(expense, history, calendar)) continue;
    if (_comesSooner(expense, history, calendar)) continue;
    return YearlyCost(
      id: expense.id,
      about: expense.key,
      name: expense.note.trim(),
      amount: expense.amount,
      paidOn: expense.day,
      years: 0,
    );
  }
  return null;
}

/// Whether it was also there in two of the three months before.
bool _isMonthly(
  PastExpense expense,
  SpendingHistory history,
  MonthCalendar calendar,
) {
  final month = calendar.containing(expense.day);
  final from = calendar.step(month, -3).start;
  return {
        for (final other in history.withKey(expense.key))
          if (other.day >= from && other.day < month.start)
            calendar.containing(other.day),
      }.length >=
      2;
}

/// Whether it was there two to ten months before as well. School fees every three
/// months are nothing to save for until next year. One month before it can be
/// the insurance of another car.
bool _comesSooner(
  PastExpense expense,
  SpendingHistory history,
  MonthCalendar calendar,
) {
  int monthOf(Day day) {
    final (:year, :month) = calendar.containing(day).label;
    return year * 12 + month;
  }

  final now = monthOf(expense.day);
  return history.withKey(expense.key).any((other) {
    final ago = now - monthOf(other.day);
    return ago >= 2 && ago <= 10;
  });
}

/// Costs of a year ago that may come again soon, the nearest first. One year
/// cannot tell a yearly cost from a single one, so it takes a clear word or the
/// same cost two years ago. [planned] is as for [yearlyCostJustPaid].
List<YearlyCost> yearlyCostsComing(
  YearAgo past, {
  required Day today,
  required int? salary,
  required Iterable<String> planned,
  required SuggestionChoices choices,
}) {
  if (salary == null || salary <= 0) return const [];
  if (!choices.wants(SuggestionKind.yearly)) return const [];
  final window = yearAgoWindow(today);
  final least = leastYearlyAmount(salary);
  final lately = _monthsBefore(today, 13);

  final seen = <String, List<Occurrence>>{};
  for (final other in past.seen) {
    (seen[other.key] ??= []).add(other);
  }
  final latest = <String, PastPayment>{};
  for (final payment in past.payments) {
    if (payment.key.isEmpty || payment.amount < least) continue;
    if (!window.contains(payment.day)) continue;
    if (_leftOut.contains(payment.builtIn)) continue;
    final other = latest[payment.key];
    if (other == null || payment.day > other.day) {
      latest[payment.key] = payment;
    }
  }

  final found = <YearlyCost>[];
  for (final payment in latest.values) {
    if (choices.saidNo(SuggestionKind.yearly, payment.id)) continue;
    final same = seen[payment.key] ?? const [];
    if (same.any((o) => o.day >= lately && o.monthId != payment.monthId)) {
      continue;
    }
    // Festivals move by some weeks.
    final yearBefore = _monthsBefore(payment.day, 12);
    final isRepeated = same.any(
      (o) => o.isPaid && o.day.daysSince(yearBefore).abs() <= _moves,
    );
    // A stay in hospital must never come back as a reminder.
    final isEnough = isRepeated && payment.builtIn != 'health';
    if (!isEnough && !_isYearlyWord(payment.key)) continue;
    found.add(
      YearlyCost(
        id: payment.id,
        about: payment.id,
        name: payment.name.trim(),
        amount: payment.amount,
        paidOn: payment.day,
        years: isRepeated ? 2 : 1,
      ),
    );
  }
  found.sort((a, b) {
    final byDay = a.paidOn.compareTo(b.paidOn);
    return byDay != 0 ? byDay : b.amount.compareTo(a.amount);
  });
  // Last, because comparing names is slow and few are needed.
  return found
      .where((cost) => !_isPlanned(cost.name, planned))
      .take(_most)
      .toList();
}
