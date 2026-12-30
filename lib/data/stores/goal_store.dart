import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/calendar.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';
import '../db/tables.dart' show nowMillis;
import 'ledger_store.dart';

/// A goal with what is in it.
final class GoalView {
  const GoalView({
    required this.goal,
    required this.setAside,
    required this.setAsideNow,
    required this.spent,
    this.reserved = 0,
  });

  final Goal goal;

  /// Everything ever set aside, less what was taken out again.
  final int setAside;

  /// The part of [setAside] from the month being shown.
  final int setAsideNow;

  /// What it paid for, less what came back. Includes [reserved].
  final int spent;

  /// Kept for bills that still have to be paid.
  final int reserved;

  int get balance => goal.opening + setAside - spent;

  /// Progress towards the target. Spending on the goal does not undo it.
  int get saved => goal.opening + setAside;

  int get missing => saved >= goal.target ? 0 : goal.target - saved;

  bool get isActive => goal.state == GoalState.active;

  PlannedGoal get planned {
    final now = setAsideNow < 0 ? 0 : setAsideNow;
    // As it was when the month began, except that money taken out is missing.
    final before = goal.target - (saved - now);
    return PlannedGoal(
      id: goal.id,
      missing: before < 0 ? 0 : before,
      date: goal.date,
      monthly: goal.monthly,
      setAsideNow: now,
    );
  }
}

enum GoalEventKind { setAside, takeOut, expense, moneyBack, bill, openBill }

/// One line in the history of a goal.
final class GoalEvent {
  const GoalEvent({
    required this.id,
    required this.kind,
    required this.day,
    required this.amount,
    required this.name,
  });

  final String id;
  final GoalEventKind kind;
  final Day day;
  final int amount;

  /// What was bought. Empty for money set aside or taken out.
  final String name;

  bool get isIn =>
      kind == GoalEventKind.setAside || kind == GoalEventKind.moneyBack;
}

class GoalStore {
  const GoalStore(this._db);

  static const _uuid = Uuid();

  final AppDatabase _db;

  /// Every goal, most important first, with [period] as the current month.
  ///
  /// Not with a stream of the database: after an error that one reads again
  /// whenever a page looks, and a page looks again after every error.
  Stream<List<GoalView>> watch(Period period) => reloading(_db, [
    _db.goals,
    _db.goalMoves,
    _db.entries,
    _db.fixedItems,
  ], () => all(period));

  Future<List<GoalView>> all(Period period) => _query(period).get();

  Selectable<GoalView> _query(Period period) => _db
      .customSelect(
        'SELECT g.*, '
        '(SELECT coalesce(sum(CASE kind WHEN \'setAside\' THEN amount '
        'ELSE -amount END), 0) FROM goal_moves m '
        'WHERE m.goal_id = g.id AND m.deleted_at IS NULL) AS moved, '
        '(SELECT coalesce(sum(CASE kind WHEN \'setAside\' THEN amount '
        'ELSE -amount END), 0) FROM goal_moves m WHERE m.goal_id = g.id '
        'AND m.deleted_at IS NULL AND m.month_id = ?1) AS moved_now, '
        '(SELECT coalesce(sum(CASE kind WHEN \'moneyBack\' THEN -from_goal '
        'ELSE from_goal END), 0) FROM entries e '
        'WHERE e.goal_id = g.id AND e.deleted_at IS NULL) + '
        // Money for a bill that is still open is spoken for as well.
        '(SELECT coalesce(sum(CASE status WHEN \'skipped\' THEN 0 '
        'WHEN \'paid\' THEN min(from_goal, coalesce(actual, planned)) '
        'ELSE min(from_goal, planned) END), 0) FROM fixed_items i '
        'WHERE i.goal_id = g.id AND i.deleted_at IS NULL) AS spent, '
        '(SELECT coalesce(sum(min(from_goal, planned)), 0) FROM fixed_items i '
        'WHERE i.goal_id = g.id AND i.deleted_at IS NULL '
        'AND i.status = \'open\') AS reserved '
        'FROM goals g WHERE g.deleted_at IS NULL ORDER BY g.rank, g.rowid',
        variables: [Variable(period.id)],
      )
      .asyncMap(
        (row) async => GoalView(
          goal: await _db.goals.mapFromRow(row),
          setAside: row.read<int>('moved'),
          setAsideNow: row.read<int>('moved_now'),
          spent: row.read<int>('spent'),
          reserved: row.read<int>('reserved'),
        ),
      );

