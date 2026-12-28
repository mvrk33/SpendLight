import 'package:drift/drift.dart';

import '../../domain/bill_rhythm.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../domain/year_review.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';
import 'ledger_store.dart';

/// One of the largest single purchases of a year.
final class BigExpense {
  const BigExpense({
    required this.id,
    required this.day,
    required this.note,
    required this.categoryId,
    required this.amount,
    required this.fromGoal,
  });

  final String id;
  final Day day;
  final String note;
  final String? categoryId;

  /// After money that came back for it, whenever that was.
  final int amount;

  /// The part of [amount] that a goal paid.
  final int fromGoal;
}

/// Everything the page about a year looks at.
final class YearData {
  const YearData({
    required this.year,
    required this.firstYear,
    required this.lastYear,
    required this.months,
    required this.before,
    required this.firstLogged,
    required this.expenses,
    required this.paidBills,
    required this.yearlyBills,
    required this.goals,
    required this.categories,
  });

  final int year;

  /// The years that can be chosen. Null when nothing was ever saved.
  final int? firstYear;
  final int lastYear;

  /// Oldest first, up to the current month.
  final List<MonthData> months;

  /// Of [months], those of the year before. Without the ones from before there
  /// was anything.
  final List<MonthData> before;

  /// The day of the first expense ever logged.
  final Day? firstLogged;

  /// The largest first.
  final List<BigExpense> expenses;

  /// In this year and the one before, oldest first.
  final List<BillPrice> paidBills;

  /// The bills that come once a year, by their series, with the years in which
  /// they came or will come next.
  final Map<String, Set<int>> yearlyBills;
  final List<GoalPast> goals;

  /// Every category by ID, including archived ones.
  final Map<String, CategoryRow> categories;
}

/// Reads a year. Two years of entries at most, and of the year before only the
/// months that this one can be compared with.
class YearStore {
  YearStore(this._db);

  static const _expenses = 5;

  final AppDatabase _db;
  late final _ledger = LedgerStore(_db);

  /// Without a [year] it is the one to begin with. See [load].
  Stream<YearData> watch(int? year, MonthCalendar calendar, Day today) =>
      reloading(_db, [
        _db.budgetMonths,
        _db.salaryRates,
        _db.fixedItems,
        _db.fixedSeries,
        _db.entries,
        _db.categories,
        _db.balanceChecks,
        _db.goals,
        _db.goalMoves,
        _db.debtMoves,
      ], () => load(year, calendar, today));

  /// To begin with it is the current year, but in its first month the one that
  /// has just ended, if there was anything.
  Future<YearData> load(
    int? chosen,
    MonthCalendar calendar,
    Day today,
  ) => _db.transaction(() async {
    final now = calendar.containing(today);
    final oldest = await _ledger.oldest(calendar);
    final current = now.label.year;
    final year =
        chosen ??
        (now.label.month == 1 && oldest != null && oldest.label.year < current
            ? current - 1
            : current);
    final periods = [
      if (oldest != null)
        for (final month in monthsOfYear(year, calendar))
          if (month.start >= oldest.start && month.start <= now.start) month,
    ];
    final before = oldest == null
        ? const <Period>[]
        : sameMonthsBefore(periods, calendar, oldest: oldest);
    final months = await _months(periods, calendar);
    final monthsBefore = await _months(before, calendar);
    final paidBills = await _paidBills(
      from: monthsOfYear(year - 1, calendar).first,
      to: periods.lastOrNull,
    );
    return YearData(
      year: year,
      firstYear: oldest == null || oldest.start > now.start
          ? null
          : oldest.label.year,
      lastYear: current,
      months: months,
      before: monthsBefore,
      firstLogged: await _ledger.firstLogged(),
      // Of the same months as every other amount.
      expenses: await _largest([
        for (final month in months)
          if (!month.needsSetup) month.period,
      ]),
      paidBills: paidBills,
      yearlyBills: {
        for (final bill in await _ledger.billsWithRhythm())
          if (bill.rhythm.isYearly)
            bill.seriesId: {
              for (final paid in paidBills)
                if (paid.seriesId == bill.seriesId) paid.period.label.year,
              for (final month in [...months, ...monthsBefore])
                if (month.fixed.any((i) => i.seriesId == bill.seriesId))
                  month.period.label.year,
              if (bill.nextFrom(today) case final next?)
                calendar.containing(next).label.year,
            },
      },
      goals: periods.isEmpty ? const [] : await _goals(),
      categories: {
        for (final category in await _db.select(_db.categories).get())
          category.id: category,
      },
    );
  });

