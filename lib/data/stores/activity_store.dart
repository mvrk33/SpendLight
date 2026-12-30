import 'package:drift/drift.dart';

import '../../domain/activity_search.dart';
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
    this.note = '',
    this.isShare = false,
    this.expenseId,
    this.isFromBefore = false,
  });

  final LogKind kind;
  final String id;

  /// For a bill the day it was paid, by the phone's clock. Travelling can move
  /// it here by a day. No total uses it.
  final Day day;
  final String monthId;
  final int amount;

  /// The note, or the name of the bill, goal or person.
  final String text;
  final String? categoryId;
  final int fromGoal;

  /// How much of an expense came back.
  final int cameBack;

  /// The goal that money was set aside for. Null when it was deleted.
  final String? goalId;

  /// What was lent or borrowed for.
  final String note;

  /// Whether an expense is only the user's own share of a bill.
  final bool isShare;

  /// The expense that a share of somebody else belongs to.
  final String? expenseId;

  /// Whether something was owed already, so that no month has it.
  final bool isFromBefore;
}

/// What a search found.
final class ActivityFound {
  const ActivityFound({
    required this.rows,
    required this.count,
    required this.lastTime,
  });

  /// Newest first, and only as many as were asked for.
  final List<ActivityRow> rows;

  /// How many there are in all.
  final int count;

  /// The latest expense or bill that is not in the future. Null when there is
  /// none, or when the search does not say what it is about.
  final ActivityRow? lastTime;
}

/// The part of a query after WHERE, with its values kept apart from it.
typedef _Filter = ({String sql, List<Variable> values});

class ActivityStore {
  const ActivityStore(this._db);

  final AppDatabase _db;

  static const _log =
      'WITH back AS (SELECT refers_to AS id, sum(amount) AS total '
      'FROM entries WHERE refers_to IS NOT NULL AND deleted_at IS NULL '
      'GROUP BY refers_to), '
      'log AS ('
      'SELECT kind, id, day, created_at AS at, 0 AS source, rowid AS nr, '
      'month_id, amount, note AS text, category_id, from_goal, '
      "NULL AS goal_id, '' AS about, NULL AS expense_id, 0 AS is_before "
      'FROM entries WHERE deleted_at IS NULL '
      'UNION ALL '
      "SELECT 'bill', i.id, coalesce(date(i.paid_at / 1000, 'unixepoch', "
      "'localtime'), i.due_date, m.start_day), coalesce(i.paid_at, 0), 1, "
      'i.rowid, i.month_id, coalesce(i.actual, i.planned), i.name, '
      'i.category_id, min(i.from_goal, coalesce(i.actual, i.planned)), NULL, '
      "'', NULL, 0 "
      'FROM fixed_items i JOIN budget_months m ON m.id = i.month_id '
      "WHERE i.deleted_at IS NULL AND i.status = 'paid' "
      'UNION ALL '
      'SELECT v.kind, v.id, v.day, v.created_at, 2, v.rowid, v.month_id, '
      'v.amount, g.name, NULL, 0, '
      "CASE WHEN g.deleted_at IS NULL THEN g.id END, '', NULL, 0 "
      'FROM goal_moves v JOIN goals g ON g.id = v.goal_id '
      'WHERE v.deleted_at IS NULL '
      'UNION ALL '
      // A share has the note of its expense, so that both are found by it.
      'SELECT d.kind, d.id, d.day, d.created_at, 3, d.rowid, d.month_id, '
      'd.amount, p.name, NULL, 0, NULL, coalesce(e.note, d.note), e.id, '
      'NOT d.counts_in_month '
      'FROM debt_moves d JOIN people p ON p.id = d.person_id '
      'LEFT JOIN entries e ON e.id = d.entry_id AND e.deleted_at IS NULL '
      'WHERE d.deleted_at IS NULL) ';

  /// The latest [limit] things, newest first.
  Stream<List<ActivityRow>> watch(int limit) => _watch(() => latest(limit));

  Future<List<ActivityRow>> latest(int limit) =>
      _rows((sql: 'TRUE', values: const []), limit);

  /// What matches [search], from every month. [calendar] tells which days stand
  /// under the name of a month.
  Stream<ActivityFound> watchSearch(
    ActivitySearch search, {
    required MonthCalendar calendar,
    required Day today,
    required int limit,
  }) => _watch(
    () => find(search, calendar: calendar, today: today, limit: limit),
  );

  Future<ActivityFound> find(
    ActivitySearch search, {
    required MonthCalendar calendar,
    required Day today,
    required int limit,
  }) async {
    final filter = await _filterOf(search, calendar);
    final rows = await _rows(filter, limit);
    final count = await _db
        .customSelect(
          '$_log SELECT count(*) AS n FROM log WHERE ${filter.sql}',
          variables: filter.values,
        )
        .getSingle();
    final last = !search.saysWhat
        ? const <ActivityRow>[]
        : await _rows((
            sql:
                "${filter.sql} AND log.kind IN ('expense', 'bill') "
                'AND log.day <= ?',
            values: [...filter.values, Variable('$today')],
          ), 1);
    return ActivityFound(
      rows: rows,
      count: count.read<int>('n'),
      lastTime: last.firstOrNull,
    );
  }