  Future<GoalView?> one(String id, Period period) async =>
      (await all(period)).where((g) => g.goal.id == id).firstOrNull;

  Future<String> add({
    required String name,
    required GoalType type,
    required int target,
    int opening = 0,
    Day? date,
    int? monthly,
    int? repeatMonths,
    int? dueDay,
  }) => _db.transaction(() async {
    final last = _db.goals.rank.max();
    final row = await (_db.selectOnly(
      _db.goals,
    )..addColumns([last])).getSingle();
    final id = _uuid.v4();
    await _db
        .into(_db.goals)
        .insert(
          GoalsCompanion.insert(
            id: id,
            name: name,
            type: type,
            target: target,
            opening: Value(opening),
            date: Value(date),
            dueDay: Value(date == null ? null : dueDay ?? date.day),
            monthly: Value(monthly),
            repeatMonths: Value(repeatMonths),
            rank: (row.read(last) ?? 0) + 1,
          ),
        );
    return id;
  });

  Future<void> update(
    String id, {
    required String name,
    required GoalType type,
    required int target,
    required int opening,
    required Day? date,
    required int? monthly,
    required int? repeatMonths,
  }) => _db.transaction(() async {
    final before = await (_db.select(
      _db.goals,
    )..where((g) => g.id.equals(id))).getSingle();
    await _write(
      id,
      GoalsCompanion(
        // Another date starts counting from its own day.
        dueDay: date == before.date ? const Value.absent() : Value(date?.day),
        name: Value(name),
        type: Value(type),
        target: Value(target),
        opening: Value(opening),
        date: Value(date),
        monthly: Value(monthly),
        repeatMonths: Value(repeatMonths),
      ),
    );
    // Lowering what was there at first can take away money already spent.
    await expectEnoughIn({id});
  });

  /// Changes only what the goal gets each month.
  Future<void> setMonthly(String id, int? monthly) =>
      _write(id, GoalsCompanion(monthly: Value(monthly)));

  /// Changes only how much the goal is for.
  Future<void> setTarget(String id, int target) {
    if (target <= 0) throw ArgumentError.value(target, 'target');
    return _write(id, GoalsCompanion(target: Value(target)));
  }

  /// Changes only by when the goal should be ready.
  Future<void> setDate(String id, Day? date) =>
      _write(id, GoalsCompanion(date: Value(date), dueDay: Value(date?.day)));

  /// Takes [setMonthly] back, unless the goal has got another amount since.
  Future<void> undoMonthly(String id, {required int? from, required int? to}) =>
      _db.transaction(() async {
        final goal = await (_db.select(
          _db.goals,
        )..where((g) => g.id.equals(id))).getSingle();
        if (goal.monthly == from) await setMonthly(id, to);
      });

  Future<void> setState(String id, GoalState state) =>
      _write(id, GoalsCompanion(state: Value(state)));

  Future<void> reorder(List<String> ids) => _db.transaction(() async {
    for (final (index, id) in ids.indexed) {
      await _write(id, GoalsCompanion(rank: Value(index)));
    }
  });