  Future<List<MonthData>> _months(
    List<Period> periods,
    MonthCalendar calendar,
  ) async => periods.isEmpty
      ? const []
      : _ledger.months(periods.last, periods.length, calendar);

  Future<List<BigExpense>> _largest(List<Period> months) async {
    if (months.isEmpty) return const [];
    final marks = List.filled(months.length, '?').join(', ');
    return _db
        .customSelect(
          'SELECT * FROM (SELECT e.id, e.day, e.note, e.category_id, '
          'e.amount - (SELECT coalesce(sum(b.amount), 0) FROM entries b '
          'WHERE b.refers_to = e.id AND b.deleted_at IS NULL) AS cost, '
          'e.from_goal - (SELECT coalesce(sum(b.from_goal), 0) FROM entries b '
          'WHERE b.refers_to = e.id AND b.deleted_at IS NULL) AS from_goal '
          "FROM entries e WHERE e.month_id IN ($marks) AND e.kind = 'expense' "
          'AND e.deleted_at IS NULL) WHERE cost > 0 '
          'ORDER BY cost DESC, day, id LIMIT $_expenses',
          variables: [for (final month in months) Variable(month.id)],
        )
        .map(
          (row) => BigExpense(
            id: row.read<String>('id'),
            day: Day.parse(row.read<String>('day')),
            note: row.read<String>('note'),
            categoryId: row.readNullable<String>('category_id'),
            amount: row.read<int>('cost'),
            fromGoal: row.read<int>('from_goal'),
          ),
        )
        .get();
  }

  Future<List<BillPrice>> _paidBills({
    required Period from,
    required Period? to,
  }) async {
    if (to == null) return const [];
    return _db
        .customSelect(
          'SELECT i.series_id, i.name, i.planned, '
          'coalesce(i.actual, i.planned) AS amount, '
          'coalesce(i.due_date, m.start_day) AS day, m.start_day, m.end_day, '
          's.repeat, s.every '
          'FROM fixed_items i JOIN budget_months m ON m.id = i.month_id '
          'JOIN fixed_series s ON s.id = i.series_id '
          "WHERE i.status = 'paid' AND i.deleted_at IS NULL "
          // Only a payment has one. See `LedgerStore`.
          'AND i.occurrence > 0 '
          'AND i.month_id BETWEEN ? AND ? '
          'ORDER BY i.month_id, i.due_date, i.occurrence',
          variables: [Variable(from.id), Variable(to.id)],
        )
        .map(
          (row) => BillPrice(
            seriesId: row.read<String>('series_id'),
            name: row.read<String>('name'),
            period: Period(
              Day.parse(row.read<String>('start_day')),
              Day.parse(row.read<String>('end_day')),
            ),
            amount: row.read<int>('amount'),
            planned: row.read<int>('planned'),
            day: Day.parse(row.read<String>('day')),
            rhythm: BillRhythm(
              BillRepeat.values.byName(row.read<String>('repeat')),
              row.read<int>('every'),
              null,
            ),
          ),
        )
        .get();
  }

  Future<List<GoalPast>> _goals() async {
    final moves = <String, List<({Period period, int charge})>>{};
    final rows = await _db
        .customSelect(
          'SELECT g.goal_id, g.kind, g.amount, m.start_day, m.end_day '
          'FROM goal_moves g JOIN budget_months m ON m.id = g.month_id '
          'WHERE g.deleted_at IS NULL ORDER BY g.day, g.created_at, g.rowid',
        )
        .get();
    for (final row in rows) {
      final amount = row.read<int>('amount');
      (moves[row.read<String>('goal_id')] ??= []).add((
        period: Period(
          Day.parse(row.read<String>('start_day')),
          Day.parse(row.read<String>('end_day')),
        ),
        charge: row.read<String>('kind') == GoalMoveKind.setAside.name
            ? amount
            : -amount,
      ));
    }
    if (moves.isEmpty) return const [];
    return [
      for (final goal
          in await (_db.select(_db.goals)
                ..where((g) => g.deletedAt.isNull())
                ..orderBy([(g) => OrderingTerm.asc(g.rank)]))
              .get())
        if (moves[goal.id] case final moves?)
          GoalPast(
            name: goal.name,
            type: goal.type,
            target: goal.target,
            opening: goal.opening,
            isDone: goal.state == GoalState.done,
            moves: moves,
          ),
    ];
  }
}
