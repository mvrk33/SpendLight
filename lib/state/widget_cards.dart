import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/stores/debt_store.dart';
import '../data/stores/goal_store.dart';
import '../data/stores/ledger_store.dart';
import '../data/stores/loan_store.dart';
import '../data/db/app_database.dart';
import '../domain/calendar.dart';
import '../domain/debts.dart';
import '../domain/home_widget_plan.dart';
import '../domain/models.dart';
import '../domain/occasions.dart';
import '../domain/quick_entry.dart';
import '../domain/widget_cards.dart';
import '../l10n/app_localizations.dart';
import '../ui/category_look.dart';
import '../ui/dates.dart';
import '../ui/goal_look.dart';
import '../ui/icons.dart';
import '../ui/money_format.dart';
import '../ui/occasion_look.dart';
import 'category_look_of.dart';
import 'goals.dart';
import 'home_widget.dart';
import 'loans.dart';
import 'occasions.dart';
import 'pay_bill.dart';
import 'people.dart';
import 'providers.dart';
import 'quick_add.dart';
import 'reminders.dart';

/// What the small widgets on the home screen may say, as far as each of those
/// that are there needs it. Nothing is read for one that is not.
final class CardFacts {
  const CardFacts({
    required this.today,
    required this.period,
    required this.kinds,
    this.occasionsChosen = const {},
    this.lastTick = '',
    this.month,
    this.isMonthKnown = false,
    this.left = const [],
    this.bill,
    this.goals = const [],
    this.toSetAside = 0,
    this.occasions = const [],
    this.everydayByDay = const {},
    this.people = const [],
    this.loan,
  });

  final Day today;
  final Period period;
  final Set<WidgetKind> kinds;

  /// What the widgets for an occasion show. An empty text is for the next one.
  final Set<String> occasionsChosen;

  /// The ID of what was ticked off last, see [TickKind].
  final String lastTick;
  final MonthData? month;

  /// Whether the Month screen has an amount for what is left.
  final bool isMonthKnown;
  final List<HomeWidgetDay> left;
  final FirstBill? bill;
  final List<GoalView> goals;

  /// What is still to be set aside this month.
  final int toSetAside;
  final List<PlannedOccasion> occasions;
  final Map<Day, int> everydayByDay;
  final List<PersonView> people;
  final LoanView? loan;
}

/// The bill to pay first. [data] is its month, and [item] the bill there, when
/// it is saved already.
typedef FirstBill = ({
  OpenBill bill,
  AppIcon icon,
  MonthData? data,
  FixedItemRow? item,
});

/// What may be kept for them. [facts] is null when that is nothing.
typedef CardPlan = ({CardFacts? facts});

/// What was ticked off on the home screen last.
final _lastTickProvider = StreamProvider.autoDispose<String>(
  (ref) => ref.watch(tickStoreProvider).watchLast(),
);

/// Null means that this is not known right now, such as while the app is locked,
/// and that nothing may change.
final cardPlanProvider = Provider.autoDispose<CardPlan?>((ref) {
  final mayTell = ref.watch(mayTellPhoneProvider);
  if (mayTell == null) return null;
  if (!mayTell) return (facts: null);
  // While it is asked for again, the old answer may be wrong.
  final answer = ref.watch(homeWidgetStatusProvider);
  final status = answer.isLoading ? null : answer.value;
  final isWanted = ref.watch(homeAmountsProvider).value;
  final isHidden = ref.watch(hideAmountsProvider).value;
  if (status == null || isWanted == null || isHidden == null) return null;
  // What "Quick add" offers is in the settings of the small sheet.
  final kinds = {...status.kinds}..remove(WidgetKind.quickAdd);
  if (kinds.isEmpty || !isWanted || isHidden) return (facts: null);
  final facts = _factsFor(ref, kinds, {...status.occasions.values});
  return facts == null ? null : (facts: facts);
});