  /// Sets money aside or takes it out again. Never more than there is.
  ///
  /// [recordedAt] says on which side of a balance check of the same day it was.
  Future<String> addMove(
    String goalId, {
    required GoalMoveKind kind,
    required int amount,
    required Period period,
    required Day day,
    String? batchId,
    int? recordedAt,
  }) => _db.transaction(() async {
    if (kind == GoalMoveKind.takeOut) {
      final goal = await one(goalId, period);
      if (goal == null || goal.balance < amount) {
        throw const NotEnoughInGoalException();
      }
    }
    await LedgerStore(_db).ensureMonth(period);
    final id = _uuid.v4();
    await _db
        .into(_db.goalMoves)
        .insert(
          GoalMovesCompanion.insert(
            id: id,
            goalId: goalId,
            monthId: period.id,
            kind: kind,
            amount: amount,
            day: day,
            batchId: Value(batchId),
            createdAt: Value.absentIfNull(recordedAt),
          ),
        );
    return id;
  });

  /// Sets several amounts aside at once, and returns the moves for Undo.
  Future<List<String>> setAside(
    Map<String, int> amounts, {
    required Period period,
    required Day day,
    int? recordedAt,
  }) => _db.transaction(
    () async => [
      for (final MapEntry(:key, :value) in amounts.entries)
        if (value > 0)
          await addMove(
            key,
            kind: GoalMoveKind.setAside,
            amount: value,
            period: period,
            day: day,
            recordedAt: recordedAt,
          ),
    ],
  );

  /// Moves money between goals. The month itself does not change.
  Future<List<String>> transfer({
    required String from,
    required String to,
    required int amount,
    required Period period,
    required Day day,
  }) => _db.transaction(
    () async => [
      await addMove(
        from,
        kind: GoalMoveKind.takeOut,
        amount: amount,
        period: period,
        day: day,
      ),
      await addMove(
        to,
        kind: GoalMoveKind.setAside,
        amount: amount,
        period: period,
        day: day,
      ),
    ],
  );

  /// Takes moves back. Refuses when the money has been spent meanwhile.
  Future<void> removeMoves(List<String> ids) =>
      _writeMoves(ids, Value(nowMillis()));

  Future<void> restoreMoves(List<String> ids) => _db.transaction(() async {
    await _writeMoves(ids, const Value(null));
    final moves = await (_db.select(
      _db.goalMoves,
    )..where((m) => m.id.isIn(ids))).get();
    await bringBack({for (final move in moves) move.goalId});
  });

  /// Brings back those of the goals that were deleted while nothing was in them,
  /// because Undo has just put something there again.
  Future<void> bringBack(Set<String?> ids) =>
      (_db.update(
        _db.goals,
      )..where((g) => g.id.isIn(ids.nonNulls) & g.deletedAt.isNotNull())).write(
        GoalsCompanion(
          deletedAt: const Value(null),
          updatedAt: Value(nowMillis()),
        ),
      );

  Future<void> _writeMoves(List<String> ids, Value<int?> deletedAt) =>
      _db.transaction(() async {
        await (_db.update(_db.goalMoves)..where((m) => m.id.isIn(ids))).write(
          GoalMovesCompanion(
            deletedAt: deletedAt,
            updatedAt: Value(nowMillis()),
          ),
        );
        final moves = await (_db.select(
          _db.goalMoves,
        )..where((m) => m.id.isIn(ids))).get();
        await expectEnoughIn({for (final move in moves) move.goalId});
      });

  /// Throws when one of these goals would have paid more than was in it. Other
  /// goals are left out, so that a problem in one never blocks the rest.
  Future<void> expectEnoughIn(Set<String?> ids) async {
    // Any month will do, because balances do not depend on it.
    final any = MonthCalendar(const StartDay(1)).containing(Day(2000, 1, 1));
    for (final view in await all(any)) {
      if (ids.contains(view.goal.id) && view.balance < 0) {
        throw const NotEnoughInGoalException();
      }
    }
  }

