import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';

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

  test('goals and money back are found without reading everything', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    for (final (where, index) in [
      ("goal_id = 'x'", 'entries_by_goal'),
      ("refers_to = 'x'", 'entries_by_expense'),
    ]) {
      final plan = await db
          .customSelect('EXPLAIN QUERY PLAN SELECT * FROM entries WHERE $where')
          .getSingle();
      expect(plan.read<String>('detail'), contains(index));
    }
  });
}