CardFacts? _factsFor(Ref ref, Set<WidgetKind> kinds, Set<String> chosen) {
  // Otherwise the usual currency would be written down for a moment, or the
  // month would be the wrong one.
  final calendar = ref.watch(calendarProvider).value;
  if (calendar == null || !ref.watch(chosenCurrencyProvider).hasValue) {
    return null;
  }
  final today = ref.watch(todayProvider);
  final period = ref.watch(currentPeriodProvider);
  bool has(WidgetKind kind) => kinds.contains(kind);
  MonthData? dataOf(Period month) => ref.watch(monthDataProvider(month)).value;

  MonthData? month;
  if (const {
    WidgetKind.today,
    WidgetKind.bill,
    WidgetKind.week,
    WidgetKind.whereItWent,
    WidgetKind.split,
  }.any(has)) {
    month = dataOf(period);
    if (month == null) return null;
  }

  var left = const <HomeWidgetDay>[];
  if (has(WidgetKind.slim)) {
    final days = ref.watch(homeWidgetDaysProvider);
    if (days == null) return null;
    left = days;
  }

  FirstBill? bill;
  if (has(WidgetKind.bill)) {
    final before = dataOf(calendar.before(period));
    final after = dataOf(calendar.after(period));
    final reminders = ref.watch(reminderInputProvider).value;
    if (before == null || after == null || reminders == null) return null;
    bill = _firstBill([before, month!, after], reminders, today);
  }

  final everyday = <Day, int>{};
  if (has(WidgetKind.week)) {
    final monday = mondayOf(today);
    for (final one in [
      if (monday < period.start) calendar.before(period),
      period,
      if (weekShownUntil(today) >= period.end) calendar.after(period),
    ]) {
      final data = dataOf(one);
      if (data == null) return null;
      for (final MapEntry(key: day, value: spent)
          in data.summary(today).everydayByDay.entries) {
        everyday[day] = (everyday[day] ?? 0) + spent;
      }
    }
  }

  var goals = const <GoalView>[];
  var toSetAside = 0;
  if (has(WidgetKind.goals)) {
    final all = ref.watch(goalsProvider(period)).value;
    final plan = ref.watch(goalPlanProvider(period));
    if (all == null || plan == null) return null;
    goals = [
      for (final goal in all)
        if (goal.isActive) goal,
    ];
    toSetAside = plan.suggested;
  }

  var occasions = const <PlannedOccasion>[];
  if (has(WidgetKind.occasion) || has(WidgetKind.festivals)) {
    final all = ref.watch(occasionsProvider).value;
    if (all == null) return null;
    occasions = [
      for (final view in all)
        if (!view.isDone)
          (
            id: view.id,
            name: view.name,
            kind: view.row.kind,
            start: view.row.startDay,
            end: view.row.endDay,
            budget: view.sum.budget,
            spent: view.sum.spent,
          ),
    ];
  }

  var people = const <PersonView>[];
  if (has(WidgetKind.split)) {
    final all = ref.watch(peopleProvider).value;
    if (all == null) return null;
    people = all;
  }

  LoanView? loan;
  if (has(WidgetKind.loan)) {
    final all = ref.watch(loansProvider).value;
    if (all == null) return null;
    loan = all.where((view) => !view.isClosed).firstOrNull;
  }

  var lastTick = '';
  if (has(WidgetKind.bill) || has(WidgetKind.split)) {
    final last = ref.watch(_lastTickProvider).value;
    if (last == null) return null;
    lastTick = last;
  }

  return CardFacts(
    today: today,
    period: period,
    kinds: kinds,
    occasionsChosen: chosen,
    lastTick: lastTick,
    month: month,
    isMonthKnown: month != null && !month.needsSetup && month.salary != null,
    left: left,
    bill: bill,
    goals: goals,
    toSetAside: toSetAside,
    occasions: occasions,
    everydayByDay: everyday,
    people: people,
    loan: loan,
  );
}