  /// What to fill in to add the expense [id] once more. It has no category when
  /// that is no longer on offer. Null when the expense is gone.
  Future<({int amount, String note, String? categoryId, String? memberId})?>
  toAddAgain(String id) async {
    final row = await _db
        .customSelect(
          'SELECT e.amount, e.note, e.member_id, c.id AS category_id '
          'FROM entries e '
          'LEFT JOIN categories c ON c.id = e.category_id '
          'AND c.archived_at IS NULL AND c.deleted_at IS NULL '
          "WHERE e.id = ? AND e.kind = 'expense' AND e.deleted_at IS NULL",
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    return row == null
        ? null
        : (
            amount: row.read<int>('amount'),
            note: row.read<String>('note'),
            categoryId: row.readNullable<String>('category_id'),
            memberId: row.readNullable<String>('member_id'),
          );
  }

  Stream<T> _watch<T>(Future<T> Function() load) => reloading(_db, [
    _db.entries,
    _db.fixedItems,
    _db.goalMoves,
    _db.goals,
    _db.budgetMonths,
    _db.debtMoves,
    _db.people,
  ], load);

  Future<_Filter> _filterOf(
    ActivitySearch search,
    MonthCalendar calendar,
  ) async {
    final values = <Variable>[];
    String bound(Object value) {
      values.add(Variable(value));
      return '?';
    }

    final used =
        search.words.any((word) => word.months.isNotEmpty || word.year != null)
        ? await _days()
        : const <Day>[];
    // "December 2027" is one month, not every December and all of 2027. A
    // number without records in that year is only an amount.
    final years = {
      for (final word in search.words)
        if (word.year case final year?
            when daysMeant(used, years: {year}, calendar: calendar).isNotEmpty)
          year,
    };
    List<Day> daysOf(SearchWord word) => [
      if (word.months.isNotEmpty)
        ...daysMeant(
          used,
          months: word.months,
          years: years,
          calendar: calendar,
        ),
      if (word.year case final year?)
        ...daysMeant(used, years: {year}, calendar: calendar),
    ];

    String matches(SearchWord word) => [
      for (final spelling in word.spellings)
        for (final column in ['text', 'about'])
          // Joiners are invisible and used inside words of Hindi and others.
          "replace(replace(log.$column, char(8204), ''), char(8205), '') "
              "LIKE ${bound('%${_escaped(spelling)}%')} ESCAPE '\\'",
      if (word.categoryIds.isNotEmpty)
        'log.category_id IN (${word.categoryIds.map(bound).join(', ')})',
      if (word.kinds.isNotEmpty)
        'log.kind IN (${word.kinds.map((k) => bound(k.name)).join(', ')})',
      if (word.amount case final amount?) 'log.amount = ${bound(amount)}',
      if (daysOf(word) case final days when days.isNotEmpty)
        'log.day IN (${days.map((day) => bound('$day')).join(', ')})',
    ].join(' OR ');

    final conditions = [
      for (final word in search.words) '(${matches(word)})',
      if (search.over case final over?) 'log.amount > ${bound(over)}',
      if (search.under case final under?) 'log.amount < ${bound(under)}',
    ];
    return (
      sql: conditions.isEmpty ? 'TRUE' : conditions.join(' AND '),
      values: values,
    );
  }

  /// `%` and `_` stand for anything in SQL, but not for who types them.
  static String _escaped(String text) =>
      text.replaceAllMapped(RegExp(r'[\\%_]'), (match) => '\\${match[0]}');

  /// The days on which anything happened. A mistyped year in a file that was
  /// brought in must not lead through every month until then.
  Future<List<Day>> _days() => _db
      .customSelect('$_log SELECT DISTINCT day FROM log')
      .map((row) => Day.parse(row.read<String>('day')))
      .get();

  Future<List<ActivityRow>> _rows(_Filter filter, int limit) => _db
      .customSelect(
        '$_log SELECT log.*, coalesce(back.total, 0) AS came_back, '
        "log.kind = 'expense' AND EXISTS (SELECT 1 FROM debt_moves d "
        'WHERE d.entry_id = log.id AND d.deleted_at IS NULL) AS is_share '
        'FROM log '
        'LEFT JOIN back ON back.id = log.id WHERE ${filter.sql} '
        'ORDER BY day DESC, at DESC, source DESC, nr DESC LIMIT ?',
        variables: [...filter.values, Variable(limit)],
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
          note: row.read<String>('about'),
          isShare: row.read<bool>('is_share'),
          expenseId: row.readNullable<String>('expense_id'),
          isFromBefore: row.read<bool>('is_before'),
        ),
      )
      .get();
}
