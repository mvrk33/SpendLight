import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/bill_habits.dart';
import '../../domain/bill_rhythm.dart';
import '../../domain/calendar.dart';
import '../../domain/copy_plan.dart';
import '../../domain/family.dart';
import '../../domain/debts.dart';
import '../../domain/event_link.dart';
import '../../domain/models.dart';
import '../../domain/month_range.dart';
import '../../domain/month_rules.dart';
import '../../domain/monthly_income.dart';
import '../../domain/note_key.dart';
import '../../domain/note_memory.dart';
import '../../domain/occasions.dart';
import '../../domain/quick_entry.dart';
import '../../domain/reminder_plan.dart';
import '../../domain/spending_history.dart';
import '../../domain/what_it_leaves.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';
import '../db/tables.dart' show nowMillis;
import 'debt_store.dart';
import 'goal_store.dart';
import 'member_store.dart';
import 'occasion_store.dart';
import 'settings_store.dart';

/// A bill from the first run. It comes [every] so many months.
typedef SetupBill = ({
  String name,
  String categoryId,
  int planned,
  int? dueDay,
  int every,
});

/// Everything saved for one month.
final class MonthData {
  MonthData({
    required this.period,
    required this.salary,
    required this.salaryState,
    required this.fixed,
    required this.entries,
    required this.categories,
    this.salaryIsForThisMonthOnly = false,
    this.isSetUp = false,
    this.carryIn = 0,
    this.carryDecidedOn,
    this.previous,
    this.monthBefore,
    this.ahead = const [],
    this.copySources = const [],
    this.salaryReceivedAt,
    this.check,
    this.nextCheck,
    this.cameBack = const {},
    this.goalMoves = const [],
    this.debtMoves = const [],
    this.goalAmount,
    this.limits = const {},
    this.rhythms = const {},
    this.billMembers = const {},
    this.hasBillsToCopy = true,
  });

  final Period period;

  /// Null when no salary was ever set for this month.
  final int? salary;
  final SalaryState salaryState;
  final bool salaryIsForThisMonthOnly;

  /// Ordered by due date, then by when they were added.
  final List<FixedItemRow> fixed;

  /// Newest first.
  final List<EntryRow> entries;

  /// Every category by ID, including archived ones that old entries use.
  final Map<String, CategoryRow> categories;

  final bool isSetUp;
  final int carryIn;
  final int? carryDecidedOn;

  /// The month before, when anything was saved in it.
  final MonthData? previous;

  /// The same month, also when nothing was saved in it but a salary or a balance
  /// check.
  final MonthData? monthBefore;

  /// Bills and salaries of later months that were settled before those began.
  final List<EarlyMoney> ahead;

  /// Earlier months with fixed expenses to copy, latest first.
  final List<Period> copySources;

  final int? salaryReceivedAt;

  /// Money set aside or taken out in this month, newest first.
  final List<GoalMoveRow> goalMoves;

  /// Money lent or borrowed, or its return, newest first. Only what counts in
  /// this month.
  final List<DebtMoveRow> debtMoves;

  /// The monthly amount for goals. Null until one was chosen.
  final int? goalAmount;

  /// Limits that apply in this month, by `need`, `want` or category ID.
  final Map<String, int> limits;

  /// How often a bill comes that has a rhythm of its own, by its series.
  /// Ordinary monthly bills are not here.
  final Map<String, BillRhythm> rhythms;

  /// Whom a bill is for, by its series. Those for everyone are not here.
  final Map<String, String> billMembers;

  /// Whether the latest of [copySources] has bills that come every month, or any
  /// other bill is due now. A yearly bill that is not due is not missing.
  final bool hasBillsToCopy;

  /// [fixed] as it stands on a page: all payments of a weekly bill together, in
  /// the place of the first one.
  late final List<MonthBill> bills = _together();

  List<MonthBill> _together() {
    final all = <MonthBill>[];
    final several = <String, MonthBill>{};
    for (final item in fixed) {
      if (several[item.seriesId] case final bill?) {
        bill.payments.add(item);
        continue;
      }
      final rhythm = rhythms[item.seriesId];
      final bill = MonthBill([item], rhythm);
      all.add(bill);
      if (rhythm != null) several[item.seriesId] = bill;
    }
    return all;
  }

  /// The latest balance check in this month.
  final BalanceCheckRow? check;

  /// The latest balance check in the month after. Bills and salary of this
  /// month that were still open then change what it means.
  final BalanceCheckRow? nextCheck;

  /// Money that came back for this month's expenses, whenever it came, by the
  /// ID of the expense.
  final Map<String, int> cameBack;

  Bucket? _bucketOf(String? categoryId) {
    final category = categories[categoryId];
    return category == null || unsortedCategories.contains(category.builtIn)
        ? null
        : category.bucket;
  }

  /// Whether to offer a balance check: a week without anything being logged,
  /// or a start in the middle of the month.
  bool offersCheck(Day today, {Day? declinedOn}) {
    if (salary == null || needsSetup || !period.contains(today)) return false;
    if (declinedOn != null && today.daysSince(declinedOn) < 7) return false;
    var last = check?.day ?? period.start;
    for (final (day, at) in [
      for (final entry in entries) (entry.day, entry.createdAt),
      // Somebody who writes down what was lent does not forget the rest.
      for (final move in debtMoves) (move.day, move.createdAt),
    ]) {
      for (final logged in [
        day,
        Day.of(DateTime.fromMillisecondsSinceEpoch(at)),
      ]) {
        if (logged > last && logged <= today) last = logged;
      }
    }
    return today.daysSince(last) >= 7;
  }

  /// The expenses that are the user's own share of a bill.
  late final Set<String> splitIds = {
    for (final move in debtMoves) ?move.entryId,
  };

  bool get isEmpty => salary == null && fixed.isEmpty && entries.isEmpty;

  /// Until this month's fixed expenses are known, "left to spend" would look
  /// far too good, so screens ask for them first.
  bool get needsSetup =>
      !isSetUp && fixed.isEmpty && copySources.isNotEmpty && hasBillsToCopy;

  /// What the finished month before has left over, or is short. Null while
  /// there is nothing to decide.
  int? undecidedCarry(Day today) {
    final before = previous;
    if (before == null ||
        before.salary == null ||
        before.needsSetup ||
        before.period.end > today) {
      return null;
    }
    final left = before._left;
    final decidedOn = carryDecidedOn;
    if (decidedOn == null) return left == 0 ? null : left;
    return left == decidedOn ? null : left;
  }

  /// What the month has left. Kept, because the month after asks for it time and
  /// again, and a long row of months would be added up over and over.
  late final int _left = summary(period.start).left;

  /// With [adding], [carryIn], [setAside] and [trying], shows what the month
  /// would look like before anything is saved. [without] leaves out the expense
  /// with that ID and what others owe for it, for when it is being changed.
  /// [lending] is what others would owe for [trying], below zero when one of
  /// them paid.
  MonthSummary summary(
    Day today, {
    List<FixedItem> adding = const [],
    int? carryIn,
    int setAside = 0,
    Entry? trying,
    int lending = 0,
    String? without,
    List<MonthlyIncome> incomes = const [],
  }) => MonthSummary.of(
    input(
      adding: adding,
      carryIn: carryIn,
      setAside: setAside,
      trying: trying,
      lending: lending,
      without: without,
      incomes: incomes,
    ),
    today: today,
  );

  /// What an expense that is still being typed would leave, or null when
  /// nothing should be said. [at] is the time now, in UTC milliseconds.
  WhatItLeaves? whatItLeaves({
    required int amount,
    required Day day,
    required Day today,
    required int at,
    int fromGoal = 0,
    int lending = 0,
    String? categoryId,
  }) {
    if (amount <= 0 || needsSetup) return null;
    // Only a part of a card bill is saved, and the app asks how much later.
    if (categories[categoryId]?.builtIn == 'cardBill') return null;
    final expense = Entry(
      id: '',
      kind: EntryKind.expense,
      amount: amount,
      day: day,
      fromGoal: fromGoal,
      categoryId: categoryId,
      bucket: _bucketOf(categoryId),
      recordedAt: at,
    );
    return WhatItLeaves.of(
      before: input(),
      after: input(trying: expense, lending: lending),
      expense: expense,
      today: today,
    );
  }

  List<FixedItem> _fixedItems(Set<String> alsoPaid) => [
    for (final item in fixed)
      FixedItem(
        id: item.id,
        name: item.name,
        planned: item.planned,
        actual: item.actual,
        status: alsoPaid.contains(item.id) ? FixedStatus.paid : item.status,
        paidAt: item.paidAt,
        fromGoal: item.fromGoal,
        categoryId: item.categoryId,
        bucket: _bucketOf(item.categoryId),
        dueDate: item.dueDate,
        seriesId: item.seriesId,
        memberId: billMembers[item.seriesId],
      ),
  ];

  MonthInput input({
    List<FixedItem> adding = const [],
    int? carryIn,
    int setAside = 0,
    Set<String> alsoPaid = const {},
    bool salaryArrived = false,
    Entry? trying,
    int lending = 0,
    String? without,
    List<MonthlyIncome> incomes = const [],
  }) => MonthInput(
    period: period,
    salary: salary,
    salaryState: salaryArrived ? SalaryState.received : salaryState,
    salaryReceivedAt: salaryReceivedAt,
    carryIn: carryIn ?? this.carryIn,
    previous: switch (previous) {
      final before? => PreviousMonth(
        fixed: before._fixedItems(alsoPaid),
        salary: before.salary ?? 0,
        salaryReceivedAt: before.salaryState == SalaryState.received
            ? before.salaryReceivedAt ?? 0
            : 0,
        isInCarry: this.carryIn != 0 && carryDecidedOn == before._left,
      ),
      null => null,
    },
    ahead: ahead,
    check: switch (check) {
      final row? => BalanceCheck(
        inHand: row.inHand,
        day: row.day,
        at: row.checkedAt,
      ),
      null => null,
    },
    fixed: [...adding, ..._fixedItems(alsoPaid)],
    entries: [
      ?trying,
      for (final income in incomes)
        Entry(
          id: '',
          kind: EntryKind.income,
          amount: income.amount,
          day: income.dayIn(period),
          recordedAt: 0,
        ),
      for (final entry in entries)
        if (entry.id != without)
          Entry(
            id: entry.id,
            kind: entry.kind,
            amount: entry.amount,
            day: entry.day,
            categoryId: entry.categoryId,
            bucket: _bucketOf(entry.categoryId),
            fromGoal: entry.fromGoal,
            recordedAt: entry.createdAt,
            memberId: entry.memberId,
          ),
    ],
    goalMoves: [
      if (setAside > 0) GoalMove(kind: GoalMoveKind.setAside, amount: setAside),
      for (final move in goalMoves)
        GoalMove(
          kind: move.kind,
          amount: move.amount,
          day: move.day,
          recordedAt: move.createdAt,
        ),
    ],
    debtMoves: [
      if (trying != null && lending != 0)
        DebtMove(
          kind: lending > 0 ? DebtMoveKind.lent : DebtMoveKind.borrowed,
          amount: lending.abs(),
          day: trying.day,
          recordedAt: trying.recordedAt,
        ),
      for (final move in debtMoves)
        if (without == null || move.entryId != without)
          DebtMove(
            kind: move.kind,
            amount: move.amount,
            day: move.day,
            recordedAt: move.createdAt,
          ),
    ],
  );
}

extension on FixedItemRow {
  /// See [FixedItem.charge].
  int get charge => FixedItem(
    id: id,
    name: name,
    planned: planned,
    actual: actual,
    status: status,
    fromGoal: fromGoal,
  ).charge;
}

extension SeriesRhythm on FixedSeriesRow {
  BillRhythm get rhythm => BillRhythm(
    repeat,
    every,
    firstDue,
    dueDay: dueDay,
    isOnce: firstDue != null && firstDue == lastDay,
  );
}

/// A bill with its payments in one month: mostly one, and four or five of a
/// weekly bill.
final class MonthBill {
  MonthBill(this.payments, this.rhythm);

  /// By due date.
  final List<FixedItemRow> payments;

  /// Null for an ordinary monthly bill.
  final BillRhythm? rhythm;

  FixedItemRow get first => payments.first;

  bool get isSeveral => payments.length > 1;

  /// What to pay next.
  FixedItemRow? get next =>
      payments.where((item) => item.status == FixedStatus.open).firstOrNull;

  /// Those that were not skipped.
  Iterable<FixedItemRow> get counted =>
      payments.where((item) => item.status != FixedStatus.skipped);

  int get paid =>
      payments.where((item) => item.status == FixedStatus.paid).length;

  /// What all of them make in this month.
  int get total =>
      counted.fold(0, (sum, item) => sum + (item.actual ?? item.planned));
}

/// Everything the Insights screen looks at.
final class InsightsData {
  const InsightsData({
    required this.months,
    required this.before,
    required this.oldest,
    required this.firstLogged,
  });

  /// Oldest first. The last one is the month being shown.
  final List<MonthData> months;

  /// The month before all of them.
  final MonthData before;

  /// The first month with anything in it. Null when nothing was ever saved.
  final Period? oldest;

  /// The day of the first expense ever logged.
  final Day? firstLogged;
}

/// The months before one, for [MonthRange].
final class EarlierMonths {
  const EarlierMonths({required this.months, required this.firstLogged});

  /// Oldest first. Months without anything saved are here too.
  final List<MonthData> months;

  /// The day of the first expense ever logged.
  final Day? firstLogged;
}

/// What reminders are planned from.
final class ReminderInput {
  const ReminderInput({
    required this.saved,
    required this.settled,
    required this.before,
    required this.months,
    required this.calendar,
  });

  /// Every open bill, in any month.
  final List<ReminderBill> saved;

  /// From today on, those that were paid or skipped already, in any month.
  final List<ReminderBill> settled;

  /// The latest earlier month with bills.
  final ReminderMonth? before;

  /// This month and the next two.
  final List<ReminderMonth> months;
  final MonthCalendar calendar;

  /// The next open payments of each bill, however far away they are.
  List<LinkDate> next(Day today) {
    final expected = expectedBills(
      before: before,
      months: months,
      calendar: calendar,
    );
    final settled = <String, Set<Day>>{};
    for (final bill in this.settled) {
      (settled[bill.seriesId] ??= {}).add(bill.dueDate!);
    }
    return nextBills(
      bills: [...saved, ...expected.bills],
      sources: expected.sources,
      settled: settled,
      today: today,
      end: months.last.period.end,
    );
  }

  List<PlannedReminder> plan(ReminderSettings settings, Day today) {
    final expected = expectedBills(
      before: before,
      months: months,
      calendar: calendar,
    );
    return planReminders(
      bills: [...saved, ...expected.bills],
      toSetUp: expected.toSetUp,
      settings: settings,
      today: today,
      end: months.last.period.end,
    );
  }
}

/// What [LedgerStore.undoStart] needs to take a new month back.
final class MonthStart {
  const MonthStart._(
    this._before,
    this._batchId,
    this.added,
    this._setCarry,
    this._goalMoves,
    this._dropped,
  );

  final List<String> _goalMoves;

  /// What was kept of bills in this month until they had payments.
  final List<FixedItemRow> _dropped;

  final MonthRow _before;
  final String _batchId;

  /// Whether this start also decided about the leftover.
  final bool _setCarry;

  /// How many fixed expenses were added.
  final int added;
}

/// More money would have come back than was spent.
final class MoreCameBackException implements Exception {
  const MoreCameBackException();
}

/// The bill pays a loan, and an EMI comes every month.
final class BillPaysLoanException implements Exception {
  const BillPaysLoanException();
}

/// What [LedgerStore.undoMove] needs.
final class CategoryMove {
  const CategoryMove._(this._to, this._before);

  final String _to;

  /// The old category of every expense that was moved.
  final Map<String, String?> _before;