/// Of the [months], which are the one before, this one and the next, and of what
/// is expected in those that nobody has set up yet. Bills from the end of a month
/// are often paid in the next.
FirstBill? _firstBill(
  List<MonthData> months,
  ReminderInput reminders,
  Day today,
) {
  final first = nextBill(
    openBills(
      saved: [
        for (final month in months)
          for (final item in month.fixed)
            if (item.status == FixedStatus.open)
              (
                seriesId: item.seriesId,
                itemId: item.id,
                name: item.name,
                amount: item.planned,
                due: item.dueDate,
              ),
      ],
      expected: [
        for (final date in reminders.next(today))
          (
            seriesId: date.id,
            itemId: null,
            name: date.name,
            amount: date.amount ?? 0,
            due: date.day,
          ),
      ],
      settled: {
        for (final month in months)
          for (final item in month.fixed)
            if (item.dueDate case final due?
                when item.status != FixedStatus.open)
              (item.seriesId, due),
      },
    ),
  );
  if (first == null) return null;
  final category = [
    for (final month in months)
      for (final item in month.fixed)
        if (item.seriesId == first.seriesId) ?month.categories[item.categoryId],
  ].firstOrNull;
  final saved = [
    for (final month in months)
      for (final item in month.fixed)
        if (item.id == first.itemId) (data: month, item: item),
  ].firstOrNull;
  return (
    bill: first,
    data: saved?.data,
    item: saved?.item,
    icon: billIcon(
      first.name,
      icon: category?.icon,
      builtIn: category?.builtIn,
    ),
  );
}

const _uuid = Uuid();

/// The same as long as nothing has changed. See [WidgetTick].
String _tickId(CardFacts facts, String about) =>
    _uuid.v5(Namespace.url.value, 'spendlight:tick:$about:${facts.lastTick}');

/// Everything that is kept for them, in words. Without a card for a day the
/// widget says [Texts.homeWidgetLater].
String cardsFile(BuildContext context, CardFacts facts, MoneyFormat format) {
  final cards = cardsInWords(context, facts, format);
  return jsonEncode({
    'later': Texts.of(context).homeWidgetLater,
    'cards': {
      for (final MapEntry(:key, value: days) in cards.entries)
        key: cardSpans(days, jsonEncode),
    },
  });
}

typedef CardDays = List<({Day day, WidgetCard answer})>;

/// The cards of each widget that is there, by [cardKey].
Map<String, CardDays> cardsInWords(
  BuildContext context,
  CardFacts facts,
  MoneyFormat format,
) {
  final words = _CardWords(context, facts, format);
  return {
    for (final kind in facts.kinds)
      if (kind == WidgetKind.occasion)
        for (final chosen in facts.occasionsChosen)
          cardKey(kind, occasion: chosen): words.occasion(chosen)
      else
        cardKey(kind): switch (kind) {
          WidgetKind.today => words.today(),
          WidgetKind.bill => words.bill(),
          WidgetKind.goals => words.goals(),
          WidgetKind.week => words.week(),
          WidgetKind.festivals => words.festivals(),
          WidgetKind.whereItWent => words.whereItWent_(),
          WidgetKind.split => words.split(),
          WidgetKind.loan => words.loan(),
          WidgetKind.slim => words.slim(),
          WidgetKind.occasion || WidgetKind.quickAdd => const [],
        },
  };
}

class _CardWords {
  _CardWords(this.context, this.facts, this.format)
    : texts = Texts.of(context),
      lastDay = facts.period.lastDay;

  final BuildContext context;
  final CardFacts facts;
  final MoneyFormat format;
  final Texts texts;

  /// Of the month.
  final Day lastDay;

  Day get _today => facts.today;

  /// For what does not change with the month.
  Day get _farthest => _today.addDays(farthestAhead);

  /// The same until [until], or until the month ends.
  CardDays _until(WidgetCard card, [Day? until]) =>
      eachDay(from: _today, until: until ?? lastDay, answer: (_) => card);

