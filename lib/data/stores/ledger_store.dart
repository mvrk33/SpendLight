import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/calendar.dart';
import '../../domain/copy_plan.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show nowMillis;
import 'settings_store.dart';

/// Everything saved for one month.
final class MonthData {
  const MonthData({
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
    final left = before.summary(today).left;
    final decidedOn = carryDecidedOn;
    if (decidedOn == null) return left == 0 ? null : left;
    return left == decidedOn ? null : left;
  }

  /// With [adding] and [carryIn], shows what the month would look like before
  /// anything is saved.
  MonthSummary summary(
    Day today, {
    List<FixedItem> adding = const [],
    int? carryIn,
  }) => MonthSummary.of(
    input(adding: adding, carryIn: carryIn),
    today: today,
  );

  MonthInput input({
    List<FixedItem> adding = const [],
    int? carryIn,
    Set<String> alsoPaid = const {},
    bool salaryArrived = false,
  }) => MonthInput(
    period: period,
    salary: salary,
    salaryState: salaryArrived ? SalaryState.received : salaryState,
    salaryReceivedAt: salaryReceivedAt,
    carryIn: carryIn ?? this.carryIn,
    previous: switch (previous) {
      final before? => PreviousMonth(
        fixed: before.input(alsoPaid: alsoPaid).fixed,
        salary: before.salary ?? 0,
        salaryReceivedAt: before.salaryState == SalaryState.received
            ? before.salaryReceivedAt ?? 0
            : 0,
        isInCarry:
            this.carryIn != 0 &&
            carryDecidedOn == before.summary(period.start).left,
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
    fixed: [
      ...adding,
      for (final item in fixed)
        FixedItem(
          id: item.id,
          name: item.name,
          planned: item.planned,
          actual: item.actual,
          status: alsoPaid.contains(item.id) ? FixedStatus.paid : item.status,
          paidAt: item.paidAt,
          categoryId: item.categoryId,
          bucket: _bucketOf(item.categoryId),
        ),
    ],
    entries: [
      for (final entry in entries)
        Entry(
          id: entry.id,
          kind: entry.kind,
          amount: entry.amount,
          day: entry.day,
          categoryId: entry.categoryId,
          bucket: _bucketOf(entry.categoryId),
          recordedAt: entry.createdAt,
        ),
    ],
  );
}

/// What [LedgerStore.undoStart] needs to take a new month back.
final class MonthStart {
  const MonthStart._(this._before, this._batchId, this.added, this._setCarry);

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

/// What [LedgerStore.undoBalance] needs.
final class BalanceUndo {
  const BalanceUndo._(this._id, this._paid, this._month);

  final String _id;
  final Set<String> _paid;
  final MonthRow? _month;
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
        'OR EXISTS(SELECT 1 FROM entries WHERE deleted_at IS NULL) AS found',
        readsFrom: {
          _db.salaryRates,
          _db.budgetMonths,
          _db.fixedItems,
          _db.entries,
        },
      )
      .map((row) => row.read<int>('found') == 1);

  Future<MonthData> _loadMonth(
    Period period,
    MonthCalendar calendar, {
    bool withPrevious = true,
  }) => _db.transaction(() async {
    final month = await (_db.select(
      _db.budgetMonths,
    )..where((m) => m.id.equals(period.id))).getSingleOrNull();
    final rate =
        await (_db.select(_db.salaryRates)
              ..where(
                (r) =>
                    r.deletedAt.isNull() &
                    r.fromMonth.isSmallerOrEqualValue(period.id),
              )
              ..orderBy([(r) => OrderingTerm.desc(r.fromMonth)])
              ..limit(1))
            .getSingleOrNull();
    final fixed =
        await (_db.select(_db.fixedItems)
              ..where((i) => i.monthId.equals(period.id) & i.deletedAt.isNull())
              ..orderBy([
                (i) =>
                    OrderingTerm(expression: i.dueDate, nulls: NullsOrder.last),
                (i) => OrderingTerm.asc(i.createdAt),
                // Copies share one time, so keep the order they were added in.
                (i) => OrderingTerm.asc(i.rowId),
              ]))
            .get();
    final entries =
        await (_db.select(_db.entries)
              ..where((e) => e.monthId.equals(period.id) & e.deletedAt.isNull())
              ..orderBy([
                (e) => OrderingTerm.desc(e.day),
                (e) => OrderingTerm.desc(e.createdAt),
                (e) => OrderingTerm.desc(e.rowId),
              ]))
            .get();
    final categories = await _db.select(_db.categories).get();
    final check =
        await (_db.select(_db.balanceChecks)
              ..where((c) => c.monthId.equals(period.id) & c.deletedAt.isNull())
              ..orderBy([(c) => OrderingTerm.desc(c.checkedAt)])
              ..limit(1))
            .getSingleOrNull();
    BalanceCheckRow? nextCheck;
    if (withPrevious) {
      nextCheck =
          await (_db.select(_db.balanceChecks)
                ..where(
                  (c) =>
                      c.monthId.equals(calendar.after(period).id) &
                      c.deletedAt.isNull(),
                )
                ..orderBy([(c) => OrderingTerm.desc(c.checkedAt)])
                ..limit(1))
              .getSingleOrNull();
    }
    final cameBack = {
      for (final row
          in await _db
              .customSelect(
                'SELECT b.refers_to AS id, sum(b.amount) AS total '
                'FROM entries b JOIN entries e ON e.id = b.refers_to '
                'WHERE e.month_id = ?1 AND b.deleted_at IS NULL '
                'GROUP BY b.refers_to',
                variables: [Variable(period.id)],
              )
              .get())
        row.read<String>('id'): row.read<int>('total'),
    };
    final sources =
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
              ..where(_db.budgetMonths.id.isSmallerThanValue(period.id))
              ..orderBy([OrderingTerm.desc(_db.budgetMonths.id)]))
            .map(
              (row) => Period(
                row.readWithConverter(_db.budgetMonths.startDay)!,
                row.readWithConverter(_db.budgetMonths.endDay)!,
              ),
            )
            .get();
    MonthData? previous;
    if (withPrevious) {
      final before = calendar.before(period);
      final data = await _loadMonth(before, calendar, withPrevious: false);
      // A month nobody used has nothing left over worth asking about.
      if (data.fixed.isNotEmpty ||
          data.entries.isNotEmpty ||
          data.carryIn != 0 ||
          month?.carryDecidedOn != null) {
        previous = data;
      }
    }
    return MonthData(
      period: month == null ? period : Period(month.startDay, month.endDay),
      salaryIsForThisMonthOnly: month?.salaryOverride != null,
      salaryReceivedAt: month?.salaryReceivedAt,
      check: check,
      nextCheck: nextCheck,
      cameBack: cameBack,
      isSetUp: month?.isSetUp ?? false,
      carryIn: month?.carryIn ?? 0,
      carryDecidedOn: month?.carryDecidedOn,
      previous: previous,
      copySources: sources,
      salary: month?.salaryOverride ?? rate?.amount,
      salaryState: month?.salaryState ?? SalaryState.expected,
      fixed: fixed,
      entries: entries,
      categories: {for (final c in categories) c.id: c},
    );
  });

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
          );
        }(),
    ];
  }

  /// Adds the chosen fixed expenses and records the leftover choice, all or
  /// nothing. Returns what is needed to undo it.
  Future<MonthStart> startMonth({
    required Period period,
    required List<({CopyRow row, int planned})> copy,
    ({int decidedOn, int carryIn})? carry,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    final before = await (_db.select(
      _db.budgetMonths,
    )..where((m) => m.id.equals(period.id))).getSingle();
    final batchId = _uuid.v4();
    final now = nowMillis();

    // Checked again here, so a second tap or an old screen adds nothing.
    final existing = {
      for (final item in await _liveItems(period.id)) item.seriesId,
    };
    var added = 0;
    for (final (:row, :planned) in copy) {
      if (existing.contains(row.source.seriesId)) continue;
      added++;
      for (final (index, dueDate) in row.dueDates.indexed) {
        final item = FixedItemsCompanion.insert(
          id: _uuid.v4(),
          monthId: period.id,
          seriesId: row.source.seriesId,
          occurrence: Value(index + 1),
          name: row.source.name,
          categoryId: row.source.categoryId,
          planned: planned,
          dueDate: Value(dueDate),
          batchId: Value(batchId),
          createdAt: Value(now),
          updatedAt: Value(now),
        );
        await _insertFixed(item);
      }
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
    return MonthStart._(before, batchId, added, carry != null);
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

  /// A null [decidedOn] makes it undecided again.
  Future<void> decideCarry(
    Period period, {
    required int? decidedOn,
    required int carryIn,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    await _writeMonth(
      period,
      BudgetMonthsCompanion(
        carryIn: Value(carryIn),
        carryDecidedOn: Value(decidedOn),
      ),
    );
  });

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
          'WHERE e.month_id = m.id AND e.deleted_at IS NULL))) '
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
    if (entries.any((e) => isOutside(e.day)) ||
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
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    final seriesId = _uuid.v4();
    await _db
        .into(_db.fixedSeries)
        .insert(
          FixedSeriesCompanion.insert(
            id: seriesId,
            dueDay: Value(dueDay),
            lastDay: Value(lastDay),
          ),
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
        ),
      );
    }
    return first!;
  });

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
  }) => _db.transaction(() async {
    final series = await seriesOf(item);
    if (dueDay != series.dueDay || lastDay != series.lastDay) {
      await (_db.update(
        _db.fixedSeries,
      )..where((s) => s.id.equals(item.seriesId))).write(
        FixedSeriesCompanion(
          dueDay: Value(dueDay),
          lastDay: Value(lastDay),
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
      ),
    );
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
                  createdAt: Value(item.paidAt ?? nowMillis()),
                ),
              );
        }
        await deleteFixed(item.id);
      });

  Future<void> _writeFixed(String id, FixedItemsCompanion change) =>
      (_db.update(_db.fixedItems)..where((i) => i.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );

  // Everyday spending

  /// Income has no category and is never spending.
  Future<String> addEntry({
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    String? categoryId,
    EntryKind kind = EntryKind.expense,
    String note = '',
    int? recordedAt,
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
          ),
        );
    return id;
  });

  Future<EntryRow?> entry(String id) => (_db.select(
    _db.entries,
  )..where((e) => e.id.equals(id) & e.deletedAt.isNull())).getSingleOrNull();

  Future<FixedItemRow?> fixedItem(String id) => (_db.select(
    _db.fixedItems,
  )..where((i) => i.id.equals(id) & i.deletedAt.isNull())).getSingleOrNull();

  /// Changes an entry. Money that came back for it keeps the same category.
  /// Refuses an amount smaller than what already came back.
  Future<void> updateEntry(
    String id, {
    required int amount,
    required Day day,
    required MonthCalendar calendar,
    required String? categoryId,
    required String note,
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
      ),
    );
    await (_db.update(_db.entries)..where((e) => e.refersTo.equals(id))).write(
      EntriesCompanion(
        categoryId: Value(categoryId),
        updatedAt: Value(nowMillis()),
      ),
    );
  });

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
    return newId;
  });

  /// Deletes an entry together with money that came back for it, which would
  /// make no sense alone. Returns everything to restore for Undo.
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
    return [for (final row in rows) row.id];
  });

  Future<void> restoreEntries(List<String> ids) => _db.transaction(() async {
    for (final id in ids) {
      await _writeEntry(id, const EntriesCompanion(deletedAt: Value(null)));
    }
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

  /// Loads now and again after every change to [tables].
  Stream<T> _reload<T>(
    List<ResultSetImplementation<Table, Object?>> tables,
    Future<T> Function() load,
  ) {
    late final StreamController<T> controller;
    StreamSubscription<Object?>? updates;
    var running = false;
    var again = false;

    Future<void> run() async {
      if (running) {
        // A change during a load means the result may already be old.
        again = true;
        return;
      }
      running = true;
      do {
        again = false;
        try {
          final value = await load();
          if (!controller.isClosed && !again) controller.add(value);
        } catch (e, stack) {
          if (!controller.isClosed) controller.addError(e, stack);
        }
      } while (again && !controller.isClosed);
      running = false;
    }

    controller = StreamController<T>(
      onListen: () {
        // Listening before the first load, so no change can slip in between.
        updates = _db
            .tableUpdates(TableUpdateQuery.onAllTables(tables))
            .listen((_) => run());
        run();
      },
      onCancel: () => updates?.cancel(),
    );
    return controller.stream;
  }
}
