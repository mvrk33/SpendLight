import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/bill_habits.dart';
import '../../domain/calendar.dart';
import '../../domain/copy_plan.dart';
import '../../domain/debts.dart';
import '../../domain/models.dart';
import '../../domain/month_range.dart';
import '../../domain/month_rules.dart';
import '../../domain/note_key.dart';
import '../../domain/note_memory.dart';
import '../../domain/occasions.dart';
import '../../domain/reminder_plan.dart';
import '../../domain/spending_history.dart';
import '../../domain/what_it_leaves.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';
import '../db/tables.dart' show nowMillis;
import 'debt_store.dart';
import 'goal_store.dart';
import 'occasion_store.dart';
import 'settings_store.dart';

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
    this.copySources = const [],
    this.salaryReceivedAt,
    this.check,
    this.nextCheck,
    this.cameBack = const {},
    this.goalMoves = const [],
    this.debtMoves = const [],
    this.goalAmount,
    this.limits = const {},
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
    for (final entry in entries) {
      for (final day in [
        entry.day,
        Day.of(DateTime.fromMillisecondsSinceEpoch(entry.createdAt)),
      ]) {
        if (day > last && day <= today) last = day;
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
  bool get needsSetup => !isSetUp && fixed.isEmpty && copySources.isNotEmpty;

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
  }) => MonthSummary.of(
    input(
      adding: adding,
      carryIn: carryIn,
      setAside: setAside,
      trying: trying,
      lending: lending,
      without: without,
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
    required this.before,
    required this.months,
    required this.calendar,
  });

  /// Every open bill, in any month.
  final List<ReminderBill> saved;

  /// The latest earlier month with bills.
  final ReminderMonth? before;

  /// This month and the next two.
  final List<ReminderMonth> months;
  final MonthCalendar calendar;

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
  );

  final List<String> _goalMoves;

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
  );

  final MonthCalendar _calendar;
  final Period _now;

  /// The month in progress, with its new end.
  final Period month;

  /// Bills that fall once more in the longer month.
  final List<ExtraPayment> extra;
  final List<FixedItemRow> _dropped;
}

final class ExtraPayment {
  const ExtraPayment._(this._item, this._occurrence, this.date);

  final FixedItemRow _item;
  final int _occurrence;
  final Day date;