  CardDays today() => !facts.isMonthKnown
      ? const []
      : eachDay(
          from: _today,
          until: lastDay,
          answer: (day) {
            final now = todayLeft(facts.month!.input(), day);
            if (now == null) return null;
            final (:left, :perDay, :spent, :lit) = now;
            final isOver = left < 0;
            return WidgetCard(
              title: isOver ? texts.widgetOverToday : texts.today,
              icon: AppIcon.wallet.name,
              big: format.roughly(left.abs()),
              isOver: isOver,
              line: texts.widgetLeftOf(format.roughly(perDay)),
              bar: lit,
              foot: texts.occasionSpentOnly(format(spent)),
              counts: true,
            );
          },
        );

  CardDays bill() {
    final first = facts.bill;
    if (first == null) {
      return _until(
        WidgetCard(
          title: texts.widgetBill,
          icon: AppIcon.calendar.name,
          line: texts.widgetBillNone,
        ),
      );
    }
    final (:bill, :icon, :data, :item) = first;
    final amount = bill.amount > 0 ? format(bill.amount) : null;
    final due = bill.due;
    final date = due == null ? null : dateWithWeekday(context, due);
    return eachDay(
      from: _today,
      until: billShownUntil(bill, today: _today, lastDay: lastDay),
      answer: (day) => WidgetCard(
        title: due != null && due < day
            ? texts.wasDue(date!)
            : texts.widgetBill,
        icon: icon.name,
        big: bill.name,
        line: [?amount, if (due != null && due >= day) date!].join(', '),
        about: bill.itemId,
        tap: switch (item) {
          final item? when bill.amount > 0 => WidgetTick(
            id: _billTick(item.id),
            kind: TickKind.paid,
            about: item.id,
            amount: bill.amount,
            label: texts.paid,
            asks: texts.widgetPaidAsk,
            isInApp: isPaidAsked(data!, item, day),
          ),
          _ => null,
        },
      ),
    );
  }

  String _billTick(String itemId) => _tickId(facts, 'paid:$itemId');

  CardDays goals() => eachDay(
    from: _today,
    until: _farthest,
    answer: (day) => WidgetCard(
      title: texts.goalsTitle,
      icon: AppIcon.flag.name,
      line: facts.goals.isEmpty ? texts.widgetGoalsNone : '',
      // The next month has an amount of its own.
      foot: facts.toSetAside > 0 && day <= lastDay
          ? texts.goalsWaiting(format(facts.toSetAside))
          : '',
      rows: [
        for (final view in facts.goals.take(4))
          WidgetRow(
            name: view.goal.name,
            icon: goalIconFor(view.goal.type, view.goal.name).name,
            end: texts.ofAmount(format(view.saved), format(view.goal.target)),
            bar: goalPart(view.saved, view.goal.target),
            about: view.goal.id,
          ),
      ],
    ),
  );

  CardDays occasion(String chosen) {
    if (occasionOn(facts.occasions, _today, chosen: chosen) == null) {
      return _until(
        WidgetCard(
          title: texts.widgetOccasion,
          icon: AppIcon.fireworks.name,
          line: texts.widgetOccasionNone,
        ),
        _farthest,
      );
    }
    return eachDay(
      from: _today,
      until: _farthest,
      answer: (day) {
        final now = occasionOn(facts.occasions, day, chosen: chosen);
        if (now == null) return null;
        final (:occasion, :time) = now;
        final length =
            (occasion.end ?? occasion.start).daysSince(occasion.start) + 1;
        final budget = occasion.budget;
        return WidgetCard(
          title: occasion.name,
          icon: occasionIcon(occasion.kind).name,
          big: time.phase == OccasionPhase.ahead && time.days > 1
              ? texts.daysShort(time.days)
              : occasionWhen(texts, time, length: length),
          hasUnit: true,
          line: texts.occasionSpentOnly(format(occasion.spent)),
          bar: budget == null
              ? null
              : (occasion.spent * wholeBar ~/ budget).clamp(0, wholeBar),
          foot: budget == null ? '' : texts.goalOf(format(budget)),
          about: occasion.id,
        );
      },
    );
  }

