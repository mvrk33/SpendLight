import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../domain/month_rules.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show nowMillis;

/// Everything saved for one month.
final class MonthData {
  const MonthData({
    required this.period,
    required this.salary,
    required this.salaryState,
    required this.fixed,
    required this.entries,
    required this.categories,
  });

  final Period period;

  /// Null when no salary was ever set for this month.
  final int? salary;
  final SalaryState salaryState;

  /// Ordered by due date, then by when they were added.
  final List<FixedItemRow> fixed;

  /// Newest first.
  final List<EntryRow> entries;

  /// Every category by ID, including archived ones that old entries use.
  final Map<String, CategoryRow> categories;

  bool get isEmpty => salary == null && fixed.isEmpty && entries.isEmpty;

  MonthSummary summary(Day today) => MonthSummary.of(
    MonthInput(
      period: period,
      salary: salary,
      salaryState: salaryState,
      fixed: [
        for (final item in fixed)
          FixedItem(
            id: item.id,
            name: item.name,
            planned: item.planned,
            actual: item.actual,
            status: item.status,
            categoryId: item.categoryId,
            bucket: categories[item.categoryId]?.bucket,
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
            bucket: categories[entry.categoryId]?.bucket,
          ),
      ],
    ),
    today: today,
  );
}

/// Reads and changes months. Every change is one transaction.
class LedgerStore {
  LedgerStore(this._db);

  static const _uuid = Uuid();

  final AppDatabase _db;

  Stream<MonthData> watchMonth(Period period) => _reload([
    _db.budgetMonths,
    _db.salaryRates,
    _db.fixedItems,
    _db.entries,
    _db.categories,
  ], () => _loadMonth(period));

  Stream<List<CategoryRow>> watchCategories() =>
      (_db.select(_db.categories)
            ..where((c) => c.deletedAt.isNull() & c.archivedAt.isNull())
            ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
          .watch();

  /// Once an amount exists the currency is locked, because changing it would
  /// only relabel the numbers.
  Stream<bool> watchHasAmounts() => _db
      .customSelect(
        'SELECT EXISTS(SELECT 1 FROM salary_rates) '
        'OR EXISTS(SELECT 1 FROM fixed_items) '
        'OR EXISTS(SELECT 1 FROM entries) AS found',
        readsFrom: {_db.salaryRates, _db.fixedItems, _db.entries},
      )
      .watchSingle()
      .map((row) => row.read<int>('found') == 1);

  Future<MonthData> _loadMonth(Period period) => _db.transaction(() async {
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
              ]))
            .get();
    final entries =
        await (_db.select(_db.entries)
              ..where((e) => e.monthId.equals(period.id) & e.deletedAt.isNull())
              ..orderBy([
                (e) => OrderingTerm.desc(e.day),
                (e) => OrderingTerm.desc(e.createdAt),
              ]))
            .get();
    final categories = await _db.select(_db.categories).get();
    return MonthData(
      period: month == null ? period : Period(month.startDay, month.endDay),
      salary: month?.salaryOverride ?? rate?.amount,
      salaryState: month?.salaryState ?? SalaryState.expected,
      fixed: fixed,
      entries: entries,
      categories: {for (final c in categories) c.id: c},
    );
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
    await (_db.update(
      _db.budgetMonths,
    )..where((m) => m.id.equals(period.id))).write(
      BudgetMonthsCompanion(
        salaryOverride: Value(onlyThisMonth ? amount : null),
        updatedAt: Value(nowMillis()),
      ),
    );
  });

  // Fixed expenses

  Future<String> addFixed({
    required Period period,
    required StartDay startDay,
    required String name,
    required int planned,
    required String categoryId,
    int? dueDay,
  }) => _db.transaction(() async {
    await _ensureMonth(period);
    final seriesId = _uuid.v4();
    await _db
        .into(_db.fixedSeries)
        .insert(
          FixedSeriesCompanion.insert(id: seriesId, dueDay: Value(dueDay)),
        );
    final id = _uuid.v4();
    await _db
        .into(_db.fixedItems)
        .insert(
          FixedItemsCompanion.insert(
            id: id,
            monthId: period.id,
            seriesId: seriesId,
            name: name,
            categoryId: categoryId,
            planned: planned,
            dueDate: Value(_dueDate(period, dueDay, startDay)),
          ),
        );
    return id;
  });

  Future<int?> dueDayOf(FixedItemRow item) async => (await (_db.select(
    _db.fixedSeries,
  )..where((s) => s.id.equals(item.seriesId))).getSingle()).dueDay;

  /// Changes this month only. The due day belongs to the expense itself, so a
  /// new one also applies to later copies, but never to other saved months.
  Future<void> updateFixed(
    FixedItemRow item, {
    required Period period,
    required StartDay startDay,
    required String name,
    required int planned,
    required String categoryId,
    required int? dueDay,
  }) => _db.transaction(() async {
    if (dueDay != await dueDayOf(item)) {
      await (_db.update(
        _db.fixedSeries,
      )..where((s) => s.id.equals(item.seriesId))).write(
        FixedSeriesCompanion(
          dueDay: Value(dueDay),
          updatedAt: Value(nowMillis()),
        ),
      );
      await _writeFixed(
        item.id,
        FixedItemsCompanion(dueDate: Value(_dueDate(period, dueDay, startDay))),
      );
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

  Future<void> markPaid(String id, {int? actual}) => _writeFixed(
    id,
    FixedItemsCompanion(
      status: const Value(FixedStatus.paid),
      actual: Value(actual),
    ),
  );

  Future<void> markOpen(String id) => _writeFixed(
    id,
    const FixedItemsCompanion(
      status: Value(FixedStatus.open),
      actual: Value(null),
    ),
  );

  Future<void> markSkipped(String id) => _writeFixed(
    id,
    const FixedItemsCompanion(
      status: Value(FixedStatus.skipped),
      actual: Value(null),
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

  Future<String> addExpense({
    required int amount,
    required Day day,
    required StartDay startDay,
    required String categoryId,
    String note = '',
  }) => _db.transaction(() async {
    final period = Period.containing(day, startDay);
    await _ensureMonth(period);
    final id = _uuid.v4();
    await _db
        .into(_db.entries)
        .insert(
          EntriesCompanion.insert(
            id: id,
            monthId: period.id,
            kind: EntryKind.expense,
            amount: amount,
            day: day,
            categoryId: Value(categoryId),
            note: Value(note),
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

  Future<void> updateExpense(
    String id, {
    required int amount,
    required Day day,
    required StartDay startDay,
    required String categoryId,
    required String note,
  }) => _db.transaction(() async {
    final period = Period.containing(day, startDay);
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
  });

  Future<void> deleteEntry(String id) =>
      _writeEntry(id, EntriesCompanion(deletedAt: Value(nowMillis())));

  Future<void> restoreEntry(String id) =>
      _writeEntry(id, const EntriesCompanion(deletedAt: Value(null)));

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

  static Day? _dueDate(Period period, int? dueDay, StartDay startDay) =>
      dueDay == null ? null : dueDatesIn(period, dueDay, startDay).firstOrNull;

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
