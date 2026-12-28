import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/category_store.dart';

import 'sample_data.dart';

void main() {
  test('what was removed long ago is gone, and totals stay', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await fillSample(db);
    final before = await totals(db);
    final now = DateTime.now();
    int ago(int days) =>
        now.subtract(Duration(days: days)).millisecondsSinceEpoch;
    final month = (await db.select(db.budgetMonths).get()).first.id;
    Future<void> add(String id, {int? removed, String? refersTo}) =>
        db.customStatement(
          'INSERT INTO entries (id, month_id, kind, amount, day, note, '
          'refers_to, created_at, updated_at, deleted_at) '
          "VALUES (?, ?, ?, 5, '2027-05-01', 'secret', ?, 1, 1, ?)",
          [
            id,
            month,
            if (refersTo == null) 'expense' else 'moneyBack',
            refersTo,
            if (removed == null) null else ago(removed),
          ],
        );
    await add('old', removed: 40);
    await add('old-back', removed: 40, refersTo: 'old');
    await add('new-back', removed: 5, refersTo: 'old');
    await add('new', removed: 5);

    for (final (id, builtIn, removed) in [
      ('gone', null, 40),
      ('kept', null, 5),
      ('own-name', 'gifts', 40),
    ]) {
      await db.customStatement(
        'INSERT INTO categories (id, name, built_in, bucket, sort_order, '
        "created_at, updated_at, deleted_at) VALUES (?, 'Private', ?, "
        "'want', 99, 1, 1, ?)",
        [id, builtIn, ago(removed)],
      );
    }

    await db.forgetRemoved(now.subtract(const Duration(days: 30)));
    final named = await db
        .customSelect("SELECT id FROM categories WHERE name = 'Private'")
        .get();
    expect([for (final row in named) row.read<String>('id')], ['kept']);
    final left = await db
        .customSelect('SELECT id FROM entries WHERE deleted_at IS NOT NULL')
        .get();
    expect({
      for (final row in left) row.read<String>('id'),
    }, containsAll(['new-back', 'new']));
    expect(left.map((row) => row.read<String>('id')), isNot(contains('old')));
    expect(
      left.map((row) => row.read<String>('id')),
      isNot(contains('old-back')),
    );
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    expect(await totals(db), before);
  });

  group('loans, people and occasions', () {
    late AppDatabase db;
    final now = DateTime.now();
    int ago(int days) =>
        now.subtract(Duration(days: days)).millisecondsSinceEpoch;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await fillSampleWithNewTables(db);
    });
    tearDown(() => db.close());

    Future<void> remove(String table, String id, int days) =>
        db.customStatement('UPDATE $table SET deleted_at = ? WHERE id = ?', [
          ago(days),
          id,
        ]);
    Future<void> forget() =>
        db.forgetRemoved(now.subtract(const Duration(days: 30)));
    Future<int> count(String table) async =>
        (await db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
            .read<int>('n');
    Future<EntryRow> linked() async {
      final move = await (db.select(
        db.debtMoves,
      )..where((m) => m.id.equals('lent'))).getSingleOrNull();
      return (db.select(db.entries)..where(
            (e) => move?.entryId == null
                ? e.note.equals("'quoted")
                : e.id.equals(move!.entryId!),
          ))
          .getSingle();
    }

    Future<void> expectWhole(List<Object?> before) async {
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
      expect(await totals(db), before);
    }

    test('stay with all their links while Undo is possible', () async {
      final before = await totals(db);
      for (final (table, id) in [
        ('loans', 'loan'),
        ('occasions', 'occasion'),
        ('occasion_items', 'item'),
        ('people', 'person'),
        ('debt_moves', 'before'),
      ]) {
        await remove(table, id, 5);
      }
      await forget();
      final entry = await linked();
      expect(
        (entry.loanId, entry.occasionId, entry.occasionItemId),
        ('loan', 'occasion', 'item'),
      );
      expect(await count('debt_moves'), 2);
      expect(await count('people'), 1);
      await expectWhole(before);
    });

    test('go for good later, and their expenses stay', () async {
      final before = await totals(db);
      // Only the occasion itself was removed, not each of its costs.
      await remove('loans', 'loan', 40);
      await remove('occasions', 'occasion', 40);
      await forget();
      for (final table in ['loans', 'occasions', 'occasion_items']) {
        expect(await count(table), 0, reason: table);
      }
      final entry = await linked();
      expect(
        (entry.loanId, entry.occasionId, entry.occasionItemId),
        (null, null, null),
      );
      await expectWhole(before);
    });

    test('one cost can go without its occasion', () async {
      await remove('occasion_items', 'item', 40);
      await forget();
      final entry = await linked();
      expect((entry.occasionId, entry.occasionItemId), ('occasion', null));
      expect(await count('occasions'), 1);
    });

    test('a person stays as long as anything is known of them', () async {
      await remove('people', 'person', 40);
      await remove('debt_moves', 'lent', 40);
      await forget();
      expect((await count('people'), await count('debt_moves')), (1, 1));
      await remove('debt_moves', 'before', 40);
      await forget();
      expect((await count('people'), await count('debt_moves')), (0, 0));
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('what friends owe outlives the own share of a bill', () async {
      final entry = await linked();
      await remove('entries', entry.id, 5);
      await forget();
      var move = await (db.select(
        db.debtMoves,
      )..where((m) => m.id.equals('lent'))).getSingle();
      expect(move.entryId, entry.id);
      await remove('entries', entry.id, 40);
      final before = await totals(db);
      await forget();
      move = await (db.select(
        db.debtMoves,
      )..where((m) => m.id.equals('lent'))).getSingle();
      expect((move.entryId, move.deletedAt), (null, null));
      await expectWhole(before);
    });

    test('a goal and a category can go before the occasion', () async {
      await db.customStatement(
        'INSERT INTO goals (id, name, type, target, rank, created_at, '
        "updated_at, deleted_at) VALUES ('g', 'Diwali', 'gift', 5, 9, 1, 1, ?)",
        [ago(40)],
      );
      await db.customStatement(
        'INSERT INTO categories (id, name, bucket, sort_order, created_at, '
        "updated_at, deleted_at) VALUES ('c', 'Private', 'want', 99, 1, 1, ?)",
        [ago(40)],
      );
      await db.customStatement("UPDATE occasions SET goal_id = 'g'");
      await db.customStatement("UPDATE occasion_items SET category_id = 'c'");
      await forget();
      final occasion = await db.select(db.occasions).getSingle();
      final item = await db.select(db.occasionItems).getSingle();
      expect((occasion.goalId, item.categoryId), (null, null));
      expect(await count("goals WHERE id = 'g'"), 0);
      expect(await count("categories WHERE id = 'c'"), 0);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('the costs of an occasion follow a deleted category', () async {
      final store = CategoryStore(db);
      // Counted, or nobody would be asked where they should go.
      await db.customStatement("UPDATE occasion_items SET category_id = 'c1'");
      expect(await store.uses('c1'), 1);
      await remove('occasions', 'occasion', 5);
      expect(await store.uses('c1'), 0);
      await db.customStatement('UPDATE occasions SET deleted_at = NULL');
      await db.customStatement(
        "UPDATE occasion_items SET category_id = 'builtin-fun'",
      );
      await store.delete('builtin-fun', moveTo: 'builtin-gifts');
      final item = await db.select(db.occasionItems).getSingle();
      expect(item.categoryId, 'builtin-gifts');
    });
  });

  test('goals and money back are found without reading everything', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    for (final (where, index) in [
      ("goal_id = 'x'", 'entries_by_goal'),
      ("refers_to = 'x'", 'entries_by_expense'),
      ("loan_id = 'x'", 'entries_by_loan'),
      ("occasion_id = 'x'", 'entries_by_occasion'),
    ]) {
      final plan = await db
          .customSelect('EXPLAIN QUERY PLAN SELECT * FROM entries WHERE $where')
          .getSingle();
      expect(plan.read<String>('detail'), contains(index));
    }
  });
}