  CardDays week() => eachDay(
    from: _today,
    until: weekShownUntil(_today),
    answer: (day) {
      final (:total, :bars) = weekSpent(facts.everydayByDay, day);
      return WidgetCard(
        title: texts.widgetWeek,
        icon: AppIcon.bars.name,
        big: format(total),
        counts: true,
        week: [
          for (final bar in bars)
            (
              name: weekdayLetter(context, bar.day),
              height: bar.height,
              isToday: bar.day == day,
            ),
        ],
        said: [
          '${texts.widgetWeek}: ${format(total)}',
          for (final bar in bars)
            if (bar.day <= day)
              '${weekdayName(context, bar.day)} ${format(bar.spent)}',
        ].join(', '),
      );
    },
  );

  CardDays festivals() => eachDay(
    from: _today,
    until: lastDay,
    answer: (day) {
      final left = occasionsLeftIn(facts.period, facts.occasions, day);
      return WidgetCard(
        title: texts.widgetFestivals,
        icon: AppIcon.fireworks.name,
        line: left.isEmpty ? texts.widgetOccasionNone : '',
        rows: [
          for (final one in left.take(4))
            WidgetRow(
              name: one.name,
              icon: occasionIcon(one.kind).name,
              detail: dateWithWeekday(context, one.start),
              end: switch (one.budget) {
                final budget? => format(budget),
                null => texts.widgetPlan,
              },
              isWish: one.budget == null,
              about: one.id,
            ),
        ],
      );
    },
  );

  // Not named like the rule that it puts into words.
  CardDays whereItWent_() {
    final month = facts.month!;
    final spent = whereItWent(month.summary(_today));
    return _until(
      WidgetCard(
        title: texts.widgetWhereIn(shortMonthName(context, facts.period)),
        icon: AppIcon.bars.name,
        line: spent.isEmpty ? texts.spendingNone : '',
        counts: true,
        rows: [
          for (final one in spent)
            if (month.categories[one.categoryId]?.look case final look)
              WidgetRow(
                name: categoryName(
                  texts,
                  name: look?.name,
                  builtIn: look?.builtIn,
                ),
                icon: categoryIcon(
                  icon: look?.icon,
                  builtIn: look?.builtIn,
                ).name,
                end: format(one.spent),
                bar: one.width,
              ),
        ],
      ),
    );
  }

  CardDays split() {
    final balances = [for (final person in facts.people) person.balance];
    final index = personToShow(balances);
    if (index == null) {
      return _until(
        WidgetCard(
          title: texts.widgetSplit,
          icon: AppIcon.split.name,
          line: texts.widgetSplitNone,
        ),
        _farthest,
      );
    }
    final PersonView(:person, :balance, :version) = facts.people[index];
    final others = balances.where((balance) => balance != 0).length - 1;
    final isOwed = balance > 0;
    return eachDay(
      from: _today,
      until: _farthest,
      answer: (day) => WidgetCard(
        title: person.name,
        icon: AppIcon.split.name,
        big: format(balance.abs()),
        line: isOwed ? texts.debtToGetBack : texts.debtToPayBack,
        foot: others > 0 ? texts.reminderMore(others) : '',
        about: person.id,
        tap: WidgetTick(
          // The version as well: a restore empties what was ticked off, and what
          // was saved with an earlier one can still be there.
          id: _tickId(facts, 'settled:${person.id}:$balance:$version'),
          kind: isOwed ? TickKind.gotBack : TickKind.paidBack,
          about: person.id,
          amount: balance.abs(),
          label: isOwed ? texts.widgetGotIt : texts.debtPaidBack,
          asks: isOwed ? texts.widgetGotAsk : texts.widgetGaveAsk,
          isInApp: isMoveAsked(facts.month!, day, settling(balance)!.kind),
        ),
      ),
    );
  }

