import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/stores/history_store.dart';
import '../data/stores/ledger_store.dart';
import '../domain/bill_habits.dart';
import '../domain/calendar.dart';
import '../domain/copy_plan.dart';
import '../domain/double_check.dart';
import '../domain/insight_rules.dart';
import '../domain/models.dart';
import '../domain/month_pace.dart';
import '../domain/month_range.dart';
import '../domain/note_key.dart';
import '../domain/suggestions.dart';
import '../domain/yearly_costs.dart';
import 'cloud.dart';
import 'goals.dart';
import 'insights.dart';
import 'providers.dart';
import 'suggestions.dart';

/// The one question on the Month screen.
sealed class MonthCard {
  const MonthCard();

  /// What "Stop these" turns off.
  SuggestionKind get kind;

  /// Stays the same as long as it is the same question.
  String get id;
}

final class CountedTwiceCard extends MonthCard {
  const CountedTwiceCard(this.pair, this.category);

  final CountedTwice pair;

  /// Of the expense.
  final CategoryRow? category;

  @override
  SuggestionKind get kind => SuggestionKind.bills;

  @override
  String get id => 'bill ${pair.bill.id} ${pair.expense.id}';
}

final class MonthlyCard extends MonthCard {
  const MonthlyCard(this.expense);

  final MonthlyExpense expense;

  @override
  SuggestionKind get kind => SuggestionKind.monthly;

  @override
  String get id => 'monthly ${expense.key}';
}

final class YearlyCard extends MonthCard {
  const YearlyCard(this.cost);

  final YearlyCost cost;

  @override
  SuggestionKind get kind => SuggestionKind.yearly;

  @override
  String get id => 'yearly ${cost.about}';
}

/// Every bill that does not come each month, as it was last. Also those that
/// have ended.
final billsWithRhythmProvider = StreamProvider.autoDispose<List<CopySource>>(
  (ref) => ref.watch(ledgerStoreProvider).watchBillsWithRhythm(),
);

/// Whether to remind of a missing backup, a week after the start. It comes once,
/// and any answer ends it. Null while loading.
final backupReminderProvider = Provider.autoDispose<bool?>((ref) {
  if (ref.watch(cloudConfigProvider) == null) return false;
  final since = ref.watch(_reminderSinceProvider);
  final cloud = ref.watch(cloudProvider);
  if (!since.hasValue || !cloud.hasValue) return null;
  final from = since.value;
  return from != null &&
      !cloud.requireValue.isOn &&
      ref.watch(todayProvider).daysSince(from) >= 7;
});

final _reminderSinceProvider = StreamProvider.autoDispose<Day?>(
  (ref) => ref.watch(settingsStoreProvider).watchBackupReminder(),
);

/// The oldest of the last months that brought something over which was corrected
/// since. Until that is decided again, the correction does not reach the current
/// month. Null when all is well. Months where nothing was brought over stay
/// quiet.
final earlierCarryProvider = Provider.autoDispose<AsyncValue<MonthData?>>((
  ref,
) {
  final today = ref.watch(todayProvider);
  return ref
      .watch(_earlierMonthsProvider(ref.watch(currentPeriodProvider)))
      .whenData(
        (earlier) => earlier.months
            .where(
              (month) =>
                  month.carryDecidedOn != null &&
                  (month.carryIn != 0 || month.carryDecidedOn == 0) &&
                  !month.needsSetup &&
                  month.undecidedCarry(today) != null,
            )
            .firstOrNull,
      );
});

/// Whether the Month screen asks for something else already: a backup that
/// stopped, a balance check, last month's money, or covering what was
/// overspent. True as long as that is not known, or a card would show and
/// vanish.
final _hasOtherRowProvider = Provider.autoDispose<bool>((ref) {
  final cloud = ref.watch(cloudProvider);
  if (cloud.isLoading && !cloud.hasValue) return true;
  if (cloud.value?.needsUser ?? false) return true;
  if (ref.watch(backupReminderProvider) ?? true) return true;

  final period = ref.watch(currentPeriodProvider);
  final data = ref.watch(monthDataProvider(period)).value;
  final declined = ref.watch(checkDeclinedProvider);
  if (data == null || !declined.hasValue) return true;
  final today = ref.watch(todayProvider);
  if (data.offersCheck(today, declinedOn: declined.value)) return true;
  if (data.undecidedCarry(today) != null) return true;
  final earlier = ref.watch(earlierCarryProvider);
  if (!earlier.hasValue && !earlier.hasError || earlier.value != null) {
    return true;
  }

  final summary = data.summary(today);
  if (!summary.hasSalary || !summary.isOver) return false;
  final goals = ref.watch(goalsProvider(period)).value;
  return goals == null || goals.any((goal) => goal.balance > 0);
});

