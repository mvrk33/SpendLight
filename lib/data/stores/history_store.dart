import 'dart:async';
import 'dart:isolate';

import 'package:drift/drift.dart';

import '../../domain/calendar.dart';
import '../../domain/note_key.dart';
import '../../domain/spending_history.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';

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

  /// For tests: the months that the last load had to read.
  Set<String> lastRead = const {};

  Stream<SpendingHistory> watch() =>
      reloading(_db, [_db.entries, _db.budgetMonths, _db.balanceChecks], load);

  Future<SpendingHistory> load() async {
    final months = await _db
        .customSelect(
          'SELECT e.month_id AS id, m.start_day AS start, '
          "sum(e.deleted_at IS NULL AND e.kind = 'expense') AS live, "
          'count(*) AS n, max(e.updated_at) AS changed '
          'FROM entries e JOIN budget_months m ON m.id = e.month_id '
          'GROUP BY e.month_id ORDER BY m.start_day DESC LIMIT $_months',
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
    if (refunded.length != _refunded.length ||
        !refunded.containsAll(_refunded)) {
      _read.clear();
    }
    _refunded = refunded;
    _read.removeWhere((id, _) => !wanted.any((month) => month.id == id));
    final changed = {
      for (final month in wanted)
        if (_read[month.id]?.state != month.state) month.id,
    };
    lastRead = changed;
    if (changed.isNotEmpty) {
      final fresh = await _load(changed, refunded);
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

  Future<Map<String, List<PastExpense>>> _load(
    Set<String> months,
    Set<String> refunded,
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
          'from_goal, batch_id IS NOT NULL AS imported FROM entries '
          "WHERE month_id IN ($marks) AND kind = 'expense' "
          'AND deleted_at IS NULL ORDER BY day DESC, created_at DESC',
          variables: [for (final month in months) Variable(month)],
        )
        .get();
    final rows = [for (final row in found) row.data];
    return rows.length > _manyRows
        ? Isolate.run(() => _arrange(rows, checks, refunded))
        : _arrange(rows, checks, refunded);
  }

  static Map<String, List<PastExpense>> _arrange(
    List<Map<String, Object?>> rows,
    Set<int> checks,
    Set<String> refunded,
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
        ),
      );
    }
    return result;
  }
}