  /// Ends a goal. What is still in it goes [to] another goal or back into the
  /// month, or stays saved with [keep]. Returns the moves for [reopen].
  /// [recordedAt] is as in [addMove], for money that goes back into the month.
  Future<List<String>> finish(
    GoalView view, {
    required Period period,
    required Day day,
    String? to,
    bool keep = false,
    int? recordedAt,
  }) => _db.transaction(() async {
    final id = view.goal.id;
    final amount = view.balance;
    final moves = keep || amount <= 0
        ? const <String>[]
        : to != null
        ? await transfer(
            from: id,
            to: to,
            amount: amount,
            period: period,
            day: day,
          )
        : [
            await addMove(
              id,
              kind: GoalMoveKind.takeOut,
              amount: amount,
              period: period,
              day: day,
              recordedAt: recordedAt,
            ),
          ];
    await setState(id, GoalState.done);
    return moves;
  });

  /// Undoes [finish].
  Future<void> reopen(GoalView view, List<String> moves) =>
      _db.transaction(() async {
        await removeMoves(moves);
        await setState(view.goal.id, view.goal.state);
      });

  /// Everything that changed what is in a goal, newest first.
  Stream<List<GoalEvent>> watchHistory(String goalId) => _db
      .customSelect(
        'SELECT id, kind, day, amount, \'\' AS name, created_at '
        'FROM goal_moves WHERE goal_id = ?1 AND deleted_at IS NULL '
        'UNION ALL SELECT e.id, e.kind, e.day, e.from_goal, '
        'coalesce(nullif(e.note, \'\'), c.name, \'\'), e.created_at '
        'FROM entries e LEFT JOIN categories c ON c.id = e.category_id '
        'WHERE e.goal_id = ?1 AND e.from_goal > 0 AND e.deleted_at IS NULL '
        'UNION ALL SELECT i.id, CASE i.status WHEN \'paid\' THEN \'bill\' '
        'ELSE \'openBill\' END, coalesce(i.due_date, m.start_day), '
        'min(i.from_goal, coalesce(i.actual, i.planned)), i.name, i.created_at '
        'FROM fixed_items i JOIN budget_months m ON m.id = i.month_id '
        'WHERE i.goal_id = ?1 AND i.from_goal > 0 AND i.deleted_at IS NULL '
        'AND i.status <> \'skipped\' '
        'ORDER BY day DESC, created_at DESC',
        variables: [Variable(goalId)],
        readsFrom: {
          _db.goalMoves,
          _db.entries,
          _db.categories,
          _db.fixedItems,
          _db.budgetMonths,
        },
      )
      .map(
        (row) => GoalEvent(
          id: row.read<String>('id'),
          kind: GoalEventKind.values.byName(row.read<String>('kind')),
          day: Day.parse(row.read<String>('day')),
          amount: row.read<int>('amount'),
          name: row.read<String>('name'),
        ),
      )
      .watch();

  /// Deletes a goal that nothing was ever done with. Any other is finished
  /// instead, so that past months keep adding up.
  Future<bool> deleteIfUnused(String id) => _db.transaction(() async {
    final used = await _db
        .customSelect(
          'SELECT EXISTS(SELECT 1 FROM goal_moves WHERE goal_id = ?1 '
          'AND deleted_at IS NULL) OR EXISTS(SELECT 1 FROM entries '
          'WHERE goal_id = ?1 AND deleted_at IS NULL) OR EXISTS(SELECT 1 '
          'FROM fixed_items WHERE goal_id = ?1 AND deleted_at IS NULL) '
          'AS used',
          variables: [Variable(id)],
        )
        .getSingle();
    if (used.read<int>('used') == 1) return false;
    await _write(id, GoalsCompanion(deletedAt: Value(nowMillis())));
    return true;
  });

