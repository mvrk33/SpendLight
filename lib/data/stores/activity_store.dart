import 'package:drift/drift.dart';

import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';

/// Something that happened with money, from any month.
final class ActivityRow {
  const ActivityRow({
    required this.kind,
    required this.id,
    required this.day,
    required this.monthId,
    required this.amount,
    required this.text,
    required this.categoryId,
    required this.fromGoal,
    required this.cameBack,
    required this.goalId,
  });

  final LogKind kind;
  final String id;

  /// For a bill the day it was paid, by the phone's clock. Travelling can move
  /// it here by a day. No total uses it.
  final Day day;
  final String monthId;
  final int amount;

  /// The note, or the name of the bill or goal.
  final String text;
  final String? categoryId;
  final int fromGoal;

  /// How much of an expense came back.
  final int cameBack;

  /// The goal that money was set aside for. Null when it was deleted.
  final String? goalId;
}

class ActivityStore {
  const ActivityStore(this._db);

  final AppDatabase _db;

  /// The latest [limit] things, newest first.
  Stream<List<ActivityRow>> watch(int limit) => reloading(_db, [
    _db.entries,
    _db.fixedItems,
    _db.goalMoves,
    _db.goals,
    _db.budgetMonths,
  ], () => latest(limit));

  Future<List<ActivityRow>> latest(int limit) => _db
      .customSelect(
        'WITH back AS (SELECT refers_to AS id, sum(amount) AS total '
        'FROM entries WHERE refers_to IS NOT NULL AND deleted_at IS NULL '
        'GROUP BY refers_to), '
        'log AS ('
        'SELECT kind, id, day, created_at AS at, 0 AS source, rowid AS nr, '
        'month_id, amount, note AS text, category_id, from_goal, '
        'NULL AS goal_id FROM entries WHERE deleted_at IS NULL '
        'UNION ALL '
        "SELECT 'bill', i.id, coalesce(date(i.paid_at / 1000, 'unixepoch', "
        "'localtime'), i.due_date, m.start_day), coalesce(i.paid_at, 0), 1, "
        'i.rowid, i.month_id, coalesce(i.actual, i.planned), i.name, '
        'i.category_id, min(i.from_goal, coalesce(i.actual, i.planned)), NULL '
        'FROM fixed_items i JOIN budget_months m ON m.id = i.month_id '
        "WHERE i.deleted_at IS NULL AND i.status = 'paid' "
        'UNION ALL '
        'SELECT v.kind, v.id, v.day, v.created_at, 2, v.rowid, v.month_id, '
        'v.amount, g.name, NULL, 0, '
        'CASE WHEN g.deleted_at IS NULL THEN g.id END '
        'FROM goal_moves v JOIN goals g ON g.id = v.goal_id '
        'WHERE v.deleted_at IS NULL) '
        'SELECT log.*, coalesce(back.total, 0) AS came_back FROM log '
        'LEFT JOIN back ON back.id = log.id '
        'ORDER BY day DESC, at DESC, source DESC, nr DESC LIMIT ?1',
        variables: [Variable(limit)],
      )
      .map(
        (row) => ActivityRow(
          kind: LogKind.values.byName(row.read<String>('kind')),
          id: row.read<String>('id'),
          day: Day.parse(row.read<String>('day')),
          monthId: row.read<String>('month_id'),
          amount: row.read<int>('amount'),
          text: row.read<String>('text'),
          categoryId: row.readNullable<String>('category_id'),
          fromGoal: row.read<int>('from_goal'),
          cameBack: row.read<int>('came_back'),
          goalId: row.readNullable<String>('goal_id'),
        ),
      )
      .get();
}
