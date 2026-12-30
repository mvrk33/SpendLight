import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show setEquals;

import '../../domain/calendar.dart';
import '../../domain/note_key.dart';
import '../../domain/spending_history.dart';
import '../../domain/yearly_costs.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';
import 'occasion_store.dart';

/// Reads past expenses for suggestions. Keeps what it has read, and after a
/// change reads only the months that are different.
class HistoryStore {
  HistoryStore(this._db);

  static const _months = 14;
  static const _enoughRows = 6000;

  /// More at once would make the app stutter.
  static const _manyRows = 2000;

  final AppDatabase _db;
  final _read = <String, ({String state, List<PastExpense> expenses})>{};
  Set<String> _refunded = const {};
  Set<String> _occasions = const {};

  /// For tests: the months that the last load had to read.
  Set<String> lastRead = const {};

  Stream<SpendingHistory> watch() => reloading(_db, [
    _db.entries,
    _db.budgetMonths,
    _db.balanceChecks,
    _db.occasions,
  ], load);

  Future<SpendingHistory> load() async {
    // The months first, or every expense there ever was would be counted. A sum
    // of the times, because the latest one can lie in the future after the clock
    // of the phone was wrong, and would then hide every other change.
    final months = await _db
        .customSelect(
          'SELECT m.id AS id, m.start_day AS start, '
          "sum(e.deleted_at IS NULL AND e.kind = 'expense') AS live, "
          'count(*) AS n, sum(e.updated_at) AS changed '
          'FROM (SELECT id, start_day FROM budget_months b '
          'WHERE EXISTS (SELECT 1 FROM entries x WHERE x.month_id = b.id) '
          'ORDER BY start_day DESC LIMIT $_months) m '
          'CROSS JOIN entries e ON e.month_id = m.id '
          'GROUP BY m.id ORDER BY m.start_day DESC',
        )
        .get();
    // Whole months only. Half of one would look like less spending.
    final wanted = <({String id, String start, String state})>[];
    var rows = 0;
    for (final month in months) {
      if (rows >= _enoughRows) break;
      rows += month.read<int>('live');
      wanted.add((
        id: month.read<String>('id'),
        start: month.read<String>('start'),
        state:
            '${month.read<int>('live')} ${month.read<int>('n')} '
            '${month.read<int>('changed')}',
      ));
    }
    if (wanted.isEmpty) {
      _read.clear();
      return SpendingHistory.empty;
    }

    final refunded = {
      for (final row
          in await _db
              .customSelect(
                'SELECT DISTINCT refers_to AS id FROM entries '
                'WHERE refers_to IS NOT NULL AND deleted_at IS NULL',
              )
              .get())
        row.read<String>('id'),
    };
    final occasions = await OccasionStore(_db).ids();
    if (!setEquals(refunded, _refunded) || !setEquals(occasions, _occasions)) {
      _read.clear();
    }
    _refunded = refunded;
    _occasions = occasions;
    _read.removeWhere((id, _) => !wanted.any((month) => month.id == id));
    final changed = {
      for (final month in wanted)
        if (_read[month.id]?.state != month.state) month.id,
    };
    lastRead = changed;
    if (changed.isNotEmpty) {
      final fresh = await _load(changed, refunded, occasions);
      for (final month in wanted) {
        if (!changed.contains(month.id)) continue;
        _read[month.id] = (
          state: month.state,
          expenses: fresh[month.id] ?? const [],
        );
      }
    }
    return SpendingHistory([
      for (final month in wanted) ..._read[month.id]!.expenses,
    ], coversFrom: Day.parse(wanted.last.start));
  }

  /// What `yearlyCostsComing` needs. It has its own query, because the history
  /// may not reach back that far. [salary] keeps small amounts out.
  Future<YearAgo> yearAgo({required Day today, required int? salary}) async {
    if (salary == null || salary <= 0) return const YearAgo();
    final window = yearAgoWindow(today);
    final payments = await _payments(
      'day >= ?1 AND day < ?2 AND amount >= ?3',
      [
        Variable('${window.start}'),
        Variable('${window.end}'),
        Variable(leastYearlyAmount(salary)),
      ],
    );
    final keys = {
      for (final payment in payments)
        if (payment.key.isNotEmpty) payment.key,
    };
    if (keys.isEmpty) return const YearAgo();

    // A skipped bill was not there that month. Planned expenses count, so
    // nothing is announced that is already written down. What came back was not
    // really paid, but it was there.
    const seen =
        'WITH seen AS ('
        'SELECT note AS name, month_id, day, NOT EXISTS (SELECT 1 '
        'FROM entries b WHERE b.refers_to = e.id AND b.deleted_at IS NULL) '
        "AS is_paid FROM entries e WHERE kind = 'expense' "
        'AND deleted_at IS NULL '
        'UNION ALL '
        "SELECT i.name, i.month_id, $_billDay, i.status = 'paid' "
        'FROM fixed_items i JOIN budget_months m ON m.id = i.month_id '
        "WHERE i.status <> 'skipped' AND i.deleted_at IS NULL) ";
    final from = Variable('${yearlySeenFrom(today)}');
    final names = [
      for (final row
          in await _db
              .customSelect(
                '${seen}SELECT DISTINCT name FROM seen WHERE day >= ?1',
                variables: [from],
              )
              .get())
        row.read<String>('name'),
    ];
    final wanted = names.length > _manyRows
        ? await Isolate.run(() => _withKeys(names, keys))
        : _withKeys(names, keys);
    final rows = await _db
        .customSelect(
          '${seen}SELECT DISTINCT * FROM seen WHERE day >= ?1 '
          'AND name IN (SELECT value FROM json_each(?2))',
          variables: [
            from,
            Variable(jsonEncode([...wanted.keys])),
          ],
        )
        .get();
    return YearAgo(
      payments: payments,
      seen: [
        for (final row in rows)
          (
            key: wanted[row.read<String>('name')]!,
            monthId: row.read<String>('month_id'),
            day: Day.parse(row.read<String>('day')),
            isPaid: row.read<bool>('is_paid'),
          ),
      ],
    );
  }