/// Names of the goals that are not done, of this month's bills, and of all that
/// do not come every month: a yearly bill is no surprise. Null while loading.
final _plannedNamesProvider = Provider.autoDispose<List<String>?>((ref) {
  final period = ref.watch(currentPeriodProvider);
  final goals = ref.watch(goalsProvider(period)).value;
  final data = ref.watch(monthDataProvider(period)).value;
  final seldom = ref.watch(billsWithRhythmProvider).value;
  if (goals == null || data == null || seldom == null) return null;
  return [
    for (final view in goals)
      if (view.goal.state != GoalState.done) view.goal.name,
    for (final bill in data.fixed) bill.name,
    for (final bill in seldom) bill.name,
  ];
});

/// What the Month screen asks, if anything. See [firstSuggestion].
final monthCardProvider = Provider.autoDispose<MonthCard?>((ref) {
  final choices = ref.watch(choicesProvider).value;
  final isCurrentMonth = ref.watch(monthOffsetProvider) == 0;
  // Nothing is read when nothing needs it.
  if (choices == null ||
      ![...cardKinds, SuggestionKind.usual].any(choices.wants)) {
    return null;
  }
  // Also while another month is on the screen. Usual expenses only show when
  // this is there before somebody adds one.
  final history = ref.watch(historyProvider).value;
  if (!isCurrentMonth) return null;
  final calendar = ref.watch(calendarProvider).value;
  final period = ref.watch(currentPeriodProvider);
  final data = ref.watch(monthDataProvider(period)).value;
  if (history == null || calendar == null || data == null) return null;
  final today = ref.watch(todayProvider);

  MonthCard? countedTwiceCard() {
    final pair = countedTwice(
      data.input(),
      history,
      today: today,
      choices: choices,
    );
    return pair == null
        ? null
        : CountedTwiceCard(pair, data.categories[pair.expense.categoryId]);
  }

  MonthCard? monthlyCard() {
    final seldom = ref.watch(billsWithRhythmProvider).value;
    if (seldom == null) return null;
    final offered = {...ref.watch(suggestedCategoriesProvider).keys};
    final bills = [..._knownBills(data), ..._asKnown(seldom)];
    for (final expense in [
      ...monthlyExpenses(
        history,
        last: period,
        calendar: calendar,
        salary: data.salary,
        offered: offered,
        bills: bills,
      ),
      ...seldomExpenses(
        history,
        now: period,
        calendar: calendar,
        salary: data.salary,
        offered: offered,
        bills: bills,
      ),
    ]) {
      if (!choices.saidNo(SuggestionKind.monthly, expense.key)) {
        return MonthlyCard(expense);
      }
    }
    return null;
  }

  MonthCard? yearlyCard() {
    final planned = ref.watch(_plannedNamesProvider);
    final cost = planned == null
        ? null
        : yearlyCostJustPaid(
            history,
            today: today,
            calendar: calendar,
            salary: data.salary,
            planned: planned,
            choices: choices,
          );
    return cost == null ? null : YearlyCard(cost);
  }

  return firstSuggestion(
    {
      SuggestionKind.bills: countedTwiceCard,
      SuggestionKind.monthly: monthlyCard,
      SuggestionKind.yearly: yearlyCard,
    },
    choices: choices,
    today: today,
    isCurrentMonth: isCurrentMonth,
    needsSetup: data.needsSetup,
    hasOtherRow: ref.watch(_hasOtherRowProvider),
    hasAnswered: ref.watch(hasAnsweredProvider),
  );
});

/// Whether no question about money waits on the Month screen, and none was just
/// answered. A suggestion can stay there for weeks and is no such question.
/// False as long as that is not known.
final hasNoMoneyQuestionProvider = Provider.autoDispose<bool>((ref) {
  if (ref.watch(monthOffsetProvider) != 0 ||
      ref.watch(hasAnsweredProvider) ||
      ref.watch(_hasOtherRowProvider)) {
    return false;
  }
  final data = ref
      .watch(monthDataProvider(ref.watch(currentPeriodProvider)))
      .value;
  // The page itself then asks for the salary or the bills.
  return data != null && !data.needsSetup && data.salary != null;
});

