import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/history_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/occasions.dart';

import 'settle.dart';

final calendar = MonthCalendar(const StartDay(1));
final today = Day(2027, 4, 12);
final april = calendar.containing(today);
final march = calendar.before(april);

void main() {
  late AppDatabase db;
  late OccasionStore store;
  late LedgerStore ledger;
  late String wedding;
  late String hall;
  late String food;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = OccasionStore(db);
    ledger = LedgerStore(db);
    await ledger.setSalary(6000000, period: march, onlyThisMonth: false);
    wedding = await store.add(
      name: 'Wedding',
      kind: OccasionKind.wedding,
      start: Day(2027, 5, 20),
      end: Day(2027, 5, 22),
      budget: 1000000,
      costs: [
        (name: 'Hall', categoryId: 'builtin-family', planned: 500000),
        (name: 'Food', categoryId: null, planned: 300000),
      ],
    );
    [hall, food] = [
      for (final cost in (await store.one(wedding))!.costs) cost.id,
    ];
  });
  tearDown(() => db.close());

  Future<OccasionView> view([String? id]) async =>
      (await store.one(id ?? wedding))!;
  Future<int> left(Period period) async =>
      (await ledger.month(period, calendar)).summary(today).left;
  Future<String> spend(
    int amount, {
    Day? day,
    OccasionPlace? place,
    String? goalId,
    int fromGoal = 0,
  }) => ledger.addEntry(
    amount: amount,
    day: day ?? today,
    calendar: calendar,
    categoryId: 'builtin-other',
    occasion: place,
    goalId: goalId,
    fromGoal: fromGoal,
  );

  test('expenses of several months are one sum, by cost', () async {
    await spend(200000, day: march.start, place: (id: wedding, costId: hall));
    await spend(350000, place: (id: wedding, costId: hall));
    await spend(40000, place: (id: wedding, costId: null));
    await spend(99999);

    final OccasionView(:sum, :costs, :expenses) = await view();
    expect(expenses, 3);
    expect(costs.map((c) => c.sum.spent), [550000, 0]);
    expect(sum.other, 40000);
    expect(sum.spent, 590000);
    expect(sum.open, 300000);
    expect(sum.spare, 110000);
  });

  test('money back lowers it, whenever it came', () async {
    final id = await spend(
      200000,
      day: march.start,
      place: (id: wedding, costId: hall),
    );
    await ledger.saveMoneyBack(
      expenseId: id,
      amount: 50000,
      day: today,
      calendar: calendar,
    );
    expect((await view()).sum.spent, 150000);
    expect((await view()).expenses, 1);
    await ledger.deleteEntry(id);
    expect((await view()).sum.spent, 0);
  });

  test('what a goal pays counts for it, and no month changes', () async {
    final goals = GoalStore(db);
    final goal = await goals.add(
      name: 'Wedding',
      type: GoalType.want,
      target: 1000000,
      opening: 300000,
    );
    await store.setGoal(wedding, goal);
    expect((await view()).goalId, goal);
    final before = await left(april);
    await spend(
      300000,
      place: (id: wedding, costId: food),
      goalId: goal,
      fromGoal: 300000,
    );
    expect(await left(april), before);
    expect((await view()).costs.last.sum.spent, 300000);
  });

  test('nothing done with an occasion changes what is left', () async {
    final id = await spend(200000);
    final before = (await left(march), await left(april));
    Future<void> same() async =>
        expect((await left(march), await left(april)), before);

    await store.place([id], (id: wedding, costId: hall));
    await same();
    await store.setSettled(hall, isSettled: true);
    await same();
    await store.setDone(wedding, isDone: true);
    await same();
    await store.deleteCost(hall);
    await same();
    await store.delete(wedding);
    await same();
  });

  test('a removed cost keeps what was paid for it, and comes back', () async {
    await spend(200000, place: (id: wedding, costId: hall));
    await store.deleteCost(hall);
    expect((await view()).costs.map((c) => c.name), ['Food']);
    expect((await view()).sum.other, 200000);
    await store.restoreCost(hall);
    expect((await view()).costs.first.sum.spent, 200000);
    expect((await view()).sum.other, 0);
  });

  test('a removed occasion leaves its expenses free, and gets them back '
      'when it is restored', () async {
    final id = await spend(200000, place: (id: wedding, costId: hall));
    expect(await store.watchFree().first, isEmpty);
    await store.delete(wedding);
    expect(await store.all(), isEmpty);
    expect(await ledger.entry(id), isNotNull);
    expect((await store.watchFree().first).map((e) => e.entry.id), [id]);
    await store.restore(wedding);
    expect((await view()).sum.spent, 200000);
  });

  test('picking expenses can be undone, but not over a later choice', () async {
    final one = await spend(100);
    final two = await spend(200);
    final income = await ledger.addEntry(
      kind: EntryKind.income,
      amount: 300,
      day: today,
      calendar: calendar,
    );
    final undo = await store.place(
      [one, two, income, 'gone'],
      (id: wedding, costId: food),
    );
    expect(undo.moved, 2);
    expect((await ledger.entry(income))!.occasionId, null);
    await store.place([two], (id: wedding, costId: hall));
    await store.undoPlace(undo);
    expect((await ledger.entry(one))!.occasionId, null);
    expect((await ledger.entry(two))!.occasionItemId, hall);
  });

  test(
    'a cost of another occasion is not taken, nor one that is gone',
    () async {
      final other = await store.add(
        name: 'Goa',
        kind: OccasionKind.trip,
        start: today,
      );
      final id = await spend(100, place: (id: other, costId: hall));
      expect((await ledger.entry(id))!.occasionId, other);
      expect((await ledger.entry(id))!.occasionItemId, null);
      await store.delete(wedding);
      await store.place([id], (id: wedding, costId: null));
      expect((await ledger.entry(id))!.occasionId, other);
    },
  );

  test('changing an expense leaves it where it is unless told', () async {
    final id = await spend(100, place: (id: wedding, costId: hall));
    Future<void> change(OccasionPlace? place) => ledger.updateEntry(
      id,
      amount: 150,
      day: march.start,
      calendar: calendar,
      categoryId: 'builtin-other',
      note: '',
      occasion: place,
    );
    await change(null);
    expect((await ledger.entry(id))!.occasionItemId, hall);
    await change(nowhere);
    expect((await ledger.entry(id))!.occasionId, null);
  });

  test('a copy has the costs and the plan, and says what was paid', () async {
    await spend(520000, place: (id: wedding, costId: hall));
    await store.setSettled(hall, isSettled: true);
    await store.setDone(wedding, isDone: true);
    final next = await store.add(
      name: 'Wedding',
      kind: OccasionKind.wedding,
      start: Day(2028, 5, 20),
      like: wedding,
    );
    final copy = await view(next);
    expect(copy.costs.map((c) => (c.name, c.sum.planned, c.sum.spent)), [
      ('Hall', 500000, 0),
      ('Food', 300000, 0),
    ]);
    expect(copy.costs.any((c) => c.sum.isSettled), isFalse);
    expect(copy.costs.map((c) => c.lastTime), [520000, null]);
    // The one it came from has nothing before it.
    expect((await view()).costs.first.lastTime, null);
  });

  test('open ones come first by day, finished ones last', () async {
    Future<String> add(String name, Day start) =>
        store.add(name: name, kind: OccasionKind.party, start: start);
    final old = await add('Old', Day(2026, 1, 1));
    final older = await add('Older', Day(2025, 1, 1));
    await add('Next', Day(2027, 4, 20));
    for (final id in [old, older]) {
      await store.setDone(id, isDone: true);
    }
    expect((await store.all()).map((o) => o.name), [
      'Next',
      'Wedding',
      'Old',
      'Older',
    ]);
  });

  test('nothing is open any more in one that is finished', () async {
    await spend(200000, place: (id: wedding, costId: hall));
    await store.setDone(wedding, isDone: true);
    expect((await view()).sum.open, 0);
    expect((await view()).sum.spare, 800000);
    expect((await view()).costs.first.sum.under, 300000);
    // The ticks are those of before, once it is open again.
    await store.setDone(wedding, isDone: false);
    expect((await view()).sum.open, 600000);
  });

  test('a goal is made and connected, both or neither', () async {
    final goals = GoalStore(db);
    await store.addGoal(
      wedding,
      () => goals.add(name: 'Wedding', type: GoalType.want, target: 100),
    );
    final id = (await view()).goalId!;
    expect((await goals.one(id, april))!.goal.name, 'Wedding');
    // One that is deleted saves for nothing.
    await goals.deleteIfUnused(id);
    expect((await view()).goalId, null);
    await expectLater(
      store.addGoal(wedding, () async => throw StateError('no')),
      throwsStateError,
    );
  });

  test(
    'a category that is no longer offered is left out of new costs',
    () async {
      await CategoryStore(db).setArchived('builtin-gifts', isArchived: true);
      final id = await store.addCost(wedding, (
        name: 'Gifts',
        categoryId: 'builtin-gifts',
        planned: 0,
      ));
      final cost = (await view()).costs.last;
      expect((cost.id, cost.row.categoryId), (id, null));
    },
  );

  test('several at once never share a sum, also across a year end and once '
      'one is finished', () async {
    final trip = await store.add(
      name: 'Goa',
      kind: OccasionKind.trip,
      start: Day(2026, 12, 30),
      end: Day(2027, 1, 2),
      costs: [(name: 'Hotel', categoryId: null, planned: 90000)],
    );
    final hotel = (await view(trip)).costs.single.id;
    final goals = GoalStore(db);
    final goal = await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 100000,
      opening: 60000,
    );
    await spend(30000, day: Day(2026, 12, 31), place: (id: trip, costId: null));
    final stay = await spend(
      80000,
      day: Day(2027, 1, 1),
      place: (id: trip, costId: hotel),
      goalId: goal,
      fromGoal: 60000,
    );
    await spend(5000, place: (id: wedding, costId: food));
    await store.setDone(trip, isDone: true);
    expect((await view(trip)).sum.spent, 110000);

    // The goal gets its money first, and the occasion counts all of it.
    final before = await left(april);
    await ledger.saveMoneyBack(
      expenseId: stay,
      amount: 70000,
      day: today,
      calendar: calendar,
    );
    expect((await goals.one(goal, april))!.balance, 60000);
    expect(await left(april), before + 10000);
    expect((await view(trip)).costs.single.sum.spent, 10000);
    expect((await view(trip)).sum.spent, 40000);

    await store.place([stay], (id: wedding, costId: food));
    expect((await view(trip)).sum.spent, 30000);
    expect((await view()).costs.last.sum.spent, 15000);
    expect(await left(april), before + 10000);
    // It went to the other one, so removing this one does not take it along.
    final ids = await ledger.deleteEntry(stay);
    expect((await view()).sum.spent, 5000);
    await store.delete(trip);
    await ledger.restoreEntries(ids);
    expect((await view()).sum.spent, 15000);
    expect(await left(april), before + 10000);
  });

  test('what was paid for it never turns into a bill', () async {
    final id = await spend(200000, place: (id: wedding, costId: hall));
    final other = await spend(200000);
    final bill = await ledger.addFixed(
      period: april,
      calendar: calendar,
      name: 'Hall',
      planned: 200000,
      categoryId: 'builtin-other',
    );
    expect(await ledger.payWithEntry(billId: bill, entryId: id), isNull);
    expect(
      await ledger.moveSpendingToFixed(
        id,
        name: 'Hall',
        dueDay: 5,
        calendar: calendar,
      ),
      isNull,
    );
    expect((await view()).sum.spent, 200000);
    expect(
      {
        for (final expense in (await HistoryStore(db).load()).newestFirst)
          expense.id: expense.isForOccasion,
      },
      {id: true, other: false},
    );
  });

  test('what was paid for a deleted one is like any other expense', () async {
    final id = await spend(200000, place: (id: wedding, costId: hall));
    final history = <bool>[];
    final sub = HistoryStore(db)
        .watch()
        .listen((read) => history.add(read.newestFirst.single.isForOccasion));
    await settleStreams();
    await store.delete(wedding);
    await settleStreams();
    await store.restore(wedding);
    await settleStreams();
    expect(history, [true, false, true]);
    await sub.cancel();

    await store.delete(wedding);
    final bill = await ledger.addFixed(
      period: april,
      calendar: calendar,
      name: 'Hall',
      planned: 200000,
      categoryId: 'builtin-other',
    );
    final paid = await ledger.payWithEntry(billId: bill, entryId: id);
    await ledger.undoPayWithEntry(paid!);
    expect(
      await ledger.moveSpendingToFixed(
        id,
        name: 'Hall',
        dueDay: 5,
        calendar: calendar,
      ),
      isNotNull,
    );
  });

  test('an advance of long ago can still be picked', () async {
    final advance = await spend(200000, day: Day(2026, 5, 2));
    await db.batch(
      (batch) => batch.insertAll(db.entries, [
        for (var i = 0; i < 1500; i++)
          EntriesCompanion.insert(
            id: 'chai-$i',
            monthId: april.id,
            kind: EntryKind.expense,
            amount: 2000,
            day: today,
          ),
      ]),
    );
    expect((await store.watchFree().first).last.entry.id, advance);
  });

  test('one day is saved without an end', () async {
    await store.update(
      wedding,
      name: 'Wedding',
      kind: OccasionKind.wedding,
      start: Day(2027, 5, 20),
      end: Day(2027, 5, 20),
      budget: null,
    );
    expect((await view()).row.endDay, null);
    expect((await view()).length, 1);
    expect((await view()).sum.spare, null);
  });
}