  String get name => _item.name;
  int get amount => _item.planned;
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
              ..where((i) => i.monthId.isIn(ids) & i.deletedAt.isNull())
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
    final withBills =
        await (_db.selectOnly(_db.budgetMonths, distinct: true)
              ..join([
                innerJoin(
                  _db.fixedItems,
                  _db.fixedItems.monthId.equalsExp(_db.budgetMonths.id) &
                      _db.fixedItems.deletedAt.isNull(),
                  useColumns: false,
                ),
              ])
              ..addColumns([_db.budgetMonths.startDay, _db.budgetMonths.endDay])
              ..where(_db.budgetMonths.id.isSmallerThanValue(last.id))
              ..orderBy([OrderingTerm.desc(_db.budgetMonths.id)]))
            .map(
              (row) => Period(
                row.readWithConverter(_db.budgetMonths.startDay)!,
                row.readWithConverter(_db.budgetMonths.endDay)!,
              ),
            )
            .get();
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
      final limits = <String, int>{};
      for (final limit in limitRows) {
        if (!applies(limit.fromMonth)) continue;
        final amount = limit.amount;
        amount == null
            ? limits.remove(limit.subject)
            : limits[limit.subject] = amount;
      }
      loaded.add(
        MonthData(
          period: month == null ? period : Period(month.startDay, month.endDay),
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
          copySources: [
            for (final source in withBills)
              if (source.id.compareTo(id) < 0) source,
          ],
          salary:
              month?.salaryOverride ??
              rates.where((r) => applies(r.fromMonth)).lastOrNull?.amount,
          salaryState: month?.salaryState ?? SalaryState.expected,
          fixed: fixed[id] ?? const [],
          entries: entries[id] ?? const [],
          categories: categories,
        ),
      );
    }
    return loaded.sublist(loaded.length - count);
  }

  /// The six months that end with [last] and the one before them, to compare
  /// with.
  Stream<InsightsData> watchInsights(Period last, MonthCalendar calendar) =>
      _reload(
        [
          _db.budgetMonths,
          _db.salaryRates,
          _db.fixedItems,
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
          'AND x.deleted_at IS NULL) OR '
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

  /// Differs after every change to a month before [now]. A sum rather than the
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
    required List<({String name, String categoryId, int planned, int? dueDay})>
    bills,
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
      );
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

  Future<List<CopySource>> copySources(Period from) async {
    final rows =
        await (_db.select(_db.fixedItems).join([
                innerJoin(
                  _db.fixedSeries,
                  _db.fixedSeries.id.equalsExp(_db.fixedItems.seriesId),
                ),
              ])
              ..where(
                _db.fixedItems.monthId.equals(from.id) &
                    _db.fixedItems.deletedAt.isNull(),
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
    return [
      for (final row in rows)
        () {
          final item = row.readTable(_db.fixedItems);
          final series = row.readTable(_db.fixedSeries);
          return CopySource(
            seriesId: series.id,
            name: item.name,
            planned: item.planned,
            actual: item.status == FixedStatus.paid ? item.actual : null,
            categoryId: item.categoryId,
            dueDay: series.dueDay,
            lastDay: series.lastDay,
            reminder: series.reminder,
          );
        }(),
    ];
  }

  /// How the bills were paid in the 13 months before [to], by series and newest
  /// first. Payments with goal money are left out, and of two in one long month
  /// the second one.
  ///
  /// Empty unless [from] is the latest month with bills. Whoever copies an older
  /// month wants that one, not what came after it.
  Future<Map<String, List<BillPayment>>> billPayments({
    required Period from,
    required Period to,
    required MonthCalendar calendar,
  }) => _db.transaction(() async {
    final latest =
        await (_db.selectOnly(_db.fixedItems)
              ..addColumns([_db.fixedItems.monthId])
              ..where(
                _db.fixedItems.deletedAt.isNull() &
                    _db.fixedItems.monthId.isSmallerThanValue(to.id),
              )
              ..orderBy([OrderingTerm.desc(_db.fixedItems.monthId)])
              ..limit(1))
            .getSingleOrNull();
    if (latest?.read(_db.fixedItems.monthId) != from.id) return const {};
    final rows =
        await (_db.select(_db.fixedItems).join([
                innerJoin(
                  _db.budgetMonths,
                  _db.budgetMonths.id.equalsExp(_db.fixedItems.monthId),
                ),
              ])
              ..where(
                _db.fixedItems.deletedAt.isNull() &
                    _db.fixedItems.status.equalsValue(FixedStatus.paid) &
                    _db.fixedItems.fromGoal.equals(0) &
                    _db.fixedItems.occurrence.equals(1) &
                    _db.fixedItems.monthId.isSmallerThanValue(to.id) &
                    _db.fixedItems.monthId.isBiggerOrEqualValue(
                      calendar.step(to, -13).id,
                    ),
              )
              ..orderBy([OrderingTerm.desc(_db.fixedItems.monthId)]))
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
  /// nothing. [newBills] were no fixed expenses before. Returns what is needed
  /// to undo it.
  Future<MonthStart> startMonth({
    required Period period,
    required List<({CopyRow row, int planned})> copy,
    List<NewBill> newBills = const [],
    ({int decidedOn, int carryIn})? carry,
    Map<String, int> setAside = const {},
    Day? today,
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
          dueDay: bill.dueDay,
          lastDay: bill.lastDay,
          reminder: bill.reminder,
        ),
        name: bill.name,
        categoryId: bill.categoryId,
        planned: bill.planned,
        dueDates: bill.dueDates,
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
          ),
    ];
    return MonthStart._(before, batchId, added, carry != null, moves);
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

  /// A null [decidedOn] makes it undecided again. With [toGoal] the leftover is
  /// brought over and set aside there, and the move is returned for Undo.
  Future<String?> decideCarry(
    Period period, {
    required int? decidedOn,
    required int carryIn,
    String? toGoal,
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
              sources: await copySources(period),
            );
          }

          final before =
              await (_db.selectOnly(_db.fixedItems)
                    ..addColumns([_db.fixedItems.monthId])
                    ..where(
                      _db.fixedItems.deletedAt.isNull() &
                          _db.fixedItems.monthId.isSmallerThanValue(now.id),
                    )
                    ..orderBy([OrderingTerm.desc(_db.fixedItems.monthId)])
                    ..limit(1))
                  .getSingleOrNull();
          final beforeId = before?.read(_db.fixedItems.monthId);
          final beforeRow = beforeId == null
              ? null
              : await (_db.select(
                  _db.budgetMonths,
                )..where((m) => m.id.equals(beforeId))).getSingle();
          return ReminderInput(
            saved: await _reminderBills(
              _db.fixedItems.status.equalsValue(FixedStatus.open),
            ),
            before: beforeRow == null
                ? null
                : await month(Period(beforeRow.startDay, beforeRow.endDay)),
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
    ])..where(_db.fixedItems.deletedAt.isNull() & filter)).get())
      ReminderBill(
        seriesId: row.readTable(_db.fixedItems).seriesId,
        name: row.readTable(_db.fixedItems).name,
        planned: row.readTable(_db.fixedItems).planned,
        dueDate: row.readTable(_db.fixedItems).dueDate,
        reminder: row.readTable(_db.fixedSeries).reminder,
        isOpen: row.readTable(_db.fixedItems).status == FixedStatus.open,
      ),
  ];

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
          'OR EXISTS(SELECT 1 FROM fixed_items i '
          'WHERE i.month_id = m.id AND i.deleted_at IS NULL) '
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
    final bySeries = <String, List<FixedItemRow>>{};
    for (final item in items) {
      (bySeries[item.seriesId] ??= []).add(item);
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
      for (var i = model.occurrence; i < dates.length; i++) {
        extra.add(ExtraPayment._(model, i + 1, dates[i]!));
      }
      dropped.addAll(
        group.where((i) => i.occurrence > 1 && isOutside(i.dueDate)),
      );
    }
    return StartDayAllowed._(changed, now, next, extra, dropped);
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

    // Later months hold only removed rows. They were saved with the old dates,
    // so they go, and are made again with the right ones when needed.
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
    for (final payment in plan.extra) {
      await _insertFixed(
        FixedItemsCompanion.insert(
          id: _uuid.v4(),
          monthId: plan.month.id,
          seriesId: payment._item.seriesId,
          occurrence: Value(payment._occurrence),
          name: payment._item.name,
          categoryId: payment._item.categoryId,
          planned: payment._item.planned,
          dueDate: Value(payment.date),
        ),
      );
    }
    await SettingsStore(_db).setCalendar(plan._calendar);
    return plan;
  });

  Future<List<FixedItemRow>> _liveItems(String monthId) => (_db.select(
    _db.fixedItems,
  )..where((i) => i.monthId.equals(monthId) & i.deletedAt.isNull())).get();

  /// Adds an item, or brings back one that was removed, with new values.
  Future<void> _insertFixed(FixedItemsCompanion item) => _db
      .into(_db.fixedItems)
      .insert(
        item,
        onConflict: DoUpdate(
          (_) => item.copyWith(
            id: const Value.absent(),
            status: const Value(FixedStatus.open),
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
    Day? lastDay,
    BillReminder reminder = BillReminder.toPay,
    String? goalId,
    int fromGoal = 0,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    final seriesId = await _addSeries(
      dueDay: dueDay,
      lastDay: lastDay,
      reminder: reminder,
    );
    final dates = paymentsIn(
      period,
      calendar: calendar,
      dueDay: dueDay,
      lastDay: lastDay,
    );
    String? first;
    for (final (index, date) in (dates.isEmpty ? [null] : dates).indexed) {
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
    if (fromGoal > 0) await GoalStore(_db).expectEnoughIn({goalId});
    return first!;
  });

  Future<String> _addSeries({
    int? dueDay,
    Day? lastDay,
    BillReminder reminder = BillReminder.toPay,
  }) async {
    final id = _uuid.v4();
    await _db
        .into(_db.fixedSeries)
        .insert(
          FixedSeriesCompanion.insert(
            id: id,
            dueDay: Value(dueDay),
            lastDay: Value(lastDay),
            reminder: Value(reminder),
          ),
        );
    return id;
  }

  Future<FixedSeriesRow> seriesOf(FixedItemRow item) => (_db.select(
    _db.fixedSeries,
  )..where((s) => s.id.equals(item.seriesId))).getSingle();

  /// Changes this month only. The due day and last month belong to the expense
  /// itself, so they also apply to later copies, but never to other saved
  /// months.
  Future<void> updateFixed(
    FixedItemRow item, {
    required MonthCalendar calendar,
    required String name,
    required int planned,
    required String categoryId,
    required int? dueDay,
    required Day? lastDay,
    BillReminder? reminder,
    String? goalId,
    int fromGoal = 0,
    FixedStatus? status,
    int? actual,
    int? paidAt,
  }) => _db.transaction(() async {
    final series = await seriesOf(item);
    if (dueDay != series.dueDay ||
        lastDay != series.lastDay ||
        (reminder ?? series.reminder) != series.reminder) {
      await (_db.update(
        _db.fixedSeries,
      )..where((s) => s.id.equals(item.seriesId))).write(
        FixedSeriesCompanion(
          dueDay: Value(dueDay),
          lastDay: Value(lastDay),
          reminder: Value.absentIfNull(reminder),
          updatedAt: Value(nowMillis()),
        ),
      );
    }
    if (dueDay != series.dueDay) {
      // The month the item is in, whichever one is on the screen.
      final month = await (_db.select(
        _db.budgetMonths,
      )..where((m) => m.id.equals(item.monthId))).getSingle();
      final dates = dueDay == null
          ? const <Day>[]
          : calendar.dueDatesIn(Period(month.startDay, month.endDay), dueDay);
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
  });

  /// [paidAt] is now unless it is known to have been earlier.
  Future<void> markPaid(String id, {int? actual, int? paidAt}) => _writeFixed(
    id,
    FixedItemsCompanion(
      status: const Value(FixedStatus.paid),
      actual: Value(actual),
      paidAt: Value(paidAt ?? nowMillis()),
    ),
  );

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

  Future<void> deleteFixed(String id) =>
      _writeFixed(id, FixedItemsCompanion(deletedAt: Value(nowMillis())));

  Future<void> restoreFixed(String id) =>
      _writeFixed(id, const FixedItemsCompanion(deletedAt: Value(null)));

  /// Removes a paid item from the fixed list without losing the payment.
  Future<void> moveFixedToSpending(FixedItemRow item, Day day) =>
      _db.transaction(() async {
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
                  goalId: Value(item.goalId),
                  fromGoal: Value(min(item.fromGoal, amount)),
                  createdAt: Value(item.paidAt ?? nowMillis()),
                ),
              );
        }
        await deleteFixed(item.id);
      });

  /// Makes a paid fixed expense out of an expense, the reverse of
  /// [moveFixedToSpending]. What is left stays the same.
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
  }) => _db.transaction(() async {
    final expense = await entry(entryId);
    final categoryId = expense?.categoryId;
    if (expense == null ||
        expense.kind != EntryKind.expense ||
        categoryId == null ||
        expense.fromGoal > 0 ||
        expense.occasionId != null ||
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
        seriesId: await _addSeries(dueDay: dueDay),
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
    await deleteFixed(move.itemId);
    await restoreEntries([move._entryId]);
  });

  /// When a bill counts as paid that was logged as [expense]: on the day of the
  /// expense, also when that was entered later. It stays on the same side of a
  /// balance check, or the missing amount would change.
  Future<int> _paidAtOf(EntryRow expense) async {
    final check =
        await (_db.select(_db.balanceChecks)
              ..where(
                (c) => c.monthId.equals(expense.monthId) & c.deletedAt.isNull(),
              )
              ..orderBy([(c) => OrderingTerm.desc(c.checkedAt)])
              ..limit(1))
            .getSingleOrNull();
    final Day(:year, :month, :day) = expense.day;
    final entered = DateTime.fromMillisecondsSinceEpoch(expense.createdAt);
    final at = Day.of(entered) == expense.day
        ? expense.createdAt
        : DateTime(year, month, day, 12).millisecondsSinceEpoch;
    if (check == null) return at;
    final isBefore =
        expense.day < check.day ||
        (expense.day == check.day && expense.createdAt <= check.checkedAt);
    return isBefore ? min(at, check.checkedAt) : max(at, check.checkedAt + 1);
  }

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
        expense.kind != EntryKind.expense ||
        bill.fromGoal > 0 ||
        expense.fromGoal > 0 ||
        expense.occasionId != null ||
        await cameBackFor(entryId) > 0 ||
        await DebtStore(_db).isSplit(entryId)) {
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
  Future<String> addEntry({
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
  }) => _db.transaction(() async {
    final period = calendar.containing(day);
    await _ensureMonth(period);
    final id = _uuid.v4();
    await _db
        .into(_db.entries)
        .insert(
          EntriesCompanion.insert(
            id: id,
            monthId: period.id,
            kind: kind,
            amount: amount,
            day: day,
            categoryId: Value(categoryId),
            note: Value(note),
            createdAt: Value(recordedAt ?? nowMillis()),
            goalId: Value(fromGoal > 0 ? goalId : null),
            fromGoal: Value(fromGoal),
          ),
        );
    if (occasion != null) await OccasionStore(_db).place([id], occasion);
    if (fromGoal > 0) await GoalStore(_db).expectEnoughIn({goalId});
    if (owed.isNotEmpty) {
      await DebtStore(_db).saveShares((await entry(id))!, owed);
    }
    if (toGoal != null) {
      await GoalStore(_db).addMove(
        toGoal,
        kind: GoalMoveKind.setAside,
        amount: amount,
        period: period,
        day: day,
        // The two belong together from now on.
        batchId: id,
      );
    }
    return id;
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
    return othersToMove(
      month.map(_pastExpense),
      before: _pastExpense(before),
      after: _pastExpense(after),
      unsorted: {for (final key in unsortedCategories) 'builtin-$key'},
    );
  });

  static PastExpense _pastExpense(EntryRow row) => PastExpense(
    id: row.id,
    monthId: row.monthId,
    day: row.day,
    amount: row.amount,
    note: row.note,
    categoryId: row.categoryId,
    fromGoal: row.fromGoal,
    isForOccasion: row.occasionId != null,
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
  /// expense itself.
  Future<String> saveMoneyBack({
    required String expenseId,
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    String? id,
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
            refersTo: Value(expenseId),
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
      await _shareMoneyBack(rows.single.refersTo!);
    }
    await GoalStore(_db).expectEnoughIn({for (final row in rows) row.goalId});
  });

  // Balance checks

  /// Records what the user really has, together with bills and salary they say
  /// were already settled. Returns what is needed to undo it.
  Future<BalanceUndo> checkBalance({
    required Period period,
    required Day day,
    required int inHand,
    Set<String> alsoPaid = const {},
    bool salaryArrived = false,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    final now = nowMillis();
    final month = await (_db.select(
      _db.budgetMonths,
    )..where((m) => m.id.equals(period.id))).getSingle();
    for (final id in alsoPaid) {
      await markPaid(id, paidAt: now);
    }
    if (salaryArrived) {
      await _writeMonth(
        period,
        BudgetMonthsCompanion(
          salaryState: const Value(SalaryState.received),
          salaryReceivedAt: Value(now),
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