  /// How many expenses were moved. Money that came back is not counted.
  int get moved => _before.length;
}

/// What [LedgerStore.undoBalance] needs.
final class BalanceUndo {
  const BalanceUndo._(this._id, this._paid, this._month);

  final String _id;
  final Set<String> _paid;
  final MonthRow? _month;
}

/// What [LedgerStore.undoMoveToFixed] needs.
final class FixedMove {
  const FixedMove._(this._entryId, this.itemId);

  final String _entryId;

  /// The new fixed expense.
  final String itemId;
}

/// What [LedgerStore.undoEndBill] needs.
final class BillEnd {
  const BillEnd._(
    this._seriesId,
    this._before,
    this._lastDay,
    this._removed, [
    this._added = const [],
  ]);

  final String _seriesId;
  final Day? _before;
  final Day _lastDay;

  /// Open payments that went with it.
  final List<String> _removed;

  /// Payments that came because it ends later than before.
  final List<String> _added;
}

/// What [LedgerStore.undoPayWithEntry] needs.
final class PaidWithEntry {
  const PaidWithEntry._(this._billId, this._entries);

  final String _billId;
  final List<String> _entries;
}

enum StartDayProblem { alreadyChanging, laterMonthInUse, laterDaysInUse }

/// The effect of starting months on another day.
sealed class StartDayChange {
  const StartDayChange();
}

final class StartDayBlocked extends StartDayChange {
  const StartDayBlocked(this.problem, {this.from});

  final StartDayProblem problem;

  /// The day from which it is possible again, when that is known.
  final Day? from;
}

final class StartDayAllowed extends StartDayChange {
  const StartDayAllowed._(
    this._calendar,
    this._now,
    this.month,
    this.extra,
    this._dropped,
    this._moved,
  );

  final MonthCalendar _calendar;
  final Period _now;

  /// The month in progress, with its new end.
  final Period month;

  /// Bills that fall once more in the longer month.
  final List<ExtraPayment> extra;
  final List<FixedItemRow> _dropped;

  /// Open payments that are due on another day of the same calendar month, by
  /// their ID.
  final Map<String, Day> _moved;
}

final class ExtraPayment {
  const ExtraPayment._({
    required this.name,
    required this.amount,
    required this.date,
    required this._seriesId,
    required this._categoryId,
    required this._occurrence,
  });

  final String _seriesId;
  final String _categoryId;
  final int _occurrence;
  final String name;
  final int amount;
  final Day date;
}

/// Reads and changes months. Every change is one transaction.
class LedgerStore {
  LedgerStore(this._db);

  static const _uuid = Uuid();

  final AppDatabase _db;

  Stream<MonthData> watchMonth(Period period, MonthCalendar calendar) =>
      _reload([
        _db.budgetMonths,
        _db.salaryRates,
        _db.fixedItems,
        _db.fixedSeries,
        _db.entries,
        _db.categories,
        _db.balanceChecks,
        _db.goalMoves,
        _db.debtMoves,
        _db.goalAmounts,
        _db.limits,
      ], () => _loadMonth(period, calendar));

  /// One look at a month, without watching it.
  Future<MonthData> month(Period period, MonthCalendar calendar) =>
      _loadMonth(period, calendar);