  /// One expense or paid bill, if it still counts as in [yearAgo].
  Future<PastPayment?> payment(String id) async =>
      (await _payments('paid.id = ?1', [Variable(id)])).firstOrNull;

  Future<List<PastPayment>> _payments(
    String where,
    List<Variable> variables,
  ) => _db
      .customSelect(
        'WITH paid AS ('
        'SELECT id, month_id, day, amount, note AS name, category_id '
        "FROM entries e WHERE kind = 'expense' AND deleted_at IS NULL "
        'AND from_goal = 0 AND NOT EXISTS (SELECT 1 FROM entries b '
        'WHERE b.refers_to = e.id AND b.deleted_at IS NULL) '
        'UNION ALL '
        'SELECT i.id, i.month_id, $_billDay, coalesce(i.actual, i.planned), '
        'i.name, i.category_id '
        'FROM fixed_items i JOIN budget_months m ON m.id = i.month_id '
        "WHERE i.status = 'paid' AND i.deleted_at IS NULL "
        'AND i.from_goal = 0) '
        'SELECT paid.*, c.built_in FROM paid '
        'LEFT JOIN categories c ON c.id = paid.category_id '
        'WHERE $where',
        variables: variables,
      )
      .map(
        (row) => PastPayment(
          id: row.read<String>('id'),
          monthId: row.read<String>('month_id'),
          day: Day.parse(row.read<String>('day')),
          amount: row.read<int>('amount'),
          name: row.read<String>('name'),
          builtIn: row.readNullable<String>('built_in'),
        ),
      )
      .get();

  /// The [names] that have one of [keys], with that key.
  static Map<String, String> _withKeys(List<String> names, Set<String> keys) =>
      {
        for (final name in names)
          if (noteKey(name) case final key when keys.contains(key)) name: key,
      };

  /// The day a bill was paid by the phone's clock, or else when it is due.
  static const _billDay =
      "coalesce(date(i.paid_at / 1000, 'unixepoch', 'localtime'), "
      'i.due_date, m.start_day)';

  Future<Map<String, List<PastExpense>>> _load(
    Set<String> months,
    Set<String> refunded,
    Set<String> occasions,
  ) async {
    final checks = {
      for (final row
          in await _db
              .customSelect('SELECT checked_at AS at FROM balance_checks')
              .get())
        row.read<int>('at'),
    };
    final marks = List.filled(months.length, '?').join(', ');
    final found = await _db
        .customSelect(
          'SELECT id, month_id, day, amount, note, category_id, created_at, '
          'from_goal, member_id, batch_id IS NOT NULL AS imported, '
          'occasion_id, '
          'loan_id IS NOT NULL AS for_loan, EXISTS (SELECT 1 '
          'FROM debt_moves d WHERE d.entry_id = entries.id '
          'AND d.deleted_at IS NULL) AS split FROM entries '
          "WHERE month_id IN ($marks) AND kind = 'expense' "
          'AND deleted_at IS NULL ORDER BY day DESC, created_at DESC',
          variables: [for (final month in months) Variable(month)],
        )
        .get();
    final rows = [for (final row in found) row.data];
    return rows.length > _manyRows
        ? Isolate.run(() => _arrange(rows, checks, refunded, occasions))
        : _arrange(rows, checks, refunded, occasions);
  }

  static Map<String, List<PastExpense>> _arrange(
    List<Map<String, Object?>> rows,
    Set<int> checks,
    Set<String> refunded,
    Set<String> occasions,
  ) {
    // The same few notes come again and again.
    final keys = <String, String>{};
    final days = <String, Day>{};
    final result = <String, List<PastExpense>>{};
    for (final row in rows) {
      final id = row['id']! as String;
      final note = row['note']! as String;
      final day = days[row['day']! as String] ??= Day.parse(
        row['day']! as String,
      );
      final createdAt = row['created_at']! as int;
      final created = DateTime.fromMillisecondsSinceEpoch(createdAt);
      // Says something only when it was entered on the day itself. A time equal
      // to a balance check was chosen by the app, to put it before that.
      final isTold =
          row['imported'] == 0 &&
          Day.of(created) == day &&
          !checks.any((at) => (at - createdAt).abs() <= 1);
      (result[row['month_id']! as String] ??= []).add(
        PastExpense(
          id: id,
          monthId: row['month_id']! as String,
          day: day,
          amount: row['amount']! as int,
          note: note,
          key: keys[note] ??= noteKey(note),
          categoryId: row['category_id'] as String?,
          minuteOfDay: isTold ? created.hour * 60 + created.minute : null,
          fromGoal: row['from_goal']! as int,
          hasMoneyBack: refunded.contains(id),
          isForOccasion: occasions.contains(row['occasion_id']),
          isForLoan: row['for_loan'] == 1,
          isSplit: row['split'] == 1,
          memberId: row['member_id'] as String?,
        ),
      );
    }
    return result;
  }
}