  CardDays loan() {
    final view = facts.loan;
    if (view == null) {
      return _until(
        WidgetCard(
          title: texts.widgetLoan,
          icon: AppIcon.bank.name,
          line: texts.widgetLoanNone,
        ),
        _farthest,
      );
    }
    final isPaidOff = view.balance == 0 || view.isLittleLeft;
    final emi = facts.bill?.item;
    return eachDay(
      from: _today,
      until: _farthest,
      answer: (day) {
        final schedule = isPaidOff ? null : view.schedule(day);
        return WidgetCard(
          title: view.loan.name,
          icon: AppIcon.bank.name,
          big: format(view.balance),
          line: switch (schedule) {
            null => texts.loanNothingLeft,
            // Without an end there is no number of them.
            final schedule when schedule.hasEnd => texts.loanEmisLeft(
              schedule.months.length,
            ),
            _ => '',
          },
          bar: loanPart(balance: view.balance, original: view.loan.original),
          foot: schedule == null
              ? ''
              : texts.widgetLoanNext(shortDate(context, view.nextPayment(day))),
          about: view.loan.id,
          waitsFor: emi != null && emi.seriesId == view.bill?.seriesId
              ? _billTick(emi.id)
              : null,
        );
      },
    );
  }

  CardDays slim() => [
    for (final day in facts.left)
      (
        day: day.day,
        answer: WidgetCard(
          title: day.isOver ? texts.overPlan : texts.leftToSpend,
          icon: AppIcon.wallet.name,
          big: format(day.left.abs()),
          isOver: day.isOver,
          counts: true,
        ),
      ),
  ];
}

/// How amounts are written that are made up, and so never hidden.
final sampleFormatProvider = Provider<MoneyFormat>(
  (ref) => MoneyFormat(
    ref.watch(moneyFormatProvider).currency,
    ref.watch(deviceLocaleProvider),
  ),
);

/// The name of each widget, and what it is for.
({String name, String about}) widgetNames(
  Texts texts,
  WidgetKind kind,
) => switch (kind) {
  WidgetKind.today => (name: texts.today, about: texts.widgetTodayAbout),
  WidgetKind.bill => (name: texts.widgetBill, about: texts.widgetBillAbout),
  WidgetKind.quickAdd => (
    name: texts.widgetQuick,
    about: texts.widgetQuickAbout,
  ),
  WidgetKind.goals => (name: texts.goalsTitle, about: texts.widgetGoalsAbout),
  WidgetKind.occasion => (
    name: texts.widgetOccasion,
    about: texts.widgetOccasionAbout,
  ),
  WidgetKind.week => (name: texts.widgetWeek, about: texts.widgetWeekAbout),
  WidgetKind.festivals => (
    name: texts.widgetFestivals,
    about: texts.widgetFestivalsAbout,
  ),
  WidgetKind.whereItWent => (
    name: texts.widgetWhere,
    about: texts.widgetWhereAbout,
  ),
  WidgetKind.split => (name: texts.widgetSplit, about: texts.widgetSplitAbout),
  WidgetKind.loan => (name: texts.widgetLoan, about: texts.widgetLoanAbout),
  WidgetKind.slim => (name: texts.widgetSlim, about: texts.widgetSlimAbout),
};

/// The words that the widgets need while they may show nothing else. The names
/// are those in `AppWords` on Android.
Map<String, String> cardWords(Texts texts) => {
  for (final kind in WidgetKind.values)
    'title.${kind.name}': kind == WidgetKind.slim
        ? texts.leftToSpend
        : widgetNames(texts, kind).name,
  'tapToSee': texts.widgetTapToSee,
  'yes': texts.updatesYes,
  'no': texts.updatesNo,
  'waits': texts.widgetWaits,
  'uncounted': texts.widgetUncounted,
  'other': texts.categoryOther,
  'list': texts.tabActivity,
};