  Stream<List<CategoryRow>> watchCategories() =>
      (_db.select(_db.categories)
            ..where((c) => c.deletedAt.isNull() & c.archivedAt.isNull())
            ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
          .watch();

  /// Once an amount exists the currency is locked, because changing it would
  /// only relabel the numbers.
  Stream<bool> watchHasAmounts() => _hasAmounts().watchSingle();

  /// What was spent on the day [on] with expenses that were added after [since],
  /// in UTC milliseconds, less what came back for them. For a limit just for
  /// now, which has nothing to do with what is left.
  Stream<int> watchSpentSince(int since, {required Day on}) => _db
      .customSelect(
        'SELECT coalesce(sum(e.amount - coalesce((SELECT sum(b.amount) '
        'FROM entries b WHERE b.refers_to = e.id '
        'AND b.deleted_at IS NULL), 0)), 0) AS total FROM entries e '
        "WHERE e.kind = 'expense' AND e.deleted_at IS NULL "
        'AND e.created_at >= ? AND e.day = ?',
        variables: [Variable(since), Variable('$on')],
        readsFrom: {_db.entries},
      )
      .watchSingle()
      .map((row) => row.read<int>('total'));

  Future<bool> hasAmounts() => _hasAmounts().getSingle();

  Selectable<bool> _hasAmounts() => _db
      .customSelect(
        'SELECT EXISTS(SELECT 1 FROM salary_rates '
        'WHERE deleted_at IS NULL AND amount > 0) '
        'OR EXISTS(SELECT 1 FROM budget_months '
        'WHERE salary_override > 0 OR carry_in <> 0) '
        'OR EXISTS(SELECT 1 FROM fixed_items '
        'WHERE deleted_at IS NULL AND (planned > 0 OR actual > 0)) '
        'OR EXISTS(SELECT 1 FROM entries WHERE deleted_at IS NULL) '
        'OR EXISTS(SELECT 1 FROM goals WHERE deleted_at IS NULL) '
        'OR EXISTS(SELECT 1 FROM goal_amounts '
        'WHERE deleted_at IS NULL AND amount > 0) '
        'OR EXISTS(SELECT 1 FROM limits '
        'WHERE deleted_at IS NULL AND amount > 0) '
        'OR EXISTS(SELECT 1 FROM loans WHERE deleted_at IS NULL) '
        'OR EXISTS(SELECT 1 FROM debt_moves WHERE deleted_at IS NULL) '
        'OR EXISTS(SELECT 1 FROM occasions '
        'WHERE deleted_at IS NULL AND budget > 0) '
        'OR EXISTS(SELECT 1 FROM occasion_items '
        'WHERE deleted_at IS NULL AND planned > 0) AS found',
        readsFrom: {
          _db.salaryRates,
          _db.budgetMonths,
          _db.fixedItems,
          _db.entries,
          _db.goals,
          _db.goalAmounts,
          _db.limits,
          _db.loans,
          _db.debtMoves,
          _db.occasions,
          _db.occasionItems,
        },
      )
      .map((row) => row.read<int>('found') == 1);

  Future<MonthData> _loadMonth(Period period, MonthCalendar calendar) => _db
      .transaction(() async => (await _loadMonths(period, 1, calendar)).single);

  /// Loads [count] months that end with [last], oldest first, in the same few
  /// queries however many there are.
  ///
  /// Every month knows the one before it. What a balance check means depends on
  /// that month, so the month before a checked one is loaded as well. Otherwise
  /// a month would come to another amount when seen from the next. Of such an
  /// older month only the bills and the salary count. Its entries are left out
  /// unless they can matter, or years of them would be read for one month.
  Future<List<MonthData>> _loadMonths(
    Period last,
    int count,
    MonthCalendar calendar,
  ) async {
    final checks = <String, BalanceCheckRow>{
      for (final check
          in await (_db.select(_db.balanceChecks)
                ..where((c) => c.deletedAt.isNull())
                ..orderBy([(c) => OrderingTerm.asc(c.checkedAt)]))
              .get())
        // The latest one of each month stays.
        check.monthId: check,
    };
    final periods = [last];
    void addOlder() => periods.insert(0, calendar.before(periods.first));
    while (periods.length < count + 1) {
      addOlder();
    }
    final months = {
      for (final month in await _db.select(_db.budgetMonths).get())
        month.id: month,
    };
    final withEntries = [for (final period in periods) period.id];
    while (true) {
      final check = checks[periods.first.id];
      if (check == null) break;
      final month = months[periods.first.id];
      addOlder();
      final before = months[periods.first.id];
      // Only then does it matter what the older month had left.
      if (month == null ||
          month.carryIn == 0 ||
          before?.salaryState != SalaryState.received ||
          (before?.salaryReceivedAt ?? 0) <= check.checkedAt) {
        break;
      }
      withEntries.add(periods.first.id);
    }
    final ids = [for (final period in periods) period.id];

    final rates =
        await (_db.select(_db.salaryRates)
              ..where((r) => r.deletedAt.isNull())
              ..orderBy([(r) => OrderingTerm.asc(r.fromMonth)]))
            .get();
    final fixed = <String, List<FixedItemRow>>{};
    for (final item
        in await (_db.select(_db.fixedItems)
              ..where((i) => i.monthId.isIn(ids) & _isPayment(i))
              ..orderBy([
                (i) =>
                    OrderingTerm(expression: i.dueDate, nulls: NullsOrder.last),
                (i) => OrderingTerm.asc(i.createdAt),
                // Copies share one time, so keep the order they were added in.
                (i) => OrderingTerm.asc(i.rowId),
              ]))
            .get()) {
      (fixed[item.monthId] ??= []).add(item);
    }
    final entries = <String, List<EntryRow>>{};
    for (final entry
        in await (_db.select(_db.entries)
              ..where((e) => e.monthId.isIn(withEntries) & e.deletedAt.isNull())
              ..orderBy([
                (e) => OrderingTerm.desc(e.day),
                (e) => OrderingTerm.desc(e.createdAt),
                (e) => OrderingTerm.desc(e.rowId),
              ]))
            .get()) {
      (entries[entry.monthId] ??= []).add(entry);
    }
    final goalMoves = <String, List<GoalMoveRow>>{};
    for (final move
        in await (_db.select(_db.goalMoves)
              ..where((m) => m.monthId.isIn(ids) & m.deletedAt.isNull())
              ..orderBy([
                (m) => OrderingTerm.desc(m.day),
                (m) => OrderingTerm.desc(m.rowId),
              ]))
            .get()) {
      (goalMoves[move.monthId] ??= []).add(move);
    }
    final debtMoves = <String, List<DebtMoveRow>>{};
    for (final move
        in await (_db.select(_db.debtMoves)
              ..where(
                (m) =>
                    m.monthId.isIn(ids) &
                    m.countsInMonth &
                    m.deletedAt.isNull(),
              )
              ..orderBy([
                (m) => OrderingTerm.desc(m.day),
                (m) => OrderingTerm.desc(m.rowId),
              ]))
            .get()) {
      (debtMoves[move.monthId] ??= []).add(move);
    }
    final goalAmounts =
        await (_db.select(_db.goalAmounts)
              ..where((a) => a.deletedAt.isNull())
              ..orderBy([(a) => OrderingTerm.asc(a.fromMonth)]))
            .get();
    final limitRows =
        await (_db.select(_db.limits)
              ..where((l) => l.deletedAt.isNull())
              ..orderBy([(l) => OrderingTerm.asc(l.fromMonth)]))
            .get();
    final categories = {
      for (final category in await _db.select(_db.categories).get())
        category.id: category,
    };
    final withBills = await _monthsWithBills(before: last.id);
    final known = await billsWithRhythm();
    final rhythms = {for (final bill in known) bill.seriesId: bill.rhythm};
    final billMembers = {
      for (final row in await (_db.select(
        _db.fixedSeries,
      )..where((s) => s.memberId.isNotNull())).get())
        row.id: row.memberId!,
    };
    int? salaryOf(String id) =>
        months[id]?.salaryOverride ??
        rates.where((r) => r.fromMonth.compareTo(id) <= 0).lastOrNull?.amount;
    final early = [
      ...await _earlyBills(after: ids.first),
      for (final month in months.values)
        if (month.salaryReceivedAt case final at?
            when month.salaryState == SalaryState.received &&
                at < _latestStart(month.startDay))
          (
            monthId: month.id,
            money: EarlyMoney(charge: -(salaryOf(month.id) ?? 0), at: at),
          ),
    ];
    final cameBack = {
      for (final row
          in await _db
              .customSelect(
                'SELECT b.refers_to AS id, sum(b.amount) AS total '
                'FROM entries b JOIN entries e ON e.id = b.refers_to '
                'WHERE e.month_id = ?1 AND b.deleted_at IS NULL '
                'GROUP BY b.refers_to',
                variables: [Variable(last.id)],
              )
              .get())
        row.read<String>('id'): row.read<int>('total'),
    };

    final loaded = <MonthData>[];
    for (final period in periods) {
      final id = period.id;
      final month = months[id];
      bool applies(String from) => from.compareTo(id) <= 0;
      final before = loaded.lastOrNull;
      final days = month == null
          ? period
          : Period(month.startDay, month.endDay);
      final limits = <String, int>{};
      for (final limit in limitRows) {
        if (!applies(limit.fromMonth)) continue;
        final amount = limit.amount;
        amount == null
            ? limits.remove(limit.subject)
            : limits[limit.subject] = amount;
      }
      final sources = [
        for (final source in withBills)
          if (source.period.id.compareTo(id) < 0) source,
      ];
      loaded.add(
        MonthData(
          period: days,
          salaryIsForThisMonthOnly: month?.salaryOverride != null,
          salaryReceivedAt: month?.salaryReceivedAt,
          check: checks[id],
          nextCheck: checks[calendar.after(period).id],
          cameBack: period == last ? cameBack : const {},
          goalMoves: goalMoves[id] ?? const [],
          debtMoves: debtMoves[id] ?? const [],
          goalAmount: goalAmounts
              .where((a) => applies(a.fromMonth))
              .lastOrNull
              ?.amount,
          limits: limits,
          isSetUp: month?.isSetUp ?? false,
          carryIn: month?.carryIn ?? 0,
          carryDecidedOn: month?.carryDecidedOn,
          // A month nobody used has nothing left over worth asking about.
          previous:
              before != null &&
                  (before.fixed.isNotEmpty ||
                      before.entries.isNotEmpty ||
                      before.goalMoves.isNotEmpty ||
                      before.debtMoves.isNotEmpty ||
                      before.carryIn != 0 ||
                      month?.carryDecidedOn != null)
              ? before
              : null,
          monthBefore: before,
          ahead: [
            for (final (:monthId, :money) in early)
              if (monthId.compareTo(id) > 0) money,
          ],
          copySources: [for (final source in sources) source.period],
          rhythms: rhythms,
          billMembers: billMembers,
          hasBillsToCopy:
              (sources.firstOrNull?.hasMonthly ?? false) ||
              known.any(
                (bill) => paymentsIn(
                  days,
                  calendar: calendar,
                  rhythm: bill.rhythm,
                  lastDay: bill.lastDay,
                ).isNotEmpty,
              ),
          salary: salaryOf(id),
          salaryState: month?.salaryState ?? SalaryState.expected,
          fixed: fixed[id] ?? const [],
          entries: entries[id] ?? const [],
          categories: categories,
        ),
      );
    }
    return loaded.sublist(loaded.length - count);
  }

  /// By when a month that begins on [start] has begun in every time zone.
  static int _latestStart(Day start) =>
      start.addDays(1).toDateTime().millisecondsSinceEpoch;

  /// Bills of the months after one that were paid before their month began. Of
  /// a long history these are only a few.
  Future<List<({String monthId, EarlyMoney money})>> _earlyBills({
    required String after,
  }) => _db
      .customSelect(
        'SELECT i.* FROM fixed_items i '
        'JOIN budget_months m ON m.id = i.month_id '
        "WHERE i.month_id > ?1 AND i.status = 'paid' "
        'AND i.occurrence > $_kept AND i.deleted_at IS NULL '
        // As in [_latestStart].
        "AND i.paid_at < (strftime('%s', m.start_day) + 86400) * 1000",
        variables: [Variable(after)],
      )
      .asyncMap((row) async {
        final item = await _db.fixedItems.mapFromRow(row);
        return (
          monthId: item.monthId,
          money: EarlyMoney(charge: item.charge, at: item.paidAt!),
        );
      })
      .get();

  /// The six months that end with [last] and the one before them, to compare
  /// with.
  Stream<InsightsData> watchInsights(Period last, MonthCalendar calendar) =>
      _reload(
        [
          _db.budgetMonths,
          _db.salaryRates,
          _db.fixedItems,
          _db.fixedSeries,
          _db.entries,
          _db.categories,
          _db.balanceChecks,
          _db.goalMoves,
          _db.debtMoves,
        ],
        () => _db.transaction(() async {
          final [before, ...months] = await _loadMonths(last, 7, calendar);
          return InsightsData(
            months: months,
            before: before,
            oldest: await oldest(calendar),
            firstLogged: await firstLogged(),
          );
        }),
      );

  /// [count] months that end with [last], oldest first, without watching them.
  Future<List<MonthData>> months(
    Period last,
    int count,
    MonthCalendar calendar,
  ) => _db.transaction(() => _loadMonths(last, count, calendar));

  /// The first month with anything in it. Null when nothing was ever saved.
  Future<Period?> oldest(MonthCalendar calendar) async {
    final first = await _db
        .customSelect(
          'SELECT m.start_day AS start FROM budget_months m WHERE '
          'EXISTS(SELECT 1 FROM entries x WHERE x.month_id = m.id '
          'AND x.deleted_at IS NULL) OR '
          'EXISTS(SELECT 1 FROM fixed_items x WHERE x.month_id = m.id '
          'AND x.occurrence > $_kept AND x.deleted_at IS NULL) OR '
          'EXISTS(SELECT 1 FROM goal_moves x WHERE x.month_id = m.id '
          'AND x.deleted_at IS NULL) OR '
          'EXISTS(SELECT 1 FROM debt_moves x WHERE x.month_id = m.id '
          'AND x.counts_in_month AND x.deleted_at IS NULL) OR '
          'EXISTS(SELECT 1 FROM balance_checks x WHERE x.month_id = m.id '
          'AND x.deleted_at IS NULL) ORDER BY m.id LIMIT 1',
        )
        .getSingleOrNull();
    return first == null
        ? null
        : calendar.containing(Day.parse(first.read<String>('start')));
  }

  /// The day of the first expense ever logged.
  Future<Day?> firstLogged() async {
    final logged = await _db
        .customSelect(
          'SELECT day FROM entries WHERE deleted_at IS NULL '
          "AND kind <> 'income' ORDER BY month_id, day LIMIT 1",
        )
        .getSingleOrNull();
    return logged == null ? null : Day.parse(logged.read<String>('day'));
  }

  /// The months before [now]. Reads them again only when something in an
  /// earlier month has changed, because this is open while expenses of this
  /// month are being saved.
  ///
  /// Only their amounts are kept up to date, not categories or limits.
  Stream<EarlierMonths> watchEarlier(Period now, MonthCalendar calendar) {
    EarlierMonths? kept;
    var keptState = '';
    return _reload(
      [
        _db.budgetMonths,
        _db.salaryRates,
        _db.fixedItems,
        _db.entries,
        _db.balanceChecks,
        _db.goalMoves,
        _db.debtMoves,
      ],
      () => _db.transaction(() async {
        final state = await _stateBefore(now);
        if (kept case final same? when state == keptState) return same;
        final months = await _loadMonths(
          calendar.before(now),
          MonthRange.lookBack,
          calendar,
        );
        keptState = state;
        return kept = EarlierMonths(
          months: months,
          firstLogged: await firstLogged(),
        );
      }),
    ).distinct(identical);
  }

  /// Differs after every change to a month before [now], and to what was settled
  /// for a later one before the last balance check of those. A sum rather than the
  /// latest time, which would miss changes after the clock was once ahead.
  ///
  /// The plus keeps the index out. This needs nearly every row anyway, and
  /// looking each one up through the index takes three times as long.
  Future<String> _stateBefore(Period now) async {
    final tables = [
      for (final (table, month) in [
        ('budget_months', 'id'),
        ('salary_rates', 'from_month'),
        ('fixed_items', 'month_id'),
        ('entries', 'month_id'),
        ('balance_checks', 'month_id'),
        ('goal_moves', 'month_id'),
        ('debt_moves', 'month_id'),
      ])
        "(SELECT count(*) || ' ' || count(deleted_at) || ' ' || "
            'coalesce(sum(updated_at), 0) FROM $table WHERE +$month < ?1)',
    ];
    const lastCheck =
        '(SELECT max(checked_at) FROM balance_checks '
        'WHERE month_id < ?1 AND deleted_at IS NULL)';
    for (final (table, month, moment) in [
      ('budget_months', 'id', 'salary_received_at'),
      ('fixed_items', 'month_id', 'paid_at'),
    ]) {
      tables.add(
        "(SELECT count(*) || ' ' || count(deleted_at) || ' ' || "
        'coalesce(sum(updated_at), 0) FROM $table '
        'WHERE $month >= ?1 AND $moment <= $lastCheck)',
      );
    }
    final row = await _db
        .customSelect(
          "SELECT ${tables.join(" || ',' || ")} AS state",
          variables: [Variable(now.id)],
        )
        .getSingle();
    return row.read<String>('state');
  }

  /// Saves everything from the first run at once, so that stopping halfway
  /// leaves an empty app rather than half a plan.
  Future<void> setUp({
    required String currency,
    required MonthCalendar calendar,
    required Day today,
    required int? salary,
    required List<SetupBill> bills,
    List<MonthlyIncome> incomes = const [],
  }) => _db.transaction(() async {
    final settings = SettingsStore(_db);
    final period = calendar.containing(today);
    await settings.setCurrency(currency);
    await settings.setCalendar(calendar);
    if (salary != null) {
      await setSalary(salary, period: period, onlyThisMonth: false);
    }
    for (final bill in bills) {
      await addFixed(
        period: period,
        calendar: calendar,
        name: bill.name,
        planned: bill.planned,
        categoryId: bill.categoryId,
        dueDay: bill.dueDay,
        rhythm: bill.every == 1
            ? null
            : BillRhythm(
                BillRepeat.month,
                bill.every,
                // The next time it falls due, or today.
                switch (bill.dueDay) {
                  final day? =>
                    calendar.dueDatesIn(period, day).firstOrNull ?? today,
                  null => today,
                },
                dueDay: bill.dueDay,
              ),
      );
    }
    for (final income in incomes) {
      await addEntry(
        kind: EntryKind.income,
        amount: income.amount,
        day: today,
        calendar: calendar,
        note: income.name,
      );
      await settings.setMonthlyIncome(income);
    }
    await settings.markSetUp();
  });

  // Salary

  Future<void> setSalary(
    int amount, {
    required Period period,
    required bool onlyThisMonth,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    if (!onlyThisMonth) {
      await _db
          .into(_db.salaryRates)
          .insertOnConflictUpdate(
            SalaryRatesCompanion.insert(
              fromMonth: period.id,
              amount: amount,
              updatedAt: Value(nowMillis()),
              deletedAt: const Value(null),
            ),
          );
    }
    await _writeMonth(
      period,
      BudgetMonthsCompanion(
        salaryOverride: Value(onlyThisMonth ? amount : null),
      ),
    );
  });

  /// A raise or a bonus that came after the balance check of [period]. The check
  /// has seen [before], so for this month the rest is income of its own.
  Future<void> raiseSalary(
    int amount, {
    required int before,
    required Period period,
    required Day day,
    required MonthCalendar calendar,
    required bool onlyThisMonth,
  }) => _db.transaction(() async {
    if (!onlyThisMonth) {
      await setSalary(amount, period: period, onlyThisMonth: false);
    }
    await setSalary(before, period: period, onlyThisMonth: true);
    await addEntry(
      kind: EntryKind.income,
      amount: amount - before,
      day: day,
      calendar: calendar,
    );
  });

  /// [receivedAt] is now unless it is known to have been earlier.
  Future<void> setSalaryState(
    SalaryState state, {
    required Period period,
    int? receivedAt,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    await _writeMonth(
      period,
      BudgetMonthsCompanion(
        salaryState: Value(state),
        salaryReceivedAt: Value(
          state == SalaryState.received ? receivedAt ?? nowMillis() : null,
        ),
      ),
    );
  });

  // Starting a month

  /// The bills of [from], and all that do not come every month, whichever month
  /// they were in last. An older month is copied with its own monthly bills, but
  /// of the others there is only what is known of them now.
  Future<List<CopySource>> copySources(Period from) async =>
      _copySources(from, await _latestWithRhythm());

  Future<List<CopySource>> _copySources(
    Period from,
    List<({CopySource source, String? paidIn})> withRhythm,
  ) async {
    final rows =
        await (_db.select(_db.fixedItems).join([
                innerJoin(
                  _db.fixedSeries,
                  _db.fixedSeries.id.equalsExp(_db.fixedItems.seriesId),
                ),
              ])
              ..where(
                _db.fixedItems.monthId.equals(from.id) &
                    _db.fixedSeries.firstDue.isNull() &
                    _isPayment(_db.fixedItems),
              )
              ..orderBy([
                OrderingTerm(
                  expression: _db.fixedItems.dueDate,
                  nulls: NullsOrder.last,
                ),
                OrderingTerm.asc(_db.fixedItems.createdAt),
                OrderingTerm.asc(_db.fixedItems.rowId),
              ]))
            .get();
    // There twice in a longer month, or because it came every week before. The
    // last one is how it goes on.
    final latest = {
      for (final row in rows)
        row.readTable(_db.fixedSeries): row.readTable(_db.fixedItems),
    };
    return [
      for (final MapEntry(key: series, value: item) in latest.entries)
        _sourceOf(series, item),
      for (final (:source, :paidIn) in withRhythm)
        // What ended in that month is said once, in the month after it.
        if (paidIn == from.id || !source.isOver(from.end)) source,
    ];
  }

  Stream<List<CopySource>> watchCopySources(Period from) =>
      _reload([_db.fixedItems, _db.fixedSeries], () => copySources(from));

  static CopySource _sourceOf(FixedSeriesRow series, FixedItemRow item) =>
      CopySource(
        seriesId: series.id,
        name: item.name,
        planned: item.planned,
        actual: item.status == FixedStatus.paid ? item.actual : null,
        categoryId: item.categoryId,
        dueDay: series.dueDay,
        rhythm: series.rhythm,
        lastDay: series.lastDay,
        reminder: series.reminder,
      );

  /// Every bill that does not come each month, as it was last. Also those that
  /// have ended.
  Future<List<CopySource>> billsWithRhythm() async => [
    for (final (:source, paidIn: _) in await _latestWithRhythm()) source,
  ];

  Stream<List<CopySource>> watchBillsWithRhythm() =>
      _reload([_db.fixedItems, _db.fixedSeries], billsWithRhythm);

  /// With the month of the last payment.
  Future<List<({CopySource source, String? paidIn})>>
  _latestWithRhythm() async {
    // Both tables have an `id` and more of the same name.
    final series = [
      for (final column in _db.fixedSeries.$columns)
        's.${column.name} AS "s.${column.name}"',
    ].join(', ');
    // Chosen by the database, or every payment there ever was would be read.
    final rows = await _db
        .customSelect(
          'WITH ranked AS (SELECT i.rowid AS nr, '
          'row_number() OVER (PARTITION BY i.series_id ORDER BY '
          'i.month_id DESC, '
          // What is kept of it is brought up to date by every change.
          'i.occurrence = $_kept DESC, i.due_date DESC, i.rowid DESC) '
          'AS place, '
          'max(CASE WHEN i.occurrence <> $_kept THEN i.month_id END) '
          'OVER (PARTITION BY i.series_id) AS paid_in '
          'FROM fixed_items i JOIN fixed_series s ON s.id = i.series_id '
          'WHERE s.first_due IS NOT NULL AND i.deleted_at IS NULL) '
          'SELECT i.*, r.paid_in, $series FROM ranked r '
          'JOIN fixed_items i ON i.rowid = r.nr '
          'JOIN fixed_series s ON s.id = i.series_id WHERE r.place = 1 '
          'ORDER BY i.month_id DESC, i.occurrence = $_kept DESC, '
          'i.due_date DESC, i.rowid DESC',
          readsFrom: {_db.fixedItems, _db.fixedSeries},
        )
        .get();
    return [
      for (final row in rows)
        (
          source: _sourceOf(
            _db.fixedSeries.map(row.data, tablePrefix: 's'),
            _db.fixedItems.map(row.data),
          ),
          paidIn: row.readNullable<String>('paid_in'),
        ),
    ];
  }

  /// The months before one that hold bills, latest first, and whether some of
  /// those come every month. Months that only keep a bill for later count when
  /// there are no others.
  Future<List<({Period period, bool hasMonthly})>> _monthsWithBills({
    required String before,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT m.start_day AS start, m.end_day AS end, '
          'max(i.occurrence) > $_kept AS has_payment, '
          'max(s.first_due IS NULL AND i.occurrence > $_kept) AS has_monthly '
          'FROM budget_months m '
          'JOIN fixed_items i ON i.month_id = m.id AND i.deleted_at IS NULL '
          'JOIN fixed_series s ON s.id = i.series_id '
          'WHERE m.id < ?1 GROUP BY m.id ORDER BY m.id DESC',
          variables: [Variable(before)],
        )
        .get();
    final paid = rows.where((row) => row.read<bool>('has_payment'));
    return [
      for (final row in paid.isEmpty ? rows : paid)
        (
          period: Period(
            Day.parse(row.read<String>('start')),
            Day.parse(row.read<String>('end')),
          ),
          hasMonthly: row.read<bool>('has_monthly'),
        ),
    ];
  }

  /// How the bills were paid in the 13 months before [to], by series and newest
  /// first. Payments with goal money are left out, and of two in one long month
  /// the second one, unless the bill has a rhythm of its own.
  ///
  /// Only of bills with a rhythm unless [from] is the latest month with bills.
  /// Whoever copies an older month wants that one, not what came after it.
  Future<Map<String, List<BillPayment>>> billPayments({
    required Period from,
    required Period to,
    required MonthCalendar calendar,
  }) => _db.transaction(() async {
    final latest = (await _monthsWithBills(before: to.id)).firstOrNull;
    final hasRhythm = _db.fixedSeries.firstDue.isNotNull();
    final rows =
        await (_db.select(_db.fixedItems).join([
                innerJoin(
                  _db.budgetMonths,
                  _db.budgetMonths.id.equalsExp(_db.fixedItems.monthId),
                ),
                innerJoin(
                  _db.fixedSeries,
                  _db.fixedSeries.id.equalsExp(_db.fixedItems.seriesId),
                ),
              ])
              ..where(
                _db.fixedItems.deletedAt.isNull() &
                    _db.fixedItems.status.equalsValue(FixedStatus.paid) &
                    _db.fixedItems.fromGoal.equals(0) &
                    (latest?.period.id == from.id
                        ? hasRhythm | _db.fixedItems.occurrence.equals(1)
                        : hasRhythm) &
                    _db.fixedItems.monthId.isSmallerThanValue(to.id) &
                    _db.fixedItems.monthId.isBiggerOrEqualValue(
                      calendar.step(to, -13).id,
                    ),
              )
              ..orderBy([
                OrderingTerm.desc(_db.fixedItems.monthId),
                OrderingTerm.desc(_db.fixedItems.dueDate),
              ]))
            .get();
    final payments = <String, List<BillPayment>>{};
    for (final row in rows) {
      final item = row.readTable(_db.fixedItems);
      final month = row.readTable(_db.budgetMonths);
      (payments[item.seriesId] ??= []).add(
        BillPayment(
          period: Period(month.startDay, month.endDay),
          actual: item.actual,
        ),
      );
    }
    return payments;
  });

  /// Adds the chosen fixed expenses and records the leftover choice, all or
  /// nothing. [newBills] were no fixed expenses before. [setAsideAt] is when the
  /// money for goals was moved, if not just now. Returns what is needed to undo
  /// it.
  Future<MonthStart> startMonth({
    required Period period,
    required List<({CopyRow row, int planned})> copy,
    List<NewBill> newBills = const [],
    ({int decidedOn, int carryIn})? carry,
    Map<String, int> setAside = const {},
    int? setAsideAt,
    Day? today,
    List<MonthlyIncome> incomes = const [],
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    final before = await (_db.select(
      _db.budgetMonths,
    )..where((m) => m.id.equals(period.id))).getSingle();
    final batchId = _uuid.v4();
    final now = nowMillis();

    // Checked again here, so a second tap or an old screen adds nothing.
    final items = await _liveItems(period.id);
    final existing = {for (final item in items) item.seriesId};
    final names = {for (final item in items) noteKey(item.name)};
    final dropped = <FixedItemRow>[];
    var added = 0;
    Future<void> add(
      String seriesId, {
      required String name,
      required String categoryId,
      required int planned,
      required List<Day?> dueDates,
    }) async {
      added++;
      names.add(noteKey(name));
      if (dueDates.isEmpty) {
        await _keep(
          seriesId,
          monthId: period.id,
          name: name,
          categoryId: categoryId,
          planned: planned,
          batchId: batchId,
          at: now,
        );
      } else {
        // The payments say what it is like from now on.
        dropped.addAll(await _dropKept(seriesId, monthId: period.id));
      }
      for (final (index, dueDate) in dueDates.indexed) {
        await _insertFixed(
          FixedItemsCompanion.insert(
            id: _uuid.v4(),
            monthId: period.id,
            seriesId: seriesId,
            occurrence: Value(index + 1),
            name: name,
            categoryId: categoryId,
            planned: planned,
            dueDate: Value(dueDate),
            batchId: Value(batchId),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
      }
    }

    for (final (:row, :planned) in copy) {
      final source = row.source;
      if (existing.contains(source.seriesId)) continue;
      await add(
        source.seriesId,
        name: source.name,
        categoryId: source.categoryId,
        planned: planned,
        dueDates: row.dueDates,
      );
    }
    for (final bill in newBills) {
      // It has no series yet, so only its name can tell.
      if (!bill.isTyped && names.contains(noteKey(bill.name))) continue;
      await add(
        await _addSeries(
          rhythm: bill.rhythm ?? BillRhythm.monthly(bill.dueDay),
          lastDay: bill.lastDay,
          reminder: bill.reminder,
        ),
        name: bill.name,
        categoryId: bill.categoryId,
        planned: bill.planned,
        dueDates: bill.dueDates,
      );
    }
    final came = {
      for (final entry
          in await (_db.select(_db.entries)..where(
                (e) =>
                    e.monthId.equals(period.id) &
                    e.kind.equalsValue(EntryKind.income) &
                    e.deletedAt.isNull(),
              ))
              .get())
        noteKey(entry.note),
    };
    for (final income in incomes) {
      if (!came.add(income.key)) continue;
      await _db
          .into(_db.entries)
          .insert(
            EntriesCompanion.insert(
              id: _uuid.v4(),
              monthId: period.id,
              kind: EntryKind.income,
              amount: income.amount,
              day: income.dayIn(period),
              note: Value(income.name),
              batchId: Value(batchId),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    }
    await _writeMonth(
      period,
      BudgetMonthsCompanion(
        isSetUp: const Value(true),
        carryIn: carry == null ? const Value.absent() : Value(carry.carryIn),
        carryDecidedOn: carry == null
            ? const Value.absent()
            : Value(carry.decidedOn),
      ),
    );
    final goals = GoalStore(_db);
    final moves = [
      for (final MapEntry(:key, :value) in setAside.entries)
        if (value > 0)
          await goals.addMove(
            key,
            kind: GoalMoveKind.setAside,
            amount: value,
            period: period,
            day: today != null && period.contains(today) ? today : period.start,
            recordedAt: setAsideAt,
          ),
    ];
    return MonthStart._(before, batchId, added, carry != null, moves, dropped);
  });

  /// Takes back one [startMonth] and nothing else. Items that were paid or
  /// edited since then stay.
  Future<void> undoStart(MonthStart start) => _db.transaction(() async {
    await (_db.update(_db.fixedItems)..where(
          (i) =>
              i.batchId.equals(start._batchId) &
              i.updatedAt.equalsExp(i.createdAt),
        ))
        .write(FixedItemsCompanion(deletedAt: Value(nowMillis())));
    await (_db.update(_db.entries)..where(
          (e) =>
              e.batchId.equals(start._batchId) &
              e.updatedAt.equalsExp(e.createdAt),
        ))
        .write(EntriesCompanion(deletedAt: Value(nowMillis())));
    final left = {
      for (final item in await _liveItems(start._before.id)) item.seriesId,
    };
    for (final kept in start._dropped) {
      if (!left.contains(kept.seriesId)) await restoreFixed(kept.id);
    }
    await _keepAfter(start._batchId);
    if (start._goalMoves.isNotEmpty) {
      await GoalStore(_db).removeMoves(start._goalMoves);
    }
    await (_db.update(
      _db.budgetMonths,
    )..where((m) => m.id.equals(start._before.id))).write(
      BudgetMonthsCompanion(
        isSetUp: Value(start._before.isSetUp),
        // A choice made since then is not part of what is being undone.
        carryIn: start._setCarry
            ? Value(start._before.carryIn)
            : const Value.absent(),
        carryDecidedOn: start._setCarry
            ? Value(start._before.carryDecidedOn)
            : const Value.absent(),
        updatedAt: Value(nowMillis()),
      ),
    );
  });

  /// Keeps those bills in mind of which nothing is left once the payments of
  /// [batchId] are gone, because the ones before were deleted meanwhile.
  Future<void> _keepAfter(String batchId) async {
    final gone = await (_db.select(
      _db.fixedItems,
    )..where((i) => i.batchId.equals(batchId) & i.deletedAt.isNotNull())).get();
    for (final id in {for (final item in gone) item.seriesId}) {
      final all =
          await (_db.select(_db.fixedItems)
                ..where((i) => i.seriesId.equals(id))
                ..orderBy([(i) => OrderingTerm.asc(i.monthId)]))
              .get();
      if (all.any((item) => item.deletedAt == null)) continue;
      // A bill that was only made with the month goes with it.
      final last = all.where((item) => item.batchId != batchId).lastOrNull;
      if (last == null || (await _series(id)).rhythm.isOrdinary) continue;
      await _keep(
        id,
        monthId: last.monthId,
        name: last.name,
        categoryId: last.categoryId,
        planned: last.planned,
      );
    }
  }

  /// A null [decidedOn] makes it undecided again. With [toGoal] the leftover is
  /// brought over and set aside there, and the move is returned for Undo. It was
  /// made at [setAsideAt], if not just now.
  Future<String?> decideCarry(
    Period period, {
    required int? decidedOn,
    required int carryIn,
    String? toGoal,
    int? setAsideAt,
    Day? today,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    await _writeMonth(
      period,
      BudgetMonthsCompanion(
        carryIn: Value(carryIn),
        carryDecidedOn: Value(decidedOn),
      ),
    );
    if (toGoal == null) return null;
    return GoalStore(_db).addMove(
      toGoal,
      kind: GoalMoveKind.setAside,
      amount: carryIn,
      period: period,
      day: today != null && period.contains(today) ? today : period.start,
      recordedAt: setAsideAt,
    );
  });

  // Reminders

  /// The bills that reminders are planned from: every saved one that is still
  /// to come, and what is needed to foresee the next months.
  Stream<ReminderInput> watchReminders(Day today, MonthCalendar calendar) =>
      _reload(
        [_db.budgetMonths, _db.fixedItems, _db.fixedSeries],
        () => _db.transaction(() async {
          final now = calendar.containing(today);
          final next = calendar.after(now);
          final withRhythm = await _latestWithRhythm();
          Future<ReminderMonth> month(Period period) async {
            final row = await (_db.select(
              _db.budgetMonths,
            )..where((m) => m.id.equals(period.id))).getSingleOrNull();
            return ReminderMonth(
              period: period,
              isSetUp: row?.isSetUp ?? false,
              bills: await _reminderBills(
                _db.fixedItems.monthId.equals(period.id),
              ),
              sources: await _copySources(period, withRhythm),
            );
          }

          final before = (await _monthsWithBills(before: now.id)).firstOrNull;
          return ReminderInput(
            saved: await _reminderBills(
              _db.fixedItems.status.equalsValue(FixedStatus.open),
            ),
            settled: await _reminderBills(
              _db.fixedItems.status.equalsValue(FixedStatus.open).not() &
                  _db.fixedItems.dueDate.isBiggerOrEqualValue('$today'),
            ),
            before: before == null ? null : await month(before.period),
            months: [
              for (final period in [now, next, calendar.after(next)])
                await month(period),
            ],
            calendar: calendar,
          );
        }),
      );

  Future<List<ReminderBill>> _reminderBills(Expression<bool> filter) async => [
    for (final row in await (_db.select(_db.fixedItems).join([
      innerJoin(
        _db.fixedSeries,
        _db.fixedSeries.id.equalsExp(_db.fixedItems.seriesId),
      ),
    ])..where(_isPayment(_db.fixedItems) & filter)).get())
      ReminderBill(
        seriesId: row.readTable(_db.fixedItems).seriesId,
        name: row.readTable(_db.fixedItems).name,
        planned: row.readTable(_db.fixedItems).planned,
        dueDate: row.readTable(_db.fixedItems).dueDate,
        reminder: row.readTable(_db.fixedSeries).reminder,
        isOpen: row.readTable(_db.fixedItems).status == FixedStatus.open,
      ),
  ];

  /// The payment that a link to a bill leads to: the next open one, or else the
  /// latest there is, whatever became of it.
  Future<({String id, bool isNext})?> paymentToShow(
    String seriesId,
    Day today,
  ) async {
    final items =
        await (_db.select(_db.fixedItems)
              ..where((i) => i.seriesId.equals(seriesId) & _isPayment(i))
              ..orderBy([
                (i) => OrderingTerm.asc(i.monthId),
                (i) => OrderingTerm.asc(i.occurrence),
              ]))
            .get();
    FixedItemRow? next;
    for (final item in items) {
      final due = item.dueDate;
      if (item.status != FixedStatus.open || due == null || due < today) {
        continue;
      }
      if (next == null || due < next.dueDate!) next = item;
    }
    if (next != null) return (id: next.id, isNext: true);
    return items.isEmpty ? null : (id: items.last.id, isNext: false);
  }

  // Changing the day months start on

  /// What starting months on another day would do, without doing it.
  Future<StartDayChange> planStartDay(
    StartDay startDay, {
    required MonthCalendar calendar,
    required Day today,
  }) => _db.transaction(() async {
    final now = calendar.containing(today);
    final changed = calendar.changedTo(startDay, today);
    final next = changed.containing(today);
    if (next.start != now.start) {
      // Only in the last weeks of a month that is already longer. Changing it
      // again would split a month that is in use.
      return StartDayBlocked(StartDayProblem.alreadyChanging, from: now.end);
    }

    final later = await _db
        .customSelect(
          'SELECT EXISTS(SELECT 1 FROM budget_months m WHERE m.id > ?1 AND ('
          'm.salary_override IS NOT NULL OR m.carry_decided_on IS NOT NULL '
          "OR m.salary_state <> 'expected' "
          // What is kept of a bill for later is on no page. It moves along.
          'OR EXISTS(SELECT 1 FROM fixed_items i WHERE i.month_id = m.id '
          'AND i.occurrence > $_kept AND i.deleted_at IS NULL) '
          'OR EXISTS(SELECT 1 FROM entries e '
          'WHERE e.month_id = m.id AND e.deleted_at IS NULL) '
          'OR EXISTS(SELECT 1 FROM goal_moves g '
          'WHERE g.month_id = m.id AND g.deleted_at IS NULL) '
          'OR EXISTS(SELECT 1 FROM debt_moves d '
          'WHERE d.month_id = m.id AND d.deleted_at IS NULL))) '
          'OR EXISTS(SELECT 1 FROM goal_amounts a '
          'WHERE a.from_month > ?1 AND a.deleted_at IS NULL) '
          'OR EXISTS(SELECT 1 FROM limits l '
          'WHERE l.from_month > ?1 AND l.deleted_at IS NULL) '
          'OR EXISTS(SELECT 1 FROM salary_rates r '
          'WHERE r.from_month > ?1 AND r.deleted_at IS NULL) AS found',
          variables: [Variable(now.id)],
        )
        .getSingle();
    if (later.read<int>('found') == 1) {
      return const StartDayBlocked(StartDayProblem.laterMonthInUse);
    }

    final entries = await (_db.select(
      _db.entries,
    )..where((e) => e.monthId.equals(now.id) & e.deletedAt.isNull())).get();
    final items = await _liveItems(now.id);
    bool isOutside(Day? day) => day != null && day >= next.end;
    final moves = await (_db.select(
      _db.goalMoves,
    )..where((m) => m.monthId.equals(now.id) & m.deletedAt.isNull())).get();
    final debts = await (_db.select(
      _db.debtMoves,
    )..where((m) => m.monthId.equals(now.id) & m.deletedAt.isNull())).get();
    if (entries.any((e) => isOutside(e.day)) ||
        moves.any((m) => isOutside(m.day)) ||
        debts.any((m) => isOutside(m.day)) ||
        items.any(
          (i) => i.status != FixedStatus.open && isOutside(i.dueDate),
        )) {
      return const StartDayBlocked(StartDayProblem.laterDaysInUse);
    }

    // Bills that now fall a second time, and second ones that no longer do.
    final extra = <ExtraPayment>[];
    final dropped = <FixedItemRow>[];
    final moved = <String, Day>{};
    final bySeries = <String, List<FixedItemRow>>{};
    for (final item in items) {
      (bySeries[item.seriesId] ??= []).add(item);
    }
    final isInUse =
        items.isNotEmpty || (await _monthRow(now.id))?.isSetUp == true;
    // Where months started on their last day, the 30th can have been due a day
    // earlier. It is then not due once more on the 30th.
    Set<(int, int)> monthsOf(BillRhythm rhythm, Day? lastDay) => {
      if (rhythm.repeat == BillRepeat.month)
        for (final date in paymentsIn(
          now,
          calendar: calendar,
          rhythm: rhythm,
          lastDay: lastDay,
        ))
          if (date != null) (date.year, date.month),
    };
    // Only the days that are new. One before them may have been deleted.
    bool isNew(Day date, Set<Day?> days, Set<(int, int)> monthsBefore) =>
        date >= now.end &&
        !days.contains(date) &&
        !monthsBefore.contains((date.year, date.month));
    // Where months start on their last day now, the 30th can be due a day earlier.
    // It then still belongs to this month, and to no other.
    void drop(FixedItemRow item, Iterable<Day?> dates, Set<Day?> days) {
      final due = item.dueDate!;
      final date = dates.nonNulls
          .where((d) => (d.year, d.month) == (due.year, due.month))
          .firstOrNull;
      date == null || days.contains(date)
          ? dropped.add(item)
          : moved[item.id] = date;
    }

    for (final (:source, paidIn: _) in await _latestWithRhythm()) {
      final group = bySeries.remove(source.seriesId) ?? const [];
      final days = {for (final item in group) item.dueDate};
      var last = group.fold(_kept, (most, i) => max(most, i.occurrence));
      final monthsBefore = monthsOf(source.rhythm, source.lastDay);
      final dates = paymentsIn(
        next,
        calendar: changed,
        rhythm: source.rhythm,
        lastDay: source.lastDay,
      );
      for (final date in dates) {
        if (!isInUse || !isNew(date!, days, monthsBefore)) continue;
        extra.add(
          ExtraPayment._(
            seriesId: source.seriesId,
            name: source.name,
            categoryId: source.categoryId,
            amount: source.planned,
            occurrence: ++last,
            date: date,
          ),
        );
      }
      // They come back when the month they are in now is set up.
      for (final item in group.where((i) => isOutside(i.dueDate))) {
        // Those of a weekly bill are each a payment of their own.
        final isMonths = source.rhythm.repeat == BillRepeat.month;
        drop(item, isMonths ? dates : const [], days);
      }
    }
    for (final group in bySeries.values) {
      final series = await seriesOf(group.first);
      final dates = paymentsIn(
        next,
        calendar: changed,
        dueDay: series.dueDay,
        lastDay: series.lastDay,
      );
      final model = group.reduce((a, b) => a.occurrence > b.occurrence ? a : b);
      final days = {for (final item in group) item.dueDate};
      final monthsBefore = monthsOf(BillRhythm.monthly(series.dueDay), null);
      var last = model.occurrence;
      for (final date in dates) {
        if (date == null || !isNew(date, days, monthsBefore)) continue;
        extra.add(
          ExtraPayment._(
            seriesId: model.seriesId,
            name: model.name,
            categoryId: model.categoryId,
            amount: model.planned,
            occurrence: ++last,
            date: date,
          ),
        );
      }
      for (final item in group) {
        if (item.occurrence > 1 && isOutside(item.dueDate)) {
          drop(item, dates, days);
        }
      }
    }
    return StartDayAllowed._(changed, now, next, extra, dropped, moved);
  });

  /// Changes the start day, all or nothing. Plans it again first, so something
  /// saved in the meantime can still stop it.
  Future<StartDayChange> changeStartDay(
    StartDay startDay, {
    required MonthCalendar calendar,
    required Day today,
  }) => _db.transaction(() async {
    final plan = await planStartDay(startDay, calendar: calendar, today: today);
    if (plan is! StartDayAllowed) return plan;

    final kept =
        await (_db.select(_db.fixedItems)
              ..where(
                (i) =>
                    i.monthId.isBiggerThanValue(plan._now.id) &
                    i.deletedAt.isNull(),
              )
              ..orderBy([(i) => OrderingTerm.asc(i.monthId)]))
            .get();
    if (kept.isNotEmpty) await _ensureMonth(plan._now);
    for (final item in kept) {
      await _keep(
        item.seriesId,
        monthId: plan._now.id,
        name: item.name,
        categoryId: item.categoryId,
        planned: item.planned,
      );
    }
    // Later months hold nothing else but removed rows. They were saved with the
    // old dates, so they go, and are made again with the right ones when needed.
    for (final statement in [
      'DELETE FROM fixed_items WHERE month_id > ?1',
      'DELETE FROM balance_checks WHERE month_id > ?1',
      'DELETE FROM goal_moves WHERE month_id > ?1',
      'DELETE FROM debt_moves WHERE month_id > ?1',
      'UPDATE debt_moves SET entry_id = NULL '
          'WHERE entry_id IN (SELECT id FROM entries WHERE month_id > ?1)',
      // Removed money back can point at an expense that goes too.
      'UPDATE entries SET refers_to = NULL WHERE deleted_at IS NOT NULL '
          'AND refers_to IN (SELECT id FROM entries WHERE month_id > ?1)',
      'DELETE FROM entries WHERE month_id > ?1',
      'DELETE FROM budget_months WHERE id > ?1',
    ]) {
      await _db.customUpdate(
        statement,
        variables: [Variable(plan._now.id)],
        updates: {
          _db.fixedItems,
          _db.entries,
          _db.balanceChecks,
          _db.debtMoves,
          _db.budgetMonths,
        },
      );
    }
    await _writeMonth(
      plan.month,
      BudgetMonthsCompanion(endDay: Value(plan.month.end)),
    );
    for (final item in plan._dropped) {
      await deleteFixed(item.id);
    }
    for (final MapEntry(key: id, value: date) in plan._moved.entries) {
      await _writeFixed(id, FixedItemsCompanion(dueDate: Value(date)));
    }
    for (final payment in plan.extra) {
      await _insertFixed(
        FixedItemsCompanion.insert(
          id: _uuid.v4(),
          monthId: plan.month.id,
          seriesId: payment._seriesId,
          occurrence: Value(payment._occurrence),
          name: payment.name,
          categoryId: payment._categoryId,
          planned: payment.amount,
          dueDate: Value(payment.date),
        ),
      );
    }
    await SettingsStore(_db).setCalendar(plan._calendar);
    return plan;
  });

  Future<List<FixedItemRow>> _liveItems(String monthId) => (_db.select(
    _db.fixedItems,
  )..where((i) => i.monthId.equals(monthId) & _isPayment(i))).get();

  /// The occurrence of what is kept of a bill in a month in which it is not due:
  /// its name, amount and category, for when it is. It is skipped, so it counts
  /// nowhere, and it is on no page. Payments are counted from 1.
  static const _kept = 0;

  static Expression<bool> _isPayment($FixedItemsTable item) =>
      item.deletedAt.isNull() & item.occurrence.isBiggerThanValue(_kept);

  Future<String> _keep(
    String seriesId, {
    required String monthId,
    required String name,
    required String categoryId,
    required int planned,
    String? batchId,
    int? at,
  }) async {
    final now = at ?? nowMillis();
    await _insertFixed(
      FixedItemsCompanion.insert(
        id: _uuid.v4(),
        monthId: monthId,
        seriesId: seriesId,
        occurrence: const Value(_kept),
        name: name,
        categoryId: categoryId,
        planned: planned,
        batchId: Value(batchId),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
      status: FixedStatus.skipped,
    );
    final kept =
        await (_db.select(_db.fixedItems)..where(
              (i) =>
                  i.monthId.equals(monthId) &
                  i.seriesId.equals(seriesId) &
                  i.occurrence.equals(_kept),
            ))
            .getSingle();
    return kept.id;
  }

  /// Forgets what was kept of a bill, in one month or in all of them.
  Future<List<FixedItemRow>> _dropKept(
    String seriesId, {
    String? monthId,
  }) async {
    final kept =
        await (_db.select(_db.fixedItems)..where(
              (i) =>
                  i.seriesId.equals(seriesId) &
                  i.occurrence.equals(_kept) &
                  i.deletedAt.isNull() &
                  (monthId == null
                      ? const Constant(true)
                      : i.monthId.equals(monthId)),
            ))
            .get();
    await _remove([for (final item in kept) item.id]);
    return kept;
  }

  Future<MonthRow?> _monthRow(String id) => (_db.select(
    _db.budgetMonths,
  )..where((m) => m.id.equals(id))).getSingleOrNull();

  /// Adds an item, or brings back one that was removed, with new values.
  Future<void> _insertFixed(
    FixedItemsCompanion item, {
    FixedStatus status = FixedStatus.open,
  }) => _db
      .into(_db.fixedItems)
      .insert(
        item.status.present ? item : item.copyWith(status: Value(status)),
        onConflict: DoUpdate(
          (_) => item.copyWith(
            id: const Value.absent(),
            status: Value(status),
            actual: const Value(null),
            paidAt: const Value(null),
            goalId: item.goalId.present ? item.goalId : const Value(null),
            fromGoal: item.fromGoal.present ? item.fromGoal : const Value(0),
            deletedAt: const Value(null),
          ),
          target: [
            _db.fixedItems.monthId,
            _db.fixedItems.seriesId,
            _db.fixedItems.occurrence,
          ],
        ),
      );

  Future<void> _writeMonth(Period period, BudgetMonthsCompanion change) =>
      (_db.update(_db.budgetMonths)..where((m) => m.id.equals(period.id)))
          .write(change.copyWith(updatedAt: Value(nowMillis())));

  // Fixed expenses

  Future<String> addFixed({
    required Period period,
    required MonthCalendar calendar,
    required String name,
    required int planned,
    required String categoryId,
    int? dueDay,
    BillRhythm? rhythm,
    Day? lastDay,
    BillReminder reminder = BillReminder.toPay,
    String? goalId,
    int fromGoal = 0,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    final comes = rhythm ?? BillRhythm.monthly(dueDay);
    final seriesId = await _addSeries(
      rhythm: comes,
      lastDay: lastDay,
      reminder: reminder,
    );
    final dates = paymentsIn(
      period,
      calendar: calendar,
      rhythm: comes,
      lastDay: lastDay,
    );
    String? first;
    for (final (index, date)
        in (dates.isEmpty && comes.isOrdinary ? [null] : dates).indexed) {
      final id = _uuid.v4();
      first ??= id;
      await _insertFixed(
        FixedItemsCompanion.insert(
          id: id,
          monthId: period.id,
          seriesId: seriesId,
          occurrence: Value(index + 1),
          name: name,
          categoryId: categoryId,
          planned: planned,
          dueDate: Value(date),
          // A goal saves for one payment, not for every one in a long month.
          goalId: Value(fromGoal > 0 && index == 0 ? goalId : null),
          fromGoal: Value(index == 0 ? fromGoal : 0),
        ),
      );
    }
    first ??= await _keep(
      seriesId,
      monthId: period.id,
      name: name,
      categoryId: categoryId,
      planned: planned,
    );
    if (!comes.isOrdinary) {
      await _applyRhythm(
        seriesId,
        rhythm: comes,
        lastDay: lastDay,
        calendar: calendar,
        from: calendar.after(period),
        name: name,
        categoryId: categoryId,
        planned: planned,
        change: const FixedItemsCompanion(),
      );
    }
    if (fromGoal > 0) await GoalStore(_db).expectEnoughIn({goalId});
    return first;
  });

  Future<String> _addSeries({
    required BillRhythm rhythm,
    Day? lastDay,
    BillReminder reminder = BillReminder.toPay,
    String? memberId,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.fixedSeries)
        .insert(
          FixedSeriesCompanion.insert(
            id: id,
            dueDay: Value(rhythm.dueDay),
            repeat: Value(rhythm.repeat),
            every: Value(rhythm.every),
            firstDue: Value(rhythm.firstDue),
            lastDay: Value(lastDay),
            reminder: Value(reminder),
            memberId: Value(memberId),
          ),
        );
    return id;
  }

  Future<String?> billMember(String seriesId) async =>
      (await _series(seriesId)).memberId;

  /// Whom a bill is for, in every month.
  Future<void> setBillMember(String seriesId, String? memberId) async {
    if (await billMember(seriesId) == memberId) return;
    await _writeSeries(
      seriesId,
      FixedSeriesCompanion(memberId: Value(memberId)),
    );
  }

  Future<FixedSeriesRow> seriesOf(FixedItemRow item) => _series(item.seriesId);

  Future<FixedSeriesRow> _series(String id) =>
      (_db.select(_db.fixedSeries)..where((s) => s.id.equals(id))).getSingle();

  Future<void> _writeSeries(String id, FixedSeriesCompanion change) =>
      (_db.update(_db.fixedSeries)..where((s) => s.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );

  Future<void> _setRhythm(String seriesId, BillRhythm rhythm) async {
    if (!rhythm.isMonthly && await _paysLoan(seriesId)) {
      throw const BillPaysLoanException();
    }
    await _writeSeries(
      seriesId,
      FixedSeriesCompanion(
        dueDay: Value(rhythm.dueDay),
        repeat: Value(rhythm.repeat),
        every: Value(rhythm.every),
        firstDue: Value(rhythm.firstDue),
      ),
    );
  }

  /// Whether a loan that is not paid off counts on this bill.
  Future<bool> _paysLoan(String seriesId) async =>
      await (_db.select(_db.loans)
            ..where(
              (l) =>
                  l.seriesId.equals(seriesId) &
                  l.closedAt.isNull() &
                  l.deletedAt.isNull(),
            )
            ..limit(1))
          .getSingleOrNull() !=
      null;

  /// A bill that does not come every month, as it was last. Null when there is
  /// none, or it comes every month by now.
  Future<CopySource?> billWithRhythm(String seriesId) async =>
      (await billsWithRhythm())
          .where((bill) => bill.seriesId == seriesId)
          .firstOrNull;

  /// Gives the open payments of a bill the days of its new [rhythm], in [from]
  /// and in later months that are set up already. All other months get theirs
  /// when they are set up. The change begins on [day], in the first month.
  ///
  /// [change] is what else was changed, and goes to the same payments. New ones
  /// are like those of their month, if it has any. A later month that was left
  /// without a bill that came until [before] ended stays without it.
  Future<void> _applyRhythm(
    String seriesId, {
    required BillRhythm rhythm,
    required Day? lastDay,
    required MonthCalendar calendar,
    required Period from,
    required String name,
    required String categoryId,
    required int planned,
    required FixedItemsCompanion change,
    ({BillRhythm rhythm, Day? lastDay})? before,
    Day? day,
    bool isSettled = true,
  }) async {
    final months =
        await (_db.select(_db.budgetMonths)
              ..where((m) => m.id.isBiggerOrEqualValue(from.id))
              ..orderBy([(m) => OrderingTerm.asc(m.id)]))
            .get();
    for (final month in months) {
      final items = await _liveItems(month.id);
      if (!month.isSetUp && items.isEmpty) continue;
      final isFirst = month.id == from.id;
      final mine = items.where((item) => item.seriesId == seriesId).toList();
      final period = Period(month.startDay, month.endDay);
      if (before != null &&
          !isFirst &&
          mine.isEmpty &&
          paymentsIn(
            period,
            calendar: calendar,
            rhythm: before.rhythm,
            lastDay: before.lastDay,
          ).isNotEmpty) {
        continue;
      }
      final changes = RhythmChange.of(
        [
          for (final item in mine)
            (
              id: item.id,
              dueDate: item.dueDate,
              isOpen: item.status == FixedStatus.open,
            ),
        ],
        dates: paymentsIn(
          period,
          calendar: calendar,
          rhythm: rhythm,
          lastDay: lastDay,
        ),
        isMonthly: rhythm.isOrdinary,
        from: isFirst ? day : null,
        isSettled: !isFirst || isSettled,
      );
      for (final MapEntry(key: id, value: date) in changes.moved.entries) {
        await _writeFixed(id, change.copyWith(dueDate: Value(date)));
      }
      await _remove(changes.removed);
      final like = isFirst ? null : mine.lastOrNull;
      await _addPayments(
        month.id,
        seriesId,
        dates: changes.added,
        name: change.name.present ? name : like?.name ?? name,
        categoryId: change.categoryId.present
            ? categoryId
            : like?.categoryId ?? categoryId,
        planned: change.planned.present ? planned : like?.planned ?? planned,
      );
    }
  }

  /// Adds payments to a month that may have some of the same bill already.
  /// Returns their IDs.
  Future<List<String>> _addPayments(
    String monthId,
    String seriesId, {
    required List<Day?> dates,
    required String name,
    required String categoryId,
    required int planned,
  }) async {
    final taken = {
      for (final item in await _liveItems(monthId))
        if (item.seriesId == seriesId) item.occurrence,
    };
    final added = <int>{};
    var occurrence = _kept;
    for (final date in dates) {
      while (!taken.add(++occurrence)) {}
      added.add(occurrence);
      await _insertFixed(
        FixedItemsCompanion.insert(
          id: _uuid.v4(),
          monthId: monthId,
          seriesId: seriesId,
          occurrence: Value(occurrence),
          name: name,
          categoryId: categoryId,
          planned: planned,
          dueDate: Value(date),
        ),
      );
    }
    return [
      // One that was removed before is there again under its old ID.
      for (final item in await _liveItems(monthId))
        if (item.seriesId == seriesId && added.contains(item.occurrence))
          item.id,
    ];
  }

  /// Brings back what a bill lost when it ended on [ended], now that it ends
  /// later or not at all. Not in months that are over: nobody pays there any
  /// more, and what they had left was decided about. A month that was set up when
  /// the bill had ended gets what is due from [today] on, and all of an ordinary
  /// bill, which would otherwise be missing in every copy of that month.
  Future<List<String>> _goOn(
    String seriesId, {
    required Day ended,
    required Day today,
    required MonthCalendar calendar,
    required String name,
    required String categoryId,
    required int planned,
  }) async {
    final FixedSeriesRow(:rhythm, :lastDay) = await _series(seriesId);
    // Also removed ones, which are those that went with the end.
    final own = {
      ...await (_db.selectOnly(_db.fixedItems, distinct: true)
            ..addColumns([_db.fixedItems.monthId])
            ..where(
              _db.fixedItems.seriesId.equals(seriesId) &
                  _db.fixedItems.occurrence.isBiggerThanValue(_kept),
            ))
          .map((row) => row.read(_db.fixedItems.monthId)!)
          .get(),
    };
    final added = <String>[];
    for (final month in await _db.select(_db.budgetMonths).get()) {
      final period = Period(month.startDay, month.endDay);
      if (period.end <= today) continue;
      final items = await _liveItems(month.id);
      final wasIn = own.contains(month.id);
      // One that began before the end was set up without the bill on purpose. One
      // that is not set up yet gets it together with all others.
      if (!wasIn &&
          (period.start <= ended || (!month.isSetUp && items.isEmpty))) {
        continue;
      }
      // The same when setting it up was undone.
      if (!month.isSetUp &&
          items.isEmpty &&
          (await _monthsWithBills(before: month.id)).isNotEmpty) {
        continue;
      }
      final here = {
        for (final item in items)
          if (item.seriesId == seriesId) item.dueDate,
      };
      final dates = paymentsIn(
        period,
        calendar: calendar,
        rhythm: rhythm,
        lastDay: lastDay,
      );
      final missing = [
        for (final date in dates)
          if ((date ?? period.start) > ended &&
              !here.contains(date) &&
              (wasIn || rhythm.isOrdinary || date! >= today))
            date,
      ];
      // A payment there can have another day than the bill has now.
      final most = rhythm.isOrdinary
          ? max(dates.length - here.length, 0)
          : missing.length;
      added.addAll(
        await _addPayments(
          month.id,
          seriesId,
          dates: missing.skip(max(missing.length - most, 0)).toList(),
          name: name,
          categoryId: categoryId,
          planned: planned,
        ),
      );
    }
    return added;
  }

  static bool _isLonger(Day? lastDay, {required Day? than}) =>
      than != null && (lastDay == null || lastDay > than);

  /// What is new about a bill, apart from when it is due.
  static FixedItemsCompanion _changeOf(
    ({String name, int planned, String categoryId}) before, {
    required String name,
    required int planned,
    required String categoryId,
  }) => FixedItemsCompanion(
    name: name == before.name ? const Value.absent() : Value(name),
    planned: planned == before.planned ? const Value.absent() : Value(planned),
    categoryId: categoryId == before.categoryId
        ? const Value.absent()
        : Value(categoryId),
  );

  Future<void> _remove(Iterable<String> ids) async {
    for (final id in ids) {
      await _writeFixed(id, FixedItemsCompanion(deletedAt: Value(nowMillis())));
    }
  }

  /// Open payments of a bill in any month that are due on [day] or later. One
  /// without a due day counts from the first day of its month.
  Future<List<String>> _openFrom(String seriesId, Day day) async => [
    for (final item
        in await (_db.select(_db.fixedItems)..where(
              (i) =>
                  i.seriesId.equals(seriesId) &
                  i.status.equalsValue(FixedStatus.open) &
                  _isPayment(i),
            ))
            .get())
      if ((item.dueDate ?? (await periodOf(item.monthId)).start) >= day)
        item.id,
  ];

  /// Changes a bill in a month in which it is not due. Payments of that month and
  /// before, and all that were paid, stay as they are.
  Future<void> updateBillWithRhythm(
    String seriesId, {
    required Period period,
    required MonthCalendar calendar,
    required Day today,
    required String name,
    required int planned,
    required String categoryId,
    required BillRhythm rhythm,
    required Day? lastDay,
    required BillReminder reminder,
  }) => _db.transaction(() async {
    final series = await _series(seriesId);
    final was = (await billWithRhythm(seriesId))!;
    final change = _changeOf(
      (name: was.name, planned: was.planned, categoryId: was.categoryId),
      name: name,
      planned: planned,
      categoryId: categoryId,
    );
    await _writeSeries(
      seriesId,
      FixedSeriesCompanion(lastDay: Value(lastDay), reminder: Value(reminder)),
    );
    // The next payment is what this is about, wherever that is saved already.
    for (final id in await _openFrom(seriesId, period.end)) {
      await _writeFixed(id, change);
    }
    if (rhythm != series.rhythm) {
      await _setRhythm(seriesId, rhythm);
      await _applyRhythm(
        seriesId,
        rhythm: rhythm,
        lastDay: lastDay,
        calendar: calendar,
        from: period,
        name: name,
        categoryId: categoryId,
        planned: planned,
        change: change,
        before: (rhythm: series.rhythm, lastDay: series.lastDay),
      );
    } else if (_isLonger(lastDay, than: series.lastDay)) {
      await _goOn(
        seriesId,
        ended: series.lastDay!,
        today: today,
        calendar: calendar,
        name: name,
        categoryId: categoryId,
        planned: planned,
      );
    }
    if (lastDay != null) {
      await _remove(await _openFrom(seriesId, lastDay.addDays(1)));
    }
    final months =
        await (_db.selectOnly(_db.fixedItems)
              ..addColumns([_db.fixedItems.monthId])
              ..where(
                _db.fixedItems.seriesId.equals(seriesId) &
                    _db.fixedItems.deletedAt.isNull(),
              ))
            .map((row) => row.read(_db.fixedItems.monthId)!)
            .get();
    if (months.isEmpty) await _ensureMonth(period);
    await _keep(
      seriesId,
      // In the latest month, or something older would seem to be newer. Not in
      // the one on the screen, which nobody may have used yet.
      monthId: months.isEmpty
          ? period.id
          : months.reduce((a, b) => a.compareTo(b) > 0 ? a : b),
      name: name,
      categoryId: categoryId,
      planned: planned,
    );
  });

  /// Ends a bill for good. Nothing of it is due on [from] or later any more, and
  /// it is not copied again. What was paid or skipped stays.
  Future<BillEnd> endBill(String seriesId, {required Day from}) =>
      _db.transaction(() async {
        final before = (await _series(seriesId)).lastDay;
        final removed = await _openFrom(seriesId, from);
        await _remove(removed);
        final left = await (_db.select(
          _db.fixedItems,
        )..where((i) => i.seriesId.equals(seriesId) & _isPayment(i))).get();
        var lastDay = from.addDays(-1);
        for (final item in left) {
          if (item.dueDate case final due? when due > lastDay) lastDay = due;
        }
        if (before != null && before < lastDay) lastDay = before;
        await _writeSeries(
          seriesId,
          FixedSeriesCompanion(lastDay: Value(lastDay)),
        );
        return BillEnd._(seriesId, before, lastDay, removed);
      });

  /// Lets a bill end on [lastDay], sooner or later than it did. Open payments
  /// after that go, also from months that are set up already. Those it lost by
  /// ending too soon come back.
  Future<BillEnd> setBillEnd(
    String seriesId,
    Day lastDay, {
    required MonthCalendar calendar,
    required Day today,
  }) => _db.transaction(() async {
    final series = await _series(seriesId);
    final before = series.lastDay;
    final removed = await _openFrom(seriesId, lastDay.addDays(1));
    await _remove(removed);
    await _writeSeries(seriesId, FixedSeriesCompanion(lastDay: Value(lastDay)));
    final like = _isLonger(lastDay, than: before)
        ? await _latestOf(series)
        : null;
    return BillEnd._(seriesId, before, lastDay, removed, [
      if (like != null)
        ...await _goOn(
          seriesId,
          ended: before!,
          today: today,
          calendar: calendar,
          name: like.name,
          categoryId: like.categoryId,
          planned: like.planned,
        ),
    ]);
  });

  /// What a bill was like last, also in a payment that went when it ended.
  Future<({String name, String categoryId, int planned})?> _latestOf(
    FixedSeriesRow series,
  ) async {
    if (!series.rhythm.isOrdinary) {
      final bill = await billWithRhythm(series.id);
      return bill == null
          ? null
          : (
              name: bill.name,
              categoryId: bill.categoryId,
              planned: bill.planned,
            );
    }
    final last =
        await (_db.select(_db.fixedItems)
              ..where(
                (i) =>
                    i.seriesId.equals(series.id) &
                    i.occurrence.isBiggerThanValue(_kept),
              )
              ..orderBy([
                (i) => OrderingTerm.desc(i.monthId),
                (i) => OrderingTerm.desc(i.deletedAt.isNull()),
                (i) => OrderingTerm.desc(i.occurrence),
              ])
              ..limit(1))
            .getSingleOrNull();
    return last == null
        ? null
        : (name: last.name, categoryId: last.categoryId, planned: last.planned);
  }

  /// Takes [endBill] or [setBillEnd] back.
  Future<void> undoEndBill(BillEnd end) => _db.transaction(() async {
    for (final id in end._removed) {
      await restoreFixed(id);
    }
    // Another end chosen since then is not part of what is being undone.
    if ((await _series(end._seriesId)).lastDay != end._lastDay) return;
    for (final id in end._added) {
      // What was paid since then stays.
      final item = await fixedItem(id);
      if (item?.status == FixedStatus.open) await _remove([id]);
    }
    await _writeSeries(
      end._seriesId,
      FixedSeriesCompanion(lastDay: Value(end._before)),
    );
  });

  /// Changes this month only. The due day and last month belong to the expense
  /// itself, so they also apply to later copies, but never to other saved
  /// months. Only when a bill ends later than before do those that lost it get
  /// it back.
  ///
  /// Another [rhythm] also changes later months that are set up already. Without
  /// one a bill keeps its own, and an ordinary one comes on [dueDay]. Payments
  /// that are paid or skipped keep their day in any case. A new name, amount or
  /// category also goes to the payments of a weekly bill that are still open
  /// after this one.
  Future<void> updateFixed(
    FixedItemRow item, {
    required MonthCalendar calendar,
    required Day today,
    required String name,
    required int planned,
    required String categoryId,
    required int? dueDay,
    required Day? lastDay,
    BillRhythm? rhythm,
    BillReminder? reminder,
    String? goalId,
    int fromGoal = 0,
    FixedStatus? status,
    int? actual,
    int? paidAt,
  }) => _db.transaction(() async {
    final series = await seriesOf(item);
    final before = series.rhythm;
    final comes =
        rhythm ?? (before.isOrdinary ? BillRhythm.monthly(dueDay) : before);
    if (comes != before) await _setRhythm(item.seriesId, comes);
    if (lastDay != series.lastDay ||
        (reminder ?? series.reminder) != series.reminder) {
      await _writeSeries(
        item.seriesId,
        FixedSeriesCompanion(
          lastDay: Value(lastDay),
          reminder: Value.absentIfNull(reminder),
        ),
      );
    }
    // The month the item is in, whichever one is on the screen.
    final month = await periodOf(item.monthId);
    final wasOrdinary = before.isOrdinary;
    if (comes != before && wasOrdinary && comes.isOrdinary) {
      final dates = comes.dueDay == null
          ? const <Day>[]
          : calendar.dueDatesIn(month, comes.dueDay!);
      final date = dates.isEmpty
          ? null
          : dates[min(item.occurrence, dates.length) - 1];
      await _writeFixed(item.id, FixedItemsCompanion(dueDate: Value(date)));
    }
    await _writeFixed(
      item.id,
      FixedItemsCompanion(
        name: Value(name),
        planned: Value(planned),
        categoryId: Value(categoryId),
        goalId: Value(fromGoal > 0 ? goalId : null),
        fromGoal: Value(fromGoal),
      ),
    );
    if (fromGoal > 0) await GoalStore(_db).expectEnoughIn({goalId});
    if (status != null) {
      await switch (status) {
        FixedStatus.open => markOpen(item.id),
        FixedStatus.skipped => markSkipped(item.id),
        FixedStatus.paid => markPaid(item.id, actual: actual, paidAt: paidAt),
      };
    }
    if (wasOrdinary && comes.isOrdinary) {
      if (_isLonger(lastDay, than: series.lastDay)) {
        // As it was last, which can be in a later month than this one.
        final like = await _lastPayment(item.seriesId) ?? item;
        await _goOn(
          item.seriesId,
          ended: series.lastDay!,
          today: today,
          calendar: calendar,
          name: like.name,
          categoryId: like.categoryId,
          planned: like.planned,
        );
      }
      return;
    }
    final change = _changeOf(
      (name: item.name, planned: item.planned, categoryId: item.categoryId),
      name: name,
      planned: planned,
      categoryId: categoryId,
    );
    if (!wasOrdinary) await _passOn(item, change);
    if (comes != before) {
      await _applyRhythm(
        item.seriesId,
        rhythm: comes,
        lastDay: lastDay,
        calendar: calendar,
        from: month,
        name: name,
        categoryId: categoryId,
        planned: planned,
        change: change,
        before: (rhythm: before, lastDay: series.lastDay),
        day: item.dueDate,
        isSettled: (status ?? item.status) != FixedStatus.open,
      );
    } else if (_isLonger(lastDay, than: series.lastDay)) {
      await _goOn(
        item.seriesId,
        ended: series.lastDay!,
        today: today,
        calendar: calendar,
        name: name,
        categoryId: categoryId,
        planned: planned,
      );
    }
    if (lastDay != null && lastDay != series.lastDay) {
      await _remove(await _openFrom(item.seriesId, lastDay.addDays(1)));
    }
    if (!comes.isOrdinary) {
      // Not due in this month any more, or the last payment of it was settled
      // before this and would bring back what it was.
      if (await fixedItem(item.id) == null ||
          await _isForgotten(item, change)) {
        await _keep(
          item.seriesId,
          monthId: item.monthId,
          name: name,
          categoryId: categoryId,
          planned: planned,
        );
      }
      return;
    }
    // From now on it is copied from the last payment. When that is only one that
    // was there before, with what it cost then, it is counted from its next day.
    await _dropKept(item.seriesId);
    final last = await _lastPayment(item.seriesId);
    if (comes.dueDay == null ||
        (last != null &&
            (last.id == item.id ||
                (last.monthId.compareTo(item.monthId) > 0 &&
                    last.status == FixedStatus.open) ||
                (last.monthId.compareTo(item.monthId) >= 0 &&
                    last.name == name &&
                    last.planned == planned &&
                    last.categoryId == categoryId)))) {
      return;
    }
    final lastMonth = last == null || last.monthId.compareTo(item.monthId) < 0
        ? month
        : await periodOf(last.monthId);
    await _setRhythm(
      item.seriesId,
      BillRhythm(
        BillRepeat.month,
        1,
        // By month, as the plain calendar can have it in this one once more.
        comes.datesIn(calendar.after(lastMonth), calendar).firstOrNull ??
            comes.nextFrom(lastMonth.end),
        dueDay: comes.dueDay,
      ),
    );
    await _keep(
      item.seriesId,
      monthId: lastMonth.id,
      name: name,
      categoryId: categoryId,
      planned: planned,
    );
  });

  /// Whether the next month would be copied from a payment without [change],
  /// which was made to [item].
  Future<bool> _isForgotten(
    FixedItemRow item,
    FixedItemsCompanion change,
  ) async {
    final last = await _lastPayment(item.seriesId, monthId: item.monthId);
    if (last == null || last.id == item.id) return false;
    final kept =
        await (_db.select(_db.fixedItems)..where(
              (i) =>
                  i.monthId.equals(item.monthId) &
                  i.seriesId.equals(item.seriesId) &
                  i.occurrence.equals(_kept) &
                  i.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    final from = kept ?? last;
    bool isMissing<T extends Object>(Value<T> value, T there) =>
        value.present && value.value != there;
    return isMissing(change.name, from.name) ||
        isMissing(change.planned, from.planned) ||
        isMissing(change.categoryId, from.categoryId);
  }

  /// The payment that a monthly bill is copied from, as in [copySources].
  Future<FixedItemRow?> _lastPayment(
    String seriesId, {
    String? monthId,
  }) async =>
      (await (_db.select(_db.fixedItems)
                ..where(
                  (i) =>
                      i.seriesId.equals(seriesId) &
                      _isPayment(i) &
                      (monthId == null
                          ? const Constant(true)
                          : i.monthId.equals(monthId)),
                )
                ..orderBy([
                  (i) => OrderingTerm.asc(i.monthId),
                  (i) => OrderingTerm(
                    expression: i.dueDate,
                    nulls: NullsOrder.last,
                  ),
                  (i) => OrderingTerm.asc(i.createdAt),
                  (i) => OrderingTerm.asc(i.rowId),
                ]))
              .get())
          .lastOrNull;

  /// Gives [change] to the open payments after [item] in its month, and to what
  /// is kept of the bill there.
  Future<void> _passOn(FixedItemRow item, FixedItemsCompanion change) async {
    if (!change.name.present &&
        !change.planned.present &&
        !change.categoryId.present) {
      return;
    }
    for (final other
        in await (_db.select(_db.fixedItems)..where(
              (i) =>
                  i.monthId.equals(item.monthId) &
                  i.seriesId.equals(item.seriesId) &
                  i.id.equals(item.id).not() &
                  i.deletedAt.isNull(),
            ))
            .get()) {
      final (due, begins) = (other.dueDate, item.dueDate);
      final isLater =
          other.status == FixedStatus.open &&
          due != null &&
          (begins == null || due > begins);
      if (isLater || other.occurrence == _kept) {
        await _writeFixed(other.id, change);
      }
    }
  }

  /// [paidAt] is now unless it is known to have been earlier.
  Future<void> markPaid(String id, {int? actual, int? paidAt}) => _writeFixed(
    id,
    FixedItemsCompanion(
      status: const Value(FixedStatus.paid),
      actual: Value(actual),
      paidAt: Value(paidAt ?? nowMillis()),
    ),
  );

  /// What this one payment is expected to be. Later ones stay as they are.
  Future<void> setPlanned(String id, int planned) =>
      _writeFixed(id, FixedItemsCompanion(planned: Value(planned)));

  Future<void> markOpen(String id) => _writeFixed(
    id,
    const FixedItemsCompanion(
      status: Value(FixedStatus.open),
      actual: Value(null),
      paidAt: Value(null),
    ),
  );

  Future<void> markSkipped(String id) => _writeFixed(
    id,
    const FixedItemsCompanion(
      status: Value(FixedStatus.skipped),
      actual: Value(null),
      paidAt: Value(null),
    ),
  );

  /// A bill that comes again in another month is kept in mind for that, until it
  /// is ended with [endBill].
  Future<void> deleteFixed(String id) => _db.transaction(() async {
    await _remove([id]);
    final item = await (_db.select(
      _db.fixedItems,
    )..where((i) => i.id.equals(id))).getSingle();
    if ((await seriesOf(item)).rhythm.isOrdinary) return;
    final others =
        await (_db.select(_db.fixedItems)..where(
              (i) => i.seriesId.equals(item.seriesId) & i.deletedAt.isNull(),
            ))
            .get();
    if (others.isNotEmpty) return;
    await _keep(
      item.seriesId,
      monthId: item.monthId,
      name: item.name,
      categoryId: item.categoryId,
      planned: item.planned,
      // How [restoreFixed] finds it.
      at: item.deletedAt,
    );
  });

  /// Also forgets what [deleteFixed] kept of the bill instead, unless that was
  /// changed since.
  Future<void> restoreFixed(String id) => _db.transaction(() async {
    final item = await (_db.select(
      _db.fixedItems,
    )..where((i) => i.id.equals(id))).getSingle();
    if (item.deletedAt case final at?) {
      final kept =
          await (_db.select(_db.fixedItems)..where(
                (i) =>
                    i.seriesId.equals(item.seriesId) &
                    i.occurrence.equals(_kept) &
                    i.createdAt.equals(at) &
                    i.updatedAt.equals(at) &
                    i.deletedAt.isNull(),
              ))
              .get();
      await _remove([for (final row in kept) row.id]);
    }
    await _writeFixed(id, const FixedItemsCompanion(deletedAt: Value(null)));
    await GoalStore(_db).bringBack({(await fixedItem(id))?.goalId});
  });

  /// Whether a paid bill can become an expense. Not when it was paid after a
  /// balance check of the month after its own: the money for it was still in hand
  /// then, and the check would no longer know that. For the same reason not when
  /// it was paid before a check of a month before its own.
  Future<bool> canBeSpending(FixedItemRow item) async {
    final paidAt = item.paidAt;
    if (item.status != FixedStatus.paid || paidAt == null) return true;
    final wasSeenEarlier =
        await (_db.select(_db.balanceChecks)
              ..where(
                (c) =>
                    c.monthId.isSmallerThanValue(item.monthId) &
                    c.checkedAt.isBiggerOrEqualValue(paidAt) &
                    c.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (wasSeenEarlier != null) return false;
    final end = (await periodOf(item.monthId)).end;
    final next = await (_db.select(
      _db.budgetMonths,
    )..where((m) => m.startDay.equalsValue(end))).getSingleOrNull();
    if (next == null) return true;
    // Only the latest one of a month counts.
    final check =
        await (_db.select(_db.balanceChecks)
              ..where((c) => c.monthId.equals(next.id) & c.deletedAt.isNull())
              ..orderBy([(c) => OrderingTerm.desc(c.checkedAt)])
              ..limit(1))
            .getSingleOrNull();
    return check == null || paidAt <= check.checkedAt;
  }

  /// Removes a paid item from the fixed list without losing the payment. Only
  /// if it [canBeSpending].
  Future<void> moveFixedToSpending(FixedItemRow item, Day day) =>
      _db.transaction(() async {
        if (!await canBeSpending(item)) {
          throw StateError('A balance check depends on it');
        }
        final amount = item.actual ?? item.planned;
        if (item.status == FixedStatus.paid && amount > 0) {
          await _db
              .into(_db.entries)
              .insert(
                EntriesCompanion.insert(
                  id: _uuid.v4(),
                  monthId: item.monthId,
                  kind: EntryKind.expense,
                  amount: amount,
                  day: day,
                  categoryId: Value(item.categoryId),
                  note: Value(item.name),
                  memberId: Value((await seriesOf(item)).memberId),
                  goalId: Value(item.goalId),
                  fromGoal: Value(min(item.fromGoal, amount)),
                  createdAt: Value(item.paidAt ?? nowMillis()),
                ),
              );
        }
        await deleteFixed(item.id);
      });

  /// Makes a paid fixed expense out of an expense, the reverse of
  /// [moveFixedToSpending]. What is left stays the same. It comes again every
  /// [every] months.
  ///
  /// Checks the expense again. When it is gone, goal money, money back or the
  /// shares of others belong to it, or it is for an occasion, which has no
  /// bills, nothing changes and the result is null.
  ///
  /// Only for the month in progress. In an older one, a balance check of the
  /// month after it could change.
  Future<FixedMove?> moveSpendingToFixed(
    String entryId, {
    required String name,
    required int dueDay,
    required MonthCalendar calendar,
    int every = 1,
  }) => _db.transaction(() async {
    final expense = await entry(entryId);
    final categoryId = expense?.categoryId;
    if (expense == null ||
        expense.kind != EntryKind.expense ||
        categoryId == null ||
        expense.fromGoal > 0 ||
        (await OccasionStore(_db).ids()).contains(expense.occasionId) ||
        // As a bill it would no longer lower the loan.
        expense.loanId != null ||
        await cameBackFor(entryId) > 0 ||
        await DebtStore(_db).isSplit(entryId)) {
      return null;
    }
    // A long month can have two dates. It was the nearest one that was paid.
    final dates = calendar.dueDatesIn(await periodOf(expense.monthId), dueDay);
    var nearest = 0;
    for (var i = 1; i < dates.length; i++) {
      if (expense.day.daysSince(dates[i]).abs() <
          expense.day.daysSince(dates[nearest]).abs()) {
        nearest = i;
      }
    }
    final itemId = _uuid.v4();
    await _insertFixed(
      FixedItemsCompanion.insert(
        id: itemId,
        monthId: expense.monthId,
        seriesId: await _addSeries(
          rhythm: every == 1
              ? BillRhythm.monthly(dueDay)
              : BillRhythm(
                  BillRepeat.month,
                  every,
                  dates.isEmpty ? expense.day : dates[nearest],
                  dueDay: dueDay,
                ),
          memberId: expense.memberId,
        ),
        occurrence: Value(nearest + 1),
        name: name,
        categoryId: categoryId,
        planned: expense.amount,
        actual: Value(expense.amount),
        status: const Value(FixedStatus.paid),
        dueDate: Value(dates.isEmpty ? null : dates[nearest]),
        paidAt: Value(await _paidAtOf(expense)),
      ),
    );
    await deleteEntry(entryId);
    return FixedMove._(entryId, itemId);
  });

  Future<void> undoMoveToFixed(FixedMove move) => _db.transaction(() async {
    // Not with [deleteFixed], which would keep the bill for its next time.
    await _remove([move.itemId]);
    await restoreEntries([move._entryId]);
  });

  /// When a bill counts as paid that was logged as [expense]: on the day of the
  /// expense, also when that was entered later. It stays on the same side of a
  /// balance check, or the missing amount would change.
  Future<int> _paidAtOf(EntryRow expense) => paidAtOn(
    expense.day,
    monthId: expense.monthId,
    recordedAt: expense.createdAt,
  );

  /// The moment for something that was paid on [day] and entered at [recordedAt].
  Future<int> paidAtOn(
    Day day, {
    required String monthId,
    required int recordedAt,
  }) async {
    final check =
        await (_db.select(_db.balanceChecks)
              ..where((c) => c.monthId.equals(monthId) & c.deletedAt.isNull())
              ..orderBy([(c) => OrderingTerm.desc(c.checkedAt)])
              ..limit(1))
            .getSingleOrNull();
    final entered = DateTime.fromMillisecondsSinceEpoch(recordedAt);
    final at = Day.of(entered) == day
        ? recordedAt
        : DateTime(day.year, day.month, day.day, 12).millisecondsSinceEpoch;
    if (check == null) return at;
    final isBefore =
        day < check.day || (day == check.day && recordedAt <= check.checkedAt);
    return isBefore ? min(at, check.checkedAt) : max(at, check.checkedAt + 1);
  }

  /// Whether an expense can be turned into the payment of a bill. A bill has no
  /// place for what others owe of it, what came back, or the event it was for.
  Future<bool> mayPayBill(EntryRow expense) async =>
      expense.kind == EntryKind.expense &&
      expense.fromGoal == 0 &&
      !(await OccasionStore(_db).ids()).contains(expense.occasionId) &&
      await cameBackFor(expense.id) == 0 &&
      !await DebtStore(_db).isSplit(expense.id);

  /// Turns an expense into the payment of an open bill, because both were the
  /// same money. Returns null and changes nothing when they no longer fit, for
  /// example because the bill was ticked meanwhile.
  Future<PaidWithEntry?> payWithEntry({
    required String billId,
    required String entryId,
  }) => _db.transaction(() async {
    final bill = await fixedItem(billId);
    final expense = await entry(entryId);
    if (bill == null ||
        expense == null ||
        bill.monthId != expense.monthId ||
        bill.status != FixedStatus.open ||
        bill.fromGoal > 0 ||
        !await mayPayBill(expense)) {
      return null;
    }
    // On the same side of a balance check as the expense was, or the missing
    // amount would change.
    final paidAt = await _paidAtOf(expense);
    final removed = await deleteEntry(entryId);
    await markPaid(billId, actual: expense.amount, paidAt: paidAt);
    return PaidWithEntry._(billId, removed);
  });

  Future<void> undoPayWithEntry(PaidWithEntry undo) =>
      _db.transaction(() async {
        await markOpen(undo._billId);
        await restoreEntries(undo._entries);
      });

  Future<void> _writeFixed(String id, FixedItemsCompanion change) =>
      _db.transaction(() async {
        await (_db.update(_db.fixedItems)..where((i) => i.id.equals(id))).write(
          change.copyWith(updatedAt: Value(nowMillis())),
        );
        // Opening a skipped bill again takes the money of its goal once more.
        final item = await (_db.select(
          _db.fixedItems,
        )..where((i) => i.id.equals(id))).getSingle();
        if (item.goalId != null) {
          await GoalStore(_db).expectEnoughIn({item.goalId});
        }
      });

  // Everyday spending

  /// Income has no category and is never spending. With [toGoal] all of it is
  /// set aside at once. Of a bill that was split [amount] is only the user's own
  /// share, and [owed] holds what is lent or borrowed with it.
  /// Saves what was added on the home screen, with the ID it got there. False
  /// when that one was saved before, also if it was deleted since.
  Future<bool> addOnce(QuickEntry entry, {required MonthCalendar calendar}) =>
      _db.transaction(() async {
        final there = await (_db.select(
          _db.entries,
        )..where((e) => e.id.equals(entry.id))).getSingleOrNull();
        if (there != null) return false;
        final category =
            await (_db.select(_db.categories)
                  ..where((c) => c.id.equalsNullable(entry.categoryId)))
                .getSingleOrNull();
        await addEntry(
          id: entry.id,
          amount: entry.amount,
          day: entry.day,
          calendar: calendar,
          categoryId: category?.id,
          note: entry.note,
          recordedAt: entry.at,
          memberId: await _memberOf(entry.note),
        );
        return true;
      });

  /// Whom something from the home screen or a receipt is for, where nobody could
  /// choose.
  Future<String?> _memberOf(String note) async {
    final family = await MemberStore(_db).all();
    if (family.isEmpty) return null;
    final named = memberNamed(note, [
      for (final one in family) (id: one.id, name: one.name),
    ]);
    if (named != null || note.trim().isEmpty) return named;
    final before =
        await (_db.select(_db.entries)
              ..where(
                (e) =>
                    e.note.lower().equals(note.trim().toLowerCase()) &
                    e.kind.equalsValue(EntryKind.expense) &
                    e.deletedAt.isNull(),
              )
              ..orderBy([(e) => OrderingTerm.desc(e.createdAt)])
              ..limit(2))
            .get();
    final id = memberBefore([for (final one in before) one.memberId]);
    return family.any((one) => one.id == id) ? id : null;
  }

  /// Brings back the expense of a receipt that was taken back or deleted, because
  /// the same receipt was shared again since. False when it was never there.
  Future<bool> bringBack(String id, {required int sharedAt}) =>
      _db.transaction(() async {
        final there = await (_db.select(
          _db.entries,
        )..where((e) => e.id.equals(id))).getSingleOrNull();
        final deletedAt = there?.deletedAt;
        if (deletedAt == null || sharedAt <= deletedAt) return false;
        await restoreEntries([id]);
        return true;
      });

  Future<String> addEntry({
    String? id,
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    String? categoryId,
    EntryKind kind = EntryKind.expense,
    String note = '',
    int? recordedAt,
    String? goalId,
    int fromGoal = 0,
    String? toGoal,
    OccasionPlace? occasion,
    List<OwedPart> owed = const [],
    String? memberId,
  }) => _db.transaction(() async {
    final period = calendar.containing(day);
    await _ensureMonth(period);
    final entryId = id ?? _uuid.v4();
    await _db
        .into(_db.entries)
        .insert(
          EntriesCompanion.insert(
            id: entryId,
            monthId: period.id,
            kind: kind,
            amount: amount,
            day: day,
            categoryId: Value(categoryId),
            note: Value(note),
            createdAt: Value(recordedAt ?? nowMillis()),
            goalId: Value(fromGoal > 0 ? goalId : null),
            fromGoal: Value(fromGoal),
            memberId: Value(memberId),
          ),
        );
    if (occasion != null) await OccasionStore(_db).place([entryId], occasion);
    if (fromGoal > 0) await GoalStore(_db).expectEnoughIn({goalId});
    if (owed.isNotEmpty) {
      await DebtStore(_db).saveShares((await entry(entryId))!, owed);
    }
    if (toGoal != null) {
      await GoalStore(_db).addMove(
        toGoal,
        kind: GoalMoveKind.setAside,
        amount: amount,
        period: period,
        day: day,
        // The two belong together from now on.
        batchId: entryId,
      );
    }
    return entryId;
  });

  /// The money that was set aside from an income when it was entered.
  Future<GoalMoveRow?> moveOfIncome(String entryId) =>
      (_db.select(_db.goalMoves)
            ..where((m) => m.batchId.equals(entryId) & m.deletedAt.isNull()))
          .getSingleOrNull();

  Future<EntryRow?> entry(String id) => (_db.select(
    _db.entries,
  )..where((e) => e.id.equals(id) & e.deletedAt.isNull())).getSingleOrNull();

  /// The days of a month that something is saved in.
  Future<Period> periodOf(String monthId) async {
    final month = await (_db.select(
      _db.budgetMonths,
    )..where((m) => m.id.equals(monthId))).getSingle();
    return Period(month.startDay, month.endDay);
  }

  Future<FixedItemRow?> fixedItem(String id) => (_db.select(
    _db.fixedItems,
  )..where((i) => i.id.equals(id) & i.deletedAt.isNull())).getSingleOrNull();

  /// Changes an entry. Money that came back for it keeps the same category.
  /// Refuses an amount smaller than what already came back.
  /// Without [occasion] it stays with the one it has.
  ///
  /// [owed] is what others owe for it from now on. Null keeps that as it is,
  /// and only its day goes with the expense.
  Future<void> updateEntry(
    String id, {
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    required String? categoryId,
    required String note,
    String? goalId,
    int fromGoal = 0,
    OccasionPlace? occasion,
    List<OwedPart>? owed,
    Value<String?> memberId = const Value.absent(),
  }) => _db.transaction(() async {
    if (amount < await cameBackFor(id)) {
      throw const MoreCameBackException();
    }
    final period = calendar.containing(day);
    await _ensureMonth(period);
    await _writeEntry(
      id,
      EntriesCompanion(
        monthId: Value(period.id),
        amount: Value(amount),
        day: Value(day),
        categoryId: Value(categoryId),
        note: Value(note),
        goalId: Value(fromGoal > 0 ? goalId : null),
        fromGoal: Value(fromGoal),
        memberId: memberId,
      ),
    );
    if (occasion != null) await OccasionStore(_db).place([id], occasion);
    if (await entry(id) case final saved?) {
      await DebtStore(_db).saveShares(saved, owed);
    }
    await _shareMoneyBack(id);
    if (fromGoal > 0) await GoalStore(_db).expectEnoughIn({goalId});
    if (await moveOfIncome(id) case final move?) {
      await (_db.update(
        _db.goalMoves,
      )..where((m) => m.id.equals(move.id))).write(
        GoalMovesCompanion(
          amount: Value(amount),
          monthId: Value(period.id),
          day: Value(day),
          updatedAt: Value(nowMillis()),
        ),
      );
      await GoalStore(_db).expectEnoughIn({move.goalId});
    }
    await (_db.update(_db.entries)..where((e) => e.refersTo.equals(id))).write(
      EntriesCompanion(
        categoryId: Value(categoryId),
        memberId: memberId,
        updatedAt: Value(nowMillis()),
      ),
    );
  });

  /// The other expenses that probably belong in the new category too, after an
  /// expense was saved. [before] is how it was until then. See [othersToMove].
  Future<List<String>> othersLike(EntryRow before) => _db.transaction(() async {
    final after = await entry(before.id);
    if (after == null || after.kind != EntryKind.expense) return const [];
    // Read here, because what suggestions work with may be a moment old.
    final month =
        await (_db.select(_db.entries)..where(
              (e) =>
                  e.monthId.equals(after.monthId) &
                  e.kind.equalsValue(EntryKind.expense) &
                  e.deletedAt.isNull(),
            ))
            .get();
    final occasions = await OccasionStore(_db).ids();
    PastExpense past(EntryRow row) => _pastExpense(row, occasions);
    return othersToMove(
      month.map(past),
      before: past(before),
      after: past(after),
      unsorted: {for (final key in unsortedCategories) 'builtin-$key'},
    );
  });

  static PastExpense _pastExpense(EntryRow row, Set<String> occasions) =>
      PastExpense(
        id: row.id,
        monthId: row.monthId,
        day: row.day,
        amount: row.amount,
        note: row.note,
        categoryId: row.categoryId,
        fromGoal: row.fromGoal,
        isForOccasion: occasions.contains(row.occasionId),
      );

  /// Moves expenses to another category, and money that came back for them with
  /// them, whichever month it came in. Changes nothing else. Returns what is
  /// needed to undo it.
  Future<CategoryMove> moveToCategory(
    Iterable<String> expenseIds,
    String categoryId,
  ) => _db.transaction(() async {
    final before = <String, String?>{};
    for (final id in expenseIds.toSet()) {
      final expense = await entry(id);
      if (expense == null ||
          expense.kind != EntryKind.expense ||
          expense.categoryId == categoryId) {
        continue;
      }
      before[id] = expense.categoryId;
      await _setCategory(id, categoryId);
    }
    return CategoryMove._(categoryId, before);
  });

  Future<void> undoMove(CategoryMove move) => _db.transaction(() async {
    final categories = await (_db.select(
      _db.categories,
    )..where((c) => c.deletedAt.isNull())).get();
    final known = {null, for (final category in categories) category.id};
    for (final MapEntry(key: id, value: old) in move._before.entries) {
      final expense = await (_db.select(
        _db.entries,
      )..where((e) => e.id.equals(id))).getSingleOrNull();
      // A choice made since then is not part of what is being undone, and
      // nothing goes back to a category that was deleted since then.
      if (expense?.categoryId != move._to || !known.contains(old)) continue;
      await _setCategory(id, old);
    }
  });

  /// Money that came back always has the category of its expense. Removed
  /// entries change too, because Undo can still bring them back.
  Future<void> _setCategory(String expenseId, String? categoryId) =>
      (_db.update(_db.entries)..where(
            (e) => e.id.equals(expenseId) | e.refersTo.equals(expenseId),
          ))
          .write(
            EntriesCompanion(
              categoryId: Value(categoryId),
              updatedAt: Value(nowMillis()),
            ),
          );

  /// Money that came back for an expense, in the order it was entered.
  Future<List<EntryRow>> moneyBackFor(String expenseId) =>
      (_db.select(_db.entries)
            ..where((e) => e.refersTo.equals(expenseId) & e.deletedAt.isNull())
            ..orderBy([(e) => OrderingTerm.asc(e.rowId)]))
          .get();

  /// How much of an expense has already come back, without [except].
  Future<int> cameBackFor(String expenseId, {String? except}) async {
    final rows = await (_db.select(
      _db.entries,
    )..where((e) => e.refersTo.equals(expenseId) & e.deletedAt.isNull())).get();
    return rows
        .where((e) => e.id != except)
        .fold<int>(0, (sum, e) => sum + e.amount);
  }

  /// Saves money that came back for an expense, or changes [id]. It counts on
  /// the day it came, so a finished month never changes. Never more than the
  /// expense itself. A new one is recorded now, unless [recordedAt] says that it
  /// came earlier.
  Future<String> saveMoneyBack({
    required String expenseId,
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    String? id,
    int? recordedAt,
  }) => _db.transaction(() async {
    final expense = await entry(expenseId);
    if (expense == null || expense.kind != EntryKind.expense) {
      throw StateError('No such expense');
    }
    if (amount + await cameBackFor(expenseId, except: id) > expense.amount) {
      throw const MoreCameBackException();
    }
    final period = calendar.containing(day);
    await _ensureMonth(period);
    if (id != null) {
      await _writeEntry(
        id,
        EntriesCompanion(
          monthId: Value(period.id),
          amount: Value(amount),
          day: Value(day),
        ),
      );
      await _shareMoneyBack(expenseId);
      await GoalStore(_db).expectEnoughIn({expense.goalId});
      return id;
    }
    final newId = _uuid.v4();
    await _db
        .into(_db.entries)
        .insert(
          EntriesCompanion.insert(
            id: newId,
            monthId: period.id,
            kind: EntryKind.moneyBack,
            amount: amount,
            day: day,
            categoryId: Value(expense.categoryId),
            note: Value(expense.note),
            memberId: Value(expense.memberId),
            refersTo: Value(expenseId),
            createdAt: Value(recordedAt ?? nowMillis()),
          ),
        );
    await _shareMoneyBack(expenseId);
    return newId;
  });

  /// Money that comes back for a purchase from a goal returns to the goal
  /// first, up to what the goal paid.
  Future<void> _shareMoneyBack(String expenseId) async {
    final expense = await (_db.select(
      _db.entries,
    )..where((e) => e.id.equals(expenseId))).getSingle();
    var left = expense.fromGoal;
    final back =
        await (_db.select(_db.entries)
              ..where(
                (e) => e.refersTo.equals(expenseId) & e.deletedAt.isNull(),
              )
              ..orderBy([
                (e) => OrderingTerm.asc(e.day),
                (e) => OrderingTerm.asc(e.rowId),
              ]))
            .get();
    for (final row in back) {
      final share = min(left, row.amount);
      left -= share;
      if (row.fromGoal != share || row.goalId != expense.goalId) {
        await _writeEntry(
          row.id,
          EntriesCompanion(
            goalId: Value(expense.goalId),
            fromGoal: Value(share),
          ),
        );
      }
    }
  }

  /// Deletes an entry together with money that came back for it, and with what
  /// others owe for it, which would make no sense alone. Returns everything to
  /// restore for Undo.
  Future<List<String>> deleteEntry(String id) => _db.transaction(() async {
    final rows =
        await (_db.select(_db.entries)..where(
              (e) =>
                  (e.id.equals(id) | e.refersTo.equals(id)) &
                  e.deletedAt.isNull(),
            ))
            .get();
    final now = Value(nowMillis());
    for (final row in rows) {
      await _writeEntry(row.id, EntriesCompanion(deletedAt: now));
    }
    await DebtStore(_db).removeShares(id, at: now.value);
    // Money set aside from an income goes with it, at the same moment, which is
    // how Undo finds it again.
    if (await moveOfIncome(id) case final move?) {
      await (_db.update(_db.goalMoves)..where((m) => m.id.equals(move.id)))
          .write(GoalMovesCompanion(deletedAt: now, updatedAt: now));
      await GoalStore(_db).expectEnoughIn({move.goalId});
    }
    // Without the money that came back, the goal may have paid too much.
    if (rows.length == 1 && rows.single.kind == EntryKind.moneyBack) {
      await _shareMoneyBack(rows.single.refersTo!);
      await GoalStore(_db).expectEnoughIn({rows.single.goalId});
    }
    return [for (final row in rows) row.id];
  });

  /// Refuses when more would have come back than was spent, because the expense
  /// was changed since.
  Future<void> restoreEntries(List<String> ids) => _db.transaction(() async {
    for (final id in ids) {
      final row = await (_db.select(
        _db.entries,
      )..where((e) => e.id.equals(id))).getSingle();
      if (row.deletedAt case final deletedAt?) {
        await (_db.update(_db.goalMoves)..where(
              (m) => m.batchId.equals(id) & m.deletedAt.equals(deletedAt),
            ))
            .write(
              GoalMovesCompanion(
                deletedAt: const Value(null),
                updatedAt: Value(nowMillis()),
              ),
            );
        await DebtStore(_db).restoreShares(id, removedAt: deletedAt);
      }
      await _writeEntry(id, const EntriesCompanion(deletedAt: Value(null)));
    }
    final rows = await (_db.select(
      _db.entries,
    )..where((e) => e.id.isIn(ids))).get();
    if (rows.length == 1 && rows.single.kind == EntryKind.moneyBack) {
      final expenseId = rows.single.refersTo!;
      final spent = (await entry(expenseId))?.amount ?? 0;
      if (await cameBackFor(expenseId) > spent) {
        throw const MoreCameBackException();
      }
      await _shareMoneyBack(expenseId);
    }
    final goals = GoalStore(_db);
    await goals.bringBack({
      for (final row in rows) row.goalId,
      for (final id in ids) (await moveOfIncome(id))?.goalId,
    });
    await goals.expectEnoughIn({for (final row in rows) row.goalId});
  });

  // Balance checks

  /// Records what the user really has, together with bills and salary they say
  /// were already settled: just now, unless [paidAt] or [arrivedAt] knows better.
  /// Returns what is needed to undo it.
  Future<BalanceUndo> checkBalance({
    required Period period,
    required Day day,
    required int inHand,
    Set<String> alsoPaid = const {},
    Map<String, int> paidAt = const {},
    bool salaryArrived = false,
    int? arrivedAt,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    final now = nowMillis();
    final month = await (_db.select(
      _db.budgetMonths,
    )..where((m) => m.id.equals(period.id))).getSingle();
    for (final id in alsoPaid) {
      await markPaid(id, paidAt: paidAt[id] ?? now);
    }
    if (salaryArrived) {
      await _writeMonth(
        period,
        BudgetMonthsCompanion(
          salaryState: const Value(SalaryState.received),
          salaryReceivedAt: Value(arrivedAt ?? now),
        ),
      );
    }
    final id = _uuid.v4();
    await _db
        .into(_db.balanceChecks)
        .insert(
          BalanceChecksCompanion.insert(
            id: id,
            monthId: period.id,
            day: day,
            checkedAt: now,
            inHand: inHand,
          ),
        );
    return BalanceUndo._(id, alsoPaid, salaryArrived ? month : null);
  });

  Future<void> undoBalance(BalanceUndo undo) => _db.transaction(() async {
    await _writeCheck(undo._id, Value(nowMillis()));
    for (final id in undo._paid) {
      await markOpen(id);
    }
    if (undo._month case final month?) {
      await (_db.update(
        _db.budgetMonths,
      )..where((m) => m.id.equals(month.id))).write(
        BudgetMonthsCompanion(
          salaryState: Value(month.salaryState),
          salaryReceivedAt: Value(month.salaryReceivedAt),
          updatedAt: Value(nowMillis()),
        ),
      );
    }
  });

  /// Forgets every check of a month, so that only what is recorded counts.
  Future<List<String>> removeChecks(Period period) => _db.transaction(() async {
    final rows = await (_db.select(
      _db.balanceChecks,
    )..where((c) => c.monthId.equals(period.id) & c.deletedAt.isNull())).get();
    for (final row in rows) {
      await _writeCheck(row.id, Value(nowMillis()));
    }
    return [for (final row in rows) row.id];
  });

  Future<void> restoreChecks(List<String> ids) => _db.transaction(() async {
    for (final id in ids) {
      await _writeCheck(id, const Value(null));
    }
  });

  Future<void> _writeCheck(String id, Value<int?> deletedAt) =>
      (_db.update(_db.balanceChecks)..where((c) => c.id.equals(id))).write(
        BalanceChecksCompanion(
          deletedAt: deletedAt,
          updatedAt: Value(nowMillis()),
        ),
      );

  Future<void> _writeEntry(String id, EntriesCompanion change) =>
      (_db.update(_db.entries)..where((e) => e.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );

  // Shared

  /// Makes the row of a month when something is first saved in it.
  Future<void> ensureMonth(Period period) => _ensureMonth(period);

  Future<void> _ensureMonth(Period period) => _db
      .into(_db.budgetMonths)
      .insert(
        BudgetMonthsCompanion.insert(
          id: period.id,
          startDay: period.start,
          endDay: period.end,
        ),
        mode: InsertMode.insertOrIgnore,
      );

  Stream<T> _reload<T>(
    List<ResultSetImplementation<Table, Object?>> tables,
    Future<T> Function() load,
  ) => reloading(_db, tables, load);
}