/// Whether the Month screen has room for something that is not about money. No
/// question and no suggestion is waiting then. False as long as that is not
/// known.
final isMonthQuietProvider = Provider.autoDispose<bool>((ref) {
  if (!ref.watch(hasNoMoneyQuestionProvider)) return false;
  final choices = ref.watch(choicesProvider).value;
  if (choices == null) return false;
  if (cardKinds.any(choices.wants) &&
      (!ref.watch(historyProvider).hasValue ||
          ref.watch(_plannedNamesProvider) == null)) {
    return false;
  }
  return ref.watch(monthCardProvider) == null;
});

List<KnownBill> _knownBills(MonthData data) => [
  for (final bill in data.fixed)
    (name: bill.name, categoryId: bill.categoryId, amount: bill.planned),
];

List<KnownBill> _asKnown(List<CopySource> bills) => [
  for (final bill in bills)
    (name: bill.name, categoryId: bill.categoryId, amount: bill.planned),
];

typedef _Earlier = ({List<InsightMonth> months, Day? firstLogged});

final _earlierMonthsProvider = StreamProvider.autoDispose
    .family<EarlierMonths, Period>((ref, now) {
      final calendar = ref.watch(calendarProvider).value;
      if (calendar == null || !ref.watch(firstFrameProvider).hasValue) {
        return const Stream.empty();
      }
      return ref.watch(ledgerStoreProvider).watchEarlier(now, calendar);
    });

/// Added up once, not after every expense of this month.
final _earlierProvider = Provider.autoDispose.family<_Earlier?, Period>((
  ref,
  now,
) {
  final earlier = ref.watch(_earlierMonthsProvider(now)).value;
  if (earlier == null) return null;
  final today = ref.watch(todayProvider);
  return (
    months: [for (final month in earlier.months) insightMonth(month, today)],
    firstLogged: earlier.firstLogged,
  );
});

/// How the month in progress is going against its plan. Null while that is not
/// known, or when there is nothing to compare.
final monthPaceProvider = Provider.autoDispose<MonthPace?>((ref) {
  if (ref.watch(monthOffsetProvider) != 0) return null;
  if (ref.watch(moneyFormatProvider).isHidden) return null;
  final period = ref.watch(currentPeriodProvider);
  final data = ref.watch(monthDataProvider(period)).value;
  if (data == null || data.needsSetup || data.salary == null) return null;
  final earlier = ref.watch(_earlierProvider(period));
  if (earlier == null) return null;
  final today = ref.watch(todayProvider);
  // The first expense of all can be one of this month, which is newer than what
  // was read of the earlier ones.
  final first = [
    ?earlier.firstLogged,
    for (final entry in data.entries)
      if (entry.kind != EntryKind.income) entry.day,
  ].fold<Day?>(null, (a, b) => a == null || b < a ? b : a);
  return MonthPace.of(
    data.summary(today),
    period: period,
    today: today,
    firstLogged: first,
  );
});

/// How the current month may end. Null when nothing honest can be said, and
/// while another month is on the screen.
final monthRangeProvider = Provider.autoDispose<MonthRange?>((ref) {
  if (ref.watch(monthOffsetProvider) != 0) return null;
  if (ref.watch(moneyFormatProvider).isHidden) return null;
  final choices = ref.watch(choicesProvider).value;
  if (!(choices?.wants(SuggestionKind.range) ?? false)) return null;
  final period = ref.watch(currentPeriodProvider);
  final data = ref.watch(monthDataProvider(period)).value;
  // The older months are not even read for these.
  if (data == null || data.needsSetup || data.salary == null) return null;
  final earlier = ref.watch(_earlierProvider(period));
  if (earlier == null) return null;
  final today = ref.watch(todayProvider);
  return MonthRange.of(
    insightMonth(data, today),
    older: earlier.months,
    today: today,
    firstLogged: earlier.firstLogged,
    goalAmount: data.goalAmount,
  );
});

/// A month that is being planned by copying another one.
typedef Copying = ({Period from, Period to});

/// The bills of a month, to copy, and all that do not come every month.
final copySourcesProvider = StreamProvider.autoDispose
    .family<List<CopySource>, Period>(
      (ref, from) => ref.watch(ledgerStoreProvider).watchCopySources(from),
    );

