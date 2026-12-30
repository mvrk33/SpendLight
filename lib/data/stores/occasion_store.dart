import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../domain/note_key.dart';
import '../../domain/occasions.dart';
import '../db/app_database.dart';
import '../db/reloading.dart';
import '../db/tables.dart' show nowMillis;

/// One cost with what was paid for it, now and the last time.
final class CostView {
  const CostView({
    required this.row,
    required this.sum,
    required this.lastTime,
  });

  final OccasionItemRow row;
  final OccasionCost sum;

  /// What the same cost came to in the occasion of this name before. Null when
  /// there was none.
  final int? lastTime;

  String get id => row.id;
  String get name => row.name;
}

/// An occasion with its costs and what was spent on it.
final class OccasionView {
  const OccasionView({
    required this.row,
    required this.costs,
    required this.sum,
    required this.expenses,
    required this.goalId,
  });

  final OccasionRow row;

  /// In their order.
  final List<CostView> costs;
  final OccasionSum sum;

  /// How many expenses belong to it.
  final int expenses;

  /// The goal that saves for it, unless that was deleted.
  final String? goalId;

  String get id => row.id;
  String get name => row.name;
  bool get isDone => row.doneAt != null;

  /// How many days it lasts.
  int get length => switch (row.endDay) {
    final end? => end.daysSince(row.startDay) + 1,
    null => 1,
  };

  OccasionTime time(Day today) =>
      occasionTime(start: row.startDay, end: row.endDay, today: today);

  bool isOver(Day today) => time(today).phase == OccasionPhase.past;

  /// Whether the page for a new expense asks about it.
  bool isNear(Day today) =>
      !isDone &&
      isOccasionNear(
        kind: row.kind,
        start: row.startDay,
        end: row.endDay,
        today: today,
      );
}

/// A cost that is about to be added.
typedef NewCost = ({String name, String? categoryId, int planned});

/// An expense in the list of an occasion, or one that can join it.
final class OccasionExpense {
  const OccasionExpense({
    required this.entry,
    required this.cameBack,
    required this.category,
  });

  final EntryRow entry;
  final int cameBack;
  final CategoryRow? category;
}

/// What [OccasionStore.undoPlace] needs.
final class PlaceUndo {
  const PlaceUndo._(this._to, this._before);

  final OccasionPlace _to;

  /// Where every expense was that has been moved.
  final Map<String, OccasionPlace> _before;

  int get moved => _before.length;
}

/// Reads and changes occasions. An expense only ever points at one: nothing here
/// touches an amount or what is left of a month.
class OccasionStore {
  const OccasionStore(this._db);

  static const _uuid = Uuid();

  final AppDatabase _db;

  /// See [inOrder].
  Stream<List<OccasionView>> watch(Day today) => reloading(_db, [
    _db.occasions,
    _db.occasionItems,
    _db.entries,
    _db.goals,
  ], () async => inOrder(await all(), today));

  /// Those that are running or to come first, by their day. Then those that are
  /// over but not finished, and then the finished ones, the latest first.
  static List<OccasionView> inOrder(List<OccasionView> views, Day today) {
    int rank(OccasionView view) => view.isDone
        ? 2
        : view.isOver(today)
        ? 1
        : 0;
    return [...views]..sort((a, b) {
      final byRank = rank(a) - rank(b);
      if (byRank != 0) return byRank;
      final byDay = a.row.startDay.compareTo(b.row.startDay);
      return rank(a) == 0 ? byDay : -byDay;
    });
  }

  /// The occasions that are there. An expense of one that was deleted still
  /// points at it, but is like any other until that is restored.
  Future<Set<String>> ids() async => {
    for (final row in await (_db.select(
      _db.occasions,
    )..where((o) => o.deletedAt.isNull())).get())
      row.id,
  };

