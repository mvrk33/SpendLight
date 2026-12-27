import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';

const shopping = 'builtin-shopping';
const groceries = 'builtin-groceries';
const eatingOut = 'builtin-eatingOut';
const cash = 'builtin-cash';
const cardBill = 'builtin-cardBill';

const startDay = StartDay(1);
final calendar = MonthCalendar(startDay);
final april = Period.startingIn(2027, 4, startDay);
final may = Period.startingIn(2027, 5, startDay);
final today = Day(2027, 4, 12);

void main() {
  late AppDatabase db;
  late LedgerStore store;
  setUp(() {
    db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  Future<String> spend(
    String note, {
    int amount = 20000,
    Day? day,
    String? category = shopping,
  }) => store.addEntry(
    amount: amount,
    day: day ?? today,
    calendar: calendar,
    categoryId: category,
    note: note,
  );
  Future<String> comesBack(String expenseId, int amount, Day day) =>
      store.saveMoneyBack(
        expenseId: expenseId,
        amount: amount,
        day: day,
        calendar: calendar,
      );
  Future<String?> categoryOf(String id) async => (await (db.select(
    db.entries,
  )..where((e) => e.id.equals(id))).getSingle()).categoryId;

  /// Saves an expense differently, and says what else would be offered.
  Future<List<String>> change(
    String id, {
    String? to = groceries,
    String? note,
    Day? day,
  }) async {
    final before = (await store.entry(id))!;
    await store.updateEntry(
      id,
      amount: before.amount,
      day: day ?? before.day,
      calendar: calendar,
      categoryId: to,
      note: note ?? before.note,
    );
    return store.othersLike(before);
  }

  group('the others', () {
    test('have the same note and the old category', () async {
      final changed = await spend('Blinkit');
      final same = await spend('blinkit!', day: Day(2027, 4, 2));
      final numbered = await spend('Blinkit 2', day: Day(2027, 4, 30));
      await spend('Blinkit Diwali');
      await spend('Blinkit', category: eatingOut);
      await spend('Blinkit', category: groceries);
      await spend('Blinkit', category: null);
      expect(await change(changed), unorderedEquals([same, numbered]));
    });

    test('are live expenses of the same month', () async {
      final changed = await spend('Blinkit');
      await spend('Blinkit', day: Day(2027, 3, 31));
      await spend('Blinkit', day: Day(2027, 5, 1));
      await store.deleteEntry(await spend('Blinkit'));
      final refunded = await spend('Blinkit');
      await comesBack(refunded, 5000, today);
      expect(await change(changed), [refunded]);
    });

    test('are found in the month as the user has it', () async {
      final salaryMonths = MonthCalendar(const StartDay(25));
      Future<String> spendOn(Day day) => store.addEntry(
        amount: 500,
        day: day,
        calendar: salaryMonths,
        categoryId: shopping,
        note: 'Blinkit',
      );
      final changed = await spendOn(Day(2027, 4, 2));
      await spendOn(Day(2027, 3, 24));
      final first = await spendOn(Day(2027, 3, 25));
      final last = await spendOn(Day(2027, 4, 24));
      await spendOn(Day(2027, 4, 25));
      final before = (await store.entry(changed))!;
      // Another day of the same month, although of another calendar month.
      await store.updateEntry(
        changed,
        amount: 500,
        day: Day(2027, 3, 30),
        calendar: salaryMonths,
        categoryId: groceries,
        note: 'Blinkit',
      );
      expect(await store.othersLike(before), unorderedEquals([first, last]));
    });

    test('are found in Indian scripts', () async {
      for (final (note, same, other) in [
        ('किराना', 'किराना 2', 'किराया'),
        ('क्\u200Dषेत्र', 'क्षेत्र', 'क्षत्र'),
        ('மளிகை', ' மளிகை!', 'மளிகை கடை'),
        ('ചായ', 'ചായ ൨', 'ചോറ്'),
      ]) {
        final changed = await spend(note);
        final match = await spend(same);
        await spend(other);
        expect(await change(changed), [match], reason: note);
      }
    });

    test('are found by the note as it is saved now', () async {
      final changed = await spend('Blinkit');
      await spend('Blinkit');
      final sabzi = await spend('Sabzi');
      expect(await change(changed, note: 'sabzi'), [sabzi]);
    });

    test('are left alone when nothing can be told from the change', () async {
      for (final (from, to, note, day) in [
        // The same category, no note, and a note of numbers only.
        (shopping, shopping, 'Blinkit', today),
        (shopping, groceries, '', today),
        (shopping, groceries, '250', today),
        // Moved to another month.
        (shopping, groceries, 'Blinkit', Day(2027, 5, 1)),
        (cash, groceries, 'Blinkit', today),
        (cardBill, groceries, 'Blinkit', today),
        (shopping, cash, 'Blinkit', today),
        (shopping, cardBill, 'Blinkit', today),
        (null, groceries, 'Blinkit', today),
        (shopping, null, 'Blinkit', today),
      ]) {
        final changed = await spend(note, category: from);
        await spend(note, category: from);
        expect(
          await change(changed, to: to, day: day),
          isEmpty,
          reason: '$from to $to, "$note", $day',
        );
        await db.delete(db.entries).go();
      }
    });

    test('are not offered for one that is gone, or for income', () async {
      final gone = await spend('Blinkit');
      await spend('Blinkit');
      final before = (await store.entry(gone))!;
      await store.deleteEntry(gone);
      expect(await store.othersLike(before), isEmpty);

      final income = await store.addEntry(
        amount: 100,
        day: today,
        calendar: calendar,
        kind: EntryKind.income,
        note: 'Blinkit',
      );
      expect(await store.othersLike((await store.entry(income))!), isEmpty);
    });
  });

  group('moving', () {
    test('changes only the category, and Undo brings each back', () async {
      await store.setSalary(5000000, period: april, onlyThisMonth: false);
      final goals = GoalStore(db);
      final goal = await goals.add(
        name: 'Party',
        type: GoalType.want,
        target: 90000,
        opening: 50000,
      );
      final one = await store.addEntry(
        amount: 30000,
        day: today,
        calendar: calendar,
        categoryId: shopping,
        note: 'Blinkit',
        goalId: goal,
        fromGoal: 6000,
      );
      final other = await spend('Blinkit', category: eatingOut);
      final untouched = await spend('Blinkit');
      final sameMonth = await comesBack(one, 5000, today);
      final later = await comesBack(one, 7000, Day(2027, 5, 3));

      Future<List<EntryRow>> rows() => (db.select(
        db.entries,
      )..orderBy([(e) => OrderingTerm.asc(e.id)])).get();
      Future<List<int?>> lefts() async => [
        for (final period in [april, may])
          (await store.month(period, calendar)).summary(today).left,
        (await goals.one(goal, april))!.balance,
      ];
      // Everything but the category and when it was changed.
      Object plain(EntryRow row) =>
          row.copyWith(categoryId: const Value(null), updatedAt: 0);
      final before = await rows();
      final leftBefore = await lefts();

      final move = await store.moveToCategory([one, other], groceries);
      expect(move.moved, 2);
      for (final id in [one, other, sameMonth, later]) {
        expect(await categoryOf(id), groceries);
      }
      expect(await categoryOf(untouched), shopping);
      expect((await rows()).map(plain), before.map(plain));
      expect(await lefts(), leftBefore);

      await store.undoMove(move);
      expect(await categoryOf(one), shopping);
      expect(await categoryOf(other), eatingOut);
      expect(await categoryOf(sameMonth), shopping);
      expect(await categoryOf(later), shopping);
      expect((await rows()).map(plain), before.map(plain));
      expect(await lefts(), leftBefore);
    });

    test('counts only what was really moved', () async {
      final there = await spend('Blinkit', category: groceries);
      final gone = await spend('Blinkit');
      await store.deleteEntry(gone);
      final one = await spend('Blinkit');
      final back = await comesBack(one, 5000, today);
      final move = await store.moveToCategory([
        there,
        gone,
        one,
        one,
        back,
        'unknown',
      ], groceries);
      expect(move.moved, 1);
      await store.undoMove(move);
      expect(await categoryOf(there), groceries);
      expect(await categoryOf(one), shopping);
      expect((await store.moveToCategory([], groceries)).moved, 0);
    });

    test('takes along removed money back, which can be restored', () async {
      final one = await spend('Blinkit');
      final back = await comesBack(one, 5000, today);
      await store.deleteEntry(back);
      await store.moveToCategory([one], groceries);
      await store.restoreEntries([back]);
      expect(await categoryOf(back), groceries);
    });

    test('is all or nothing', () async {
      final one = await spend('Blinkit');
      final other = await spend('Blinkit');
      await db.customStatement(
        "CREATE TRIGGER stop BEFORE UPDATE ON entries WHEN old.id = '$other' "
        "BEGIN SELECT RAISE(ABORT, 'stop'); END",
      );
      await expectLater(
        store.moveToCategory([one, other], groceries),
        throwsA(anything),
      );
      expect(await categoryOf(one), shopping);
    });

    test('and Undo take along what happened to money back meanwhile', () async {
      final one = await spend('Blinkit');
      final removed = await comesBack(one, 5000, today);
      final move = await store.moveToCategory([one], groceries);
      final added = await comesBack(one, 7000, Day(2027, 5, 3));
      await store.deleteEntry(removed);
      await store.undoMove(move);
      await store.restoreEntries([removed]);
      for (final id in [one, removed, added]) {
        expect(await categoryOf(id), shopping);
      }
    });

    test('is undone for an expense that was removed meanwhile', () async {
      final one = await spend('Blinkit');
      final back = await comesBack(one, 5000, today);
      final move = await store.moveToCategory([one], groceries);
      final removed = await store.deleteEntry(one);
      await store.undoMove(move);
      await store.restoreEntries(removed);
      expect(await categoryOf(one), shopping);
      expect(await categoryOf(back), shopping);
    });

    test('is not undone into a category that was deleted', () async {
      final categories = CategoryStore(db);
      final own = await categories.add(
        name: 'Mine',
        bucket: Bucket.want,
        icon: 'fun',
      );
      final one = await spend('Blinkit', category: own);
      final none = await spend('Blinkit', category: null);
      final move = await store.moveToCategory([one, none], groceries);
      await categories.delete(own, moveTo: eatingOut);
      await store.undoMove(move);
      expect(await categoryOf(one), groceries);
      expect(await categoryOf(none), isNull);
    });

    test('leaves balance checks alone', () async {
      await store.setSalary(5000000, period: april, onlyThisMonth: false);
      final one = await spend('Blinkit');
      await comesBack(one, 5000, today);
      await store.checkBalance(period: april, day: today, inHand: 4000000);
      final after = await spend('Blinkit', amount: 700);
      Future<List<int>> numbers() async {
        final summary = (await store.month(april, calendar)).summary(today);
        return [summary.left, summary.untracked];
      }

      final before = await numbers();
      final move = await store.moveToCategory([one, after], groceries);
      expect(await numbers(), before);
      await store.undoMove(move);
      expect(await numbers(), before);
    });

    test('finds its rows without reading 24,000 entries', () async {
      final plan = await db
          .customSelect(
            "EXPLAIN QUERY PLAN UPDATE entries SET category_id = 'x' "
            "WHERE id = 'a' OR refers_to = 'a'",
          )
          .get();
      final steps = plan.map((row) => row.read<String>('detail')).join('\n');
      expect(steps, contains('entries_by_expense'));
      expect(steps, isNot(contains('SCAN')));
    });

    test('is undone without touching a later choice', () async {
      final one = await spend('Blinkit');
      final other = await spend('Blinkit');
      final move = await store.moveToCategory([one, other], groceries);
      await change(one, to: eatingOut);
      await store.undoMove(move);
      expect(await categoryOf(one), eatingOut);
      expect(await categoryOf(other), shopping);
    });
  });
}