  /// Deletes a goal with everything that was set aside for it, which is then back
  /// in its months. The IDs of those moves are for [undoDelete]. Null, and nothing
  /// changes, when something was paid from it: that would no longer add up.
  Future<List<String>?> deleteWithMoves(String id) => _db.transaction(() async {
    final isPaidFrom = await _db
        .customSelect(
          'SELECT EXISTS(SELECT 1 FROM entries WHERE goal_id = ?1 '
          'AND deleted_at IS NULL) OR EXISTS(SELECT 1 FROM fixed_items '
          'WHERE goal_id = ?1 AND deleted_at IS NULL) AS used',
          variables: [Variable(id)],
        )
        .getSingle();
    if (isPaidFrom.read<int>('used') == 1) return null;
    final moves = await (_db.select(
      _db.goalMoves,
    )..where((m) => m.goalId.equals(id) & m.deletedAt.isNull())).get();
    final ids = [for (final move in moves) move.id];
    // All of them at once, so that it is never below zero.
    await (_db.update(_db.goalMoves)..where((m) => m.id.isIn(ids))).write(
      GoalMovesCompanion(
        deletedAt: Value(nowMillis()),
        updatedAt: Value(nowMillis()),
      ),
    );
    await _write(id, GoalsCompanion(deletedAt: Value(nowMillis())));
    return ids;
  });

  Future<void> undoDelete(String id, List<String> moves) =>
      _db.transaction(() async {
        await restore(id);
        await restoreMoves(moves);
      });

  Future<void> restore(String id) =>
      _write(id, const GoalsCompanion(deletedAt: Value(null)));

  /// When the next round of [goal] is due: the first repeat that is not over on
  /// [day]. Always counted from the day first chosen, so the 31st stays the 31st.
  static Day? nextDate(Goal goal, Day day) {
    final date = goal.date;
    if (date == null) return null;
    final months = goal.repeatMonths ?? 12;
    for (var step = months; ; step += months) {
      final next = Day.clamped(
        date.year,
        date.month + step,
        goal.dueDay ?? date.day,
      );
      if (next >= day) return next;
    }
  }

  /// Starts the next round of a cost that comes again. What is left over from
  /// this one moves along. Null when that was done before.
  Future<({String id, List<String> moves})?> startNext(
    GoalView view, {
    required Period period,
    required Day day,
  }) => _db.transaction(() async {
    final goal = view.goal;
    if ((await one(goal.id, period))?.goal.state == GoalState.done) return null;
    final id = await add(
      name: goal.name,
      type: goal.type,
      target: goal.target,
      date: nextDate(goal, day),
      dueDay: goal.dueDay,
      monthly: goal.monthly,
      repeatMonths: goal.repeatMonths,
    );
    await _write(id, GoalsCompanion(rank: Value(goal.rank)));
    final moves = view.balance > 0
        ? await transfer(
            from: goal.id,
            to: id,
            amount: view.balance,
            period: period,
            day: day,
          )
        : const <String>[];
    await setState(goal.id, GoalState.done);
    return (id: id, moves: moves);
  });

  /// Undoes [startNext], unless the new goal has been used meanwhile.
  Future<void> undoNext(
    GoalView view,
    ({String id, List<String> moves}) next,
  ) => _db.transaction(() async {
    await removeMoves(next.moves);
    if (!await deleteIfUnused(next.id)) throw const NotEnoughInGoalException();
    await setState(view.goal.id, view.goal.state);
  });

  /// The monthly amount from [period] on. The past does not change.
  Future<void> setMonthlyAmount(int amount, {required Period period}) => _db
      .into(_db.goalAmounts)
      .insertOnConflictUpdate(
        GoalAmountsCompanion.insert(
          fromMonth: period.id,
          amount: amount,
          updatedAt: Value(nowMillis()),
          deletedAt: const Value(null),
        ),
      );

  /// Sets limits from [period] on. A null amount removes one.
  Future<void> setLimits(Map<String, int?> limits, {required Period period}) =>
      _db.transaction(() async {
        for (final MapEntry(:key, :value) in limits.entries) {
          await _db
              .into(_db.limits)
              .insertOnConflictUpdate(
                LimitsCompanion.insert(
                  fromMonth: period.id,
                  subject: key,
                  amount: Value(value),
                  updatedAt: Value(nowMillis()),
                  deletedAt: const Value(null),
                ),
              );
        }
      });

  Future<void> _write(String id, GoalsCompanion change) =>
      (_db.update(_db.goals)..where((g) => g.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );
}