  Future<List<OccasionView>> all() => _db.transaction(() async {
    final rows = await (_db.select(
      _db.occasions,
    )..where((o) => o.deletedAt.isNull())).get();
    if (rows.isEmpty) return const [];
    final items = <String, List<OccasionItemRow>>{};
    for (final item
        in await (_db.select(_db.occasionItems)
              ..where((i) => i.deletedAt.isNull())
              ..orderBy([
                (i) => OrderingTerm.asc(i.rank),
                (i) => OrderingTerm.asc(i.rowId),
              ]))
            .get()) {
      (items[item.occasionId] ??= []).add(item);
    }
    final goals = {
      for (final goal in await (_db.select(
        _db.goals,
      )..where((g) => g.deletedAt.isNull())).get())
        goal.id,
    };

    // What came back is found through its expense, whichever month it came in.
    final spent = <String, Map<String?, int>>{};
    final counts = <String, int>{};
    for (final row
        in await _db
            .customSelect(
              'SELECT e.occasion_id AS id, e.occasion_item_id AS item, '
              'count(*) AS n, sum(e.amount - coalesce((SELECT sum(b.amount) '
              'FROM entries b WHERE b.refers_to = e.id '
              'AND b.deleted_at IS NULL), 0)) AS total FROM entries e '
              'WHERE e.occasion_id IS NOT NULL AND e.deleted_at IS NULL '
              "AND e.kind = 'expense' "
              'GROUP BY e.occasion_id, e.occasion_item_id',
            )
            .get()) {
      final id = row.read<String>('id');
      (spent[id] ??= {})[row.readNullable<String>('item')] = row.read<int>(
        'total',
      );
      counts[id] = (counts[id] ?? 0) + row.read<int>('n');
    }

    final sums = <String, OccasionSum>{};
    final past = <String, PastOccasion>{};
    for (final row in rows) {
      final paid = {...?spent[row.id]};
      final own = items[row.id] ?? const [];
      final costs = [
        for (final item in own)
          OccasionCost(
            planned: item.planned,
            spent: paid.remove(item.id) ?? 0,
            // Nothing more is paid once all of it is over.
            isSettled: item.doneAt != null || row.doneAt != null,
          ),
      ];
      sums[row.id] = OccasionSum(
        budget: row.budget,
        costs: costs,
        // Also what was paid for a cost that is no longer on the list.
        other: paid.values.fold(0, (sum, amount) => sum + amount),
      );
      past[row.id] = (
        name: row.name,
        kind: row.kind,
        start: row.startDay,
        costs: [
          for (final (index, item) in own.indexed)
            (name: item.name, paid: costs[index].spent),
        ],
      );
    }

    final views = [
      for (final row in rows)
        () {
          final before = paidLastTime(
            name: row.name,
            kind: row.kind,
            start: row.startDay,
            others: past.values,
          );
          return OccasionView(
            row: row,
            costs: [
              for (final (index, item) in (items[row.id] ?? const []).indexed)
                CostView(
                  row: item,
                  sum: sums[row.id]!.costs[index],
                  lastTime: before[nameKey(item.name)],
                ),
            ],
            sum: sums[row.id]!,
            expenses: counts[row.id] ?? 0,
            goalId: goals.contains(row.goalId) ? row.goalId : null,
          );
        }(),
    ];
    return views..sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      final order = a.row.startDay.compareTo(b.row.startDay);
      return a.isDone ? -order : order;
    });
  });

  Future<OccasionView?> one(String id) async =>
      (await all()).where((o) => o.id == id).firstOrNull;

  /// With [like], the costs of that occasion come along as they were planned,
  /// but nothing that was paid and no tick.
  Future<String> add({
    required String name,
    required OccasionKind kind,
    required Day start,
    Day? end,
    int? budget,
    List<NewCost> costs = const [],
    String? like,
  }) => _db.transaction(() async {
    final id = _uuid.v4();
    await _db
        .into(_db.occasions)
        .insert(
          OccasionsCompanion.insert(
            id: id,
            name: name,
            kind: kind,
            budget: Value(budget),
            startDay: start,
            endDay: Value(_endOf(start, end)),
          ),
        );
    final copied = like == null
        ? const <OccasionItemRow>[]
        : await _items(like);
    for (final cost in [
      for (final item in copied)
        (name: item.name, categoryId: item.categoryId, planned: item.planned),
      ...costs,
    ]) {
      await _insertCost(id, cost);
    }
    return id;
  });

  Future<void> update(
    String id, {
    required String name,
    required OccasionKind kind,
    required Day start,
    required Day? end,
    required int? budget,
  }) => _write(
    id,
    OccasionsCompanion(
      name: Value(name),
      kind: Value(kind),
      budget: Value(budget),
      startDay: Value(start),
      endDay: Value(_endOf(start, end)),
    ),
  );

  /// One day needs no end.
  static Day? _endOf(Day start, Day? end) =>
      end == null || end <= start ? null : end;

  /// Marks it as over, or open again. It stays to be looked at.
  Future<void> setDone(String id, {required bool isDone}) => _write(
    id,
    OccasionsCompanion(doneAt: Value(isDone ? nowMillis() : null)),
  );

  /// Its expenses stay as they are. They only find their way back to it when it
  /// is restored.
  Future<void> delete(String id) =>
      _write(id, OccasionsCompanion(deletedAt: Value(nowMillis())));

  Future<void> restore(String id) =>
      _write(id, const OccasionsCompanion(deletedAt: Value(null)));

  /// Which goal saves for it. Its expenses are not paid by it because of that:
  /// every expense says so itself.
  Future<void> setGoal(String id, String? goalId) =>
      _write(id, OccasionsCompanion(goalId: Value(goalId)));

  /// Makes a goal with [addGoal] and connects it, both or neither.
  Future<void> addGoal(String id, Future<String> Function() addGoal) =>
      _db.transaction(() async => setGoal(id, await addGoal()));

  // Costs

  Future<List<OccasionItemRow>> _items(String occasionId) =>
      (_db.select(_db.occasionItems)
            ..where(
              (i) => i.occasionId.equals(occasionId) & i.deletedAt.isNull(),
            )
            ..orderBy([
              (i) => OrderingTerm.asc(i.rank),
              (i) => OrderingTerm.asc(i.rowId),
            ]))
          .get();

  /// At the end of the list.
  Future<String> addCost(String occasionId, NewCost cost) =>
      _db.transaction(() => _insertCost(occasionId, cost));

  Future<String> _insertCost(String occasionId, NewCost cost) async {
    final last = _db.occasionItems.rank.max();
    final row =
        await (_db.selectOnly(_db.occasionItems)
              ..addColumns([last])
              ..where(_db.occasionItems.occasionId.equals(occasionId)))
            .getSingle();
    final id = _uuid.v4();
    await _db
        .into(_db.occasionItems)
        .insert(
          OccasionItemsCompanion.insert(
            id: id,
            occasionId: occasionId,
            name: cost.name,
            planned: cost.planned,
            categoryId: Value(await _offered(cost.categoryId)),
            rank: (row.read(last) ?? -1) + 1,
          ),
        );
    return id;
  }

  /// The category, unless it is no longer there to be chosen.
  Future<String?> _offered(String? categoryId) async {
    if (categoryId == null) return null;
    final row =
        await (_db.select(_db.categories)..where(
              (c) =>
                  c.id.equals(categoryId) &
                  c.deletedAt.isNull() &
                  c.archivedAt.isNull(),
            ))
            .getSingleOrNull();
    return row?.id;
  }

  Future<void> updateCost(String id, NewCost cost) => _writeCost(
    id,
    OccasionItemsCompanion(
      name: Value(cost.name),
      planned: Value(cost.planned),
      categoryId: Value(cost.categoryId),
    ),
  );

  /// Nothing more will be paid for it, or something may be after all.
  Future<void> setSettled(String costId, {required bool isSettled}) =>
      _writeCost(
        costId,
        OccasionItemsCompanion(doneAt: Value(isSettled ? nowMillis() : null)),
      );

  /// What was paid for it stays part of the occasion.
  Future<void> deleteCost(String id) =>
      _writeCost(id, OccasionItemsCompanion(deletedAt: Value(nowMillis())));

  Future<void> restoreCost(String id) =>
      _writeCost(id, const OccasionItemsCompanion(deletedAt: Value(null)));

  // Expenses

  /// Says what expenses are for. Leaves out what is no expense, and forgets a
  /// cost that is not one of that occasion. When the occasion itself is gone,
  /// nothing changes.
  Future<PlaceUndo> place(Iterable<String> entryIds, OccasionPlace to) =>
      _db.transaction(() async {
        final place = await _checked(to);
        final before = <String, OccasionPlace>{};
        if (place == null) return PlaceUndo._(to, before);
        for (final id in entryIds.toSet()) {
          final entry =
              await (_db.select(_db.entries)
                    ..where((e) => e.id.equals(id) & e.deletedAt.isNull()))
                  .getSingleOrNull();
          if (entry == null || entry.kind != EntryKind.expense) continue;
          final old = (id: entry.occasionId, costId: entry.occasionItemId);
          if (old == place) continue;
          before[id] = old;
          await _writePlace(id, place);
        }
        return PlaceUndo._(place, before);
      });

  /// A choice that was made since then stays.
  Future<void> undoPlace(PlaceUndo undo) => _db.transaction(() async {
    for (final MapEntry(key: id, value: old) in undo._before.entries) {
      final entry = await (_db.select(
        _db.entries,
      )..where((e) => e.id.equals(id))).getSingleOrNull();
      if (entry == null) continue;
      if ((id: entry.occasionId, costId: entry.occasionItemId) != undo._to) {
        continue;
      }
      await _writePlace(id, old);
    }
  });

  Future<OccasionPlace?> _checked(OccasionPlace place) async {
    final (:id, :costId) = place;
    if (id == null) return nowhere;
    final occasion = await (_db.select(
      _db.occasions,
    )..where((o) => o.id.equals(id) & o.deletedAt.isNull())).getSingleOrNull();
    if (occasion == null) return null;
    final isOfIt = (await _items(id)).any((item) => item.id == costId);
    return (id: id, costId: isOfIt ? costId : null);
  }

  /// Everything that belongs to it, newest first.
  Stream<List<OccasionExpense>> watchExpenses(String id) => reloading(_db, [
    _db.entries,
    _db.categories,
  ], () => _expenses(_db.entries.occasionId.equals(id)));

  /// The latest [limit] expenses of the day [on] that were added after [since], in
  /// UTC milliseconds, for an occasion or not. Those that count in
  /// `LedgerStore.watchSpentSince`.
  Stream<List<OccasionExpense>> watchAddedSince(
    int since, {
    required Day on,
    int limit = 10,
  }) => reloading(
    _db,
    [_db.entries, _db.categories],
    () => _expenses(
      _db.entries.createdAt.isBiggerOrEqualValue(since) &
          _db.entries.day.equalsValue(on),
      limit: limit,
    ),
  );

  /// The latest [limit] expenses that belong to no occasion that is still there,
  /// from any month, newest first.
  Stream<List<OccasionExpense>> watchFree({int limit = 5000}) => reloading(
    _db,
    [_db.entries, _db.categories, _db.occasions],
    () => _expenses(
      _db.entries.occasionId.isNull() |
          _db.entries.occasionId.isInQuery(
            _db.selectOnly(_db.occasions)
              ..addColumns([_db.occasions.id])
              ..where(_db.occasions.deletedAt.isNotNull()),
          ),
      limit: limit,
    ),
  );

  Future<List<OccasionExpense>> _expenses(
    Expression<bool> filter, {
    int? limit,
  }) => _db.transaction(() async {
    final query = _db.select(_db.entries)
      ..where(
        (e) =>
            filter &
            e.deletedAt.isNull() &
            e.kind.equalsValue(EntryKind.expense),
      )
      ..orderBy([
        (e) => OrderingTerm.desc(e.day),
        (e) => OrderingTerm.desc(e.createdAt),
        (e) => OrderingTerm.desc(e.rowId),
      ]);
    if (limit != null) query.limit(limit);
    final rows = await query.get();
    final categories = {
      for (final category in await _db.select(_db.categories).get())
        category.id: category,
    };
    final back = {
      for (final row
          in await _db
              .customSelect(
                'SELECT refers_to AS id, sum(amount) AS total FROM entries '
                'WHERE refers_to IS NOT NULL AND deleted_at IS NULL '
                'GROUP BY refers_to',
              )
              .get())
        row.read<String>('id'): row.read<int>('total'),
    };
    return [
      for (final row in rows)
        OccasionExpense(
          entry: row,
          cameBack: back[row.id] ?? 0,
          category: categories[row.categoryId],
        ),
    ];
  });

  Future<void> _writePlace(String entryId, OccasionPlace place) =>
      (_db.update(_db.entries)..where((e) => e.id.equals(entryId))).write(
        EntriesCompanion(
          occasionId: Value(place.id),
          occasionItemId: Value(place.costId),
          updatedAt: Value(nowMillis()),
        ),
      );

  Future<void> _write(String id, OccasionsCompanion change) =>
      (_db.update(_db.occasions)..where((o) => o.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );

  Future<void> _writeCost(String id, OccasionItemsCompanion change) =>
      (_db.update(_db.occasionItems)..where((i) => i.id.equals(id))).write(
        change.copyWith(updatedAt: Value(nowMillis())),
      );
}