/// Bills that were typed while a month is being set up. Nothing is saved before
/// the button of that page: a month with a bill of its own would no longer ask
/// for the others, and look far too rich. They go when the page closes. Only when
/// the app goes away does the page keep them, as locking closes it as well.
final typedBillsProvider = NotifierProvider.autoDispose
    .family<TypedBillsNotifier, List<NewBill>, Period>(
      (_) => TypedBillsNotifier(),
    );

class TypedBillsNotifier extends Notifier<List<NewBill>> {
  @override
  List<NewBill> build() => const [];

  void add(NewBill bill) => state = [...state, bill];

  /// Once they are saved.
  void clear() => state = const [];
}

/// What was really paid, for `betterAmount`, by the series of the bill. Empty
/// when these suggestions are off or amounts are hidden. Then only what was paid
/// in the month being copied is offered.
final billPaymentsProvider = FutureProvider.autoDispose
    .family<Map<String, List<BillPayment>>, Copying>((ref, copying) async {
      final ledger = ref.watch(ledgerStoreProvider);
      final calendar = ref.watch(calendarProvider.future);
      final isWanted = ref.watch(
        choicesProvider.selectAsync(
          (choices) => choices.wants(SuggestionKind.amounts),
        ),
      );
      final isHidden = ref.watch(moneyFormatProvider.select((f) => f.isHidden));
      if (isHidden || !await isWanted) return const {};
      return ledger.billPayments(
        from: copying.from,
        to: copying.to,
        calendar: await calendar,
      );
    });

/// "You also paid": what was added by hand in each of the three months before
/// the one being planned, the largest first.
final alsoPaidProvider = Provider.autoDispose
    .family<List<MonthlyExpense>, Copying>((ref, copying) {
      final choices = ref.watch(choicesProvider).value;
      if (!(choices?.wants(SuggestionKind.monthly) ?? false)) return const [];
      final history = ref.watch(historyProvider).value;
      final calendar = ref.watch(calendarProvider).value;
      final data = ref.watch(monthDataProvider(copying.to)).value;
      final sources = ref.watch(copySourcesProvider(copying.from)).value;
      if (history == null ||
          calendar == null ||
          data == null ||
          sources == null) {
        return const [];
      }
      return [
        for (final expense in monthlyExpenses(
          history,
          last: calendar.before(copying.to),
          calendar: calendar,
          salary: data.salary,
          offered: {...ref.watch(suggestedCategoriesProvider).keys},
          bills: [..._knownBills(data), ..._asKnown(sources)],
        ))
          if (!choices!.saidNo(SuggestionKind.monthly, expense.key)) expense,
      ];
    });

/// Read when the page opens, once a day and when the salary changes. Not after
/// every change: it looks at two years.
final _yearAgoProvider = FutureProvider.autoDispose<YearAgo>((ref) async {
  final store = HistoryStore(ref.watch(databaseProvider));
  final today = ref.watch(todayProvider);
  final salary = ref.watch(
    monthDataProvider(ref.watch(currentPeriodProvider))
        .select((month) => month.value?.salary),
  );
  await ref.watch(firstFrameProvider.future);
  return store.yearAgo(today: today, salary: salary);
});

/// "Coming up" on the Plan page: yearly costs of the next three months, the
/// nearest first. Empty while loading too.
final comingUpProvider = Provider.autoDispose<List<YearlyCost>>((ref) {
  final choices = ref.watch(choicesProvider).value;
  if (!(choices?.wants(SuggestionKind.yearly) ?? false)) return const [];
  final past = ref.watch(_yearAgoProvider).value;
  final planned = ref.watch(_plannedNamesProvider);
  final period = ref.watch(currentPeriodProvider);
  final data = ref.watch(monthDataProvider(period)).value;
  if (past == null || planned == null || data == null) return const [];
  return yearlyCostsComing(
    YearAgo(
      payments: past.payments,
      seen: [
        ...past.seen,
        // Paid since that was read, so it does not have to be saved for.
        for (final entry in data.entries)
          if (entry.kind == EntryKind.expense)
            (
              key: noteKey(entry.note),
              monthId: entry.monthId,
              day: entry.day,
              isPaid: true,
            ),
      ],
    ),
    today: ref.watch(todayProvider),
    salary: data.salary,
    planned: planned,
    choices: choices!,
  );
});
