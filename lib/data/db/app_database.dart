import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/calendar.dart';
import '../../domain/models.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Settings,
    Categories,
    BudgetMonths,
    SalaryRates,
    FixedSeries,
    FixedItems,
    Entries,
    BalanceChecks,
    Goals,
    GoalMoves,
    GoalAmounts,
    Limits,
    Loans,
    People,
    DebtMoves,
    Occasions,
    OccasionItems,
    Members,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Closes the file without waiting for whoever is still watching it.
  ///
  /// Drift first waits until every watcher has seen the end of its stream. A
  /// page that is hidden has paused its streams and never does, so the file,
  /// and the key to it, would stay open for as long as the app runs.
  @override
  Future<void> close() async {
    unawaited(streamQueries.close());
    await executor.close();
  }

  static const currentVersion = 11;

  @override
  int get schemaVersion => currentVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => transaction(() async {
      await m.createAll();
      await _addBuiltInCategories();
      await customStatement('PRAGMA user_version = $schemaVersion');
    }),
    onUpgrade: (m, from, to) async {
      // Drift reports any version difference as an upgrade, so an older app
      // opening newer data has to be stopped here.
      if (from > to) throw NewerDatabaseException(from, to);
      // The version is written with the changes, so a crash can never leave
      // changed tables that still claim to be the old version.
      await transaction(() async {
        if (from < 2) {
          for (final table in <TableInfo<Table, Object?>>[
            categories,
            budgetMonths,
            salaryRates,
            fixedSeries,
            fixedItems,
            entries,
            balanceChecks,
            goals,
            goalMoves,
            goalAmounts,
            limits,
          ]) {
            await m.createTable(table);
          }
          await m.createIndex(entriesByMonth);
          await _addBuiltInCategories();
        } else {
          // Tables made above are already up to date.
          if (from < 3) {
            await m.addColumn(budgetMonths, budgetMonths.isSetUp);
            await m.addColumn(budgetMonths, budgetMonths.carryIn);
            await m.addColumn(budgetMonths, budgetMonths.carryDecidedOn);
            await m.addColumn(fixedItems, fixedItems.batchId);
          }
          if (from < 4) {
            await m.addColumn(fixedSeries, fixedSeries.lastDay);
            if (from == 3) await _lastMonthsToDays();
          }
          if (from < 5) await m.addColumn(categories, categories.icon);
          if (from < 6) {
            await m.addColumn(budgetMonths, budgetMonths.salaryReceivedAt);
            await m.addColumn(fixedItems, fixedItems.paidAt);
            await m.addColumn(entries, entries.refersTo);
            await m.addColumn(entries, entries.batchId);
            await m.createTable(balanceChecks);
            await _addCategoriesOfVersion6();
          }
          if (from < 7) {
            for (final table in <TableInfo<Table, Object?>>[
              goals,
              goalMoves,
              goalAmounts,
              limits,
            ]) {
              await m.createTable(table);
            }
            await m.addColumn(fixedItems, fixedItems.goalId);
            await m.addColumn(fixedItems, fixedItems.fromGoal);
            await m.addColumn(entries, entries.goalId);
            await m.addColumn(entries, entries.fromGoal);
          }
          if (from < 8) await m.addColumn(fixedSeries, fixedSeries.reminder);
          if (from < 10) {
            await m.addColumn(fixedSeries, fixedSeries.repeat);
            await m.addColumn(fixedSeries, fixedSeries.every);
            await m.addColumn(fixedSeries, fixedSeries.firstDue);
            await m.addColumn(entries, entries.loanId);
            await m.addColumn(entries, entries.occasionId);
            await m.addColumn(entries, entries.occasionItemId);
          }
        }
        if (from < 9) {
          await m.createIndex(entriesByGoal);
          await m.createIndex(entriesByExpense);
          await m.createIndex(goalMovesByGoal);
          await m.createIndex(fixedItemsByGoal);
        }
        if (from < 10) {
          for (final table in <TableInfo<Table, Object?>>[
            loans,
            people,
            debtMoves,
            occasions,
            occasionItems,
          ]) {
            await m.createTable(table);
          }
          await m.createIndex(entriesByLoan);
          await m.createIndex(entriesByOccasion);
          await m.createIndex(debtMovesByPerson);
          await m.createIndex(debtMovesByEntry);
        }
        if (from < 11) {
          await m.createTable(members);
          // Tables that were just made have it already.
          if (from >= 2) {
            await m.addColumn(fixedSeries, fixedSeries.memberId);
            await m.addColumn(entries, entries.memberId);
            await _addCategoryOfVersion11();
          }
        }
        await customStatement('PRAGMA user_version = $to');
      });
    },
  );

  /// Really deletes what was removed before [before]. Until then it can be
  /// brought back, and it is part of every backup.
  Future<void> forgetRemoved(DateTime before) => transaction(() async {
    final until = before.millisecondsSinceEpoch;
    await customStatement(
      'UPDATE entries SET refers_to = NULL WHERE deleted_at IS NOT NULL AND '
      'refers_to IN (SELECT id FROM entries WHERE deleted_at < ?1)',
      [until],
    );
    for (final table in [
      'fixed_items',
      'goal_moves',
      'balance_checks',
      'debt_moves',
    ]) {
      await customStatement('DELETE FROM $table WHERE deleted_at < ?1', [
        until,
      ]);
    }
    const oldEntries =
        'FROM entries WHERE deleted_at < ?1 AND id NOT IN '
        '(SELECT refers_to FROM entries WHERE refers_to IS NOT NULL)';
    // What friends owe stays when the user's own share is gone for good.
    await customStatement(
      'UPDATE debt_moves SET entry_id = NULL '
      'WHERE entry_id IN (SELECT id $oldEntries)',
      [until],
    );
    await customStatement('DELETE $oldEntries', [until]);
    await customStatement(
      'DELETE FROM people WHERE deleted_at < ?1 '
      'AND id NOT IN (SELECT person_id FROM debt_moves)',
      [until],
    );
    // An expense stays what it is without its loan or occasion.
    const oldItems =
        'FROM occasion_items WHERE deleted_at < ?1 OR occasion_id IN '
        '(SELECT id FROM occasions WHERE deleted_at < ?1)';
    for (final (column, old) in [
      ('loan_id', 'FROM loans WHERE deleted_at < ?1'),
      ('occasion_item_id', oldItems),
      ('occasion_id', 'FROM occasions WHERE deleted_at < ?1'),
    ]) {
      await customStatement(
        'UPDATE entries SET $column = NULL '
        'WHERE $column IN (SELECT id $old)',
        [until],
      );
      await customStatement('DELETE $old', [until]);
    }
    for (final table in ['entries', 'fixed_series']) {
      await customStatement(
        'UPDATE $table SET member_id = NULL '
        'WHERE member_id IN (SELECT id FROM members WHERE deleted_at < ?1)',
        [until],
      );
    }
    await customStatement('DELETE FROM members WHERE deleted_at < ?1', [until]);
    const oldGoals =
        'FROM goals WHERE deleted_at < ?1 '
        'AND id NOT IN (SELECT goal_id FROM goal_moves) '
        'AND id NOT IN (SELECT goal_id FROM entries WHERE goal_id IS NOT NULL) '
        'AND id NOT IN '
        '(SELECT goal_id FROM fixed_items WHERE goal_id IS NOT NULL)';
    await customStatement(
      'UPDATE occasions SET goal_id = NULL '
      'WHERE goal_id IN (SELECT id $oldGoals)',
      [until],
    );
    await customStatement('DELETE $oldGoals', [until]);
    // A built-in one has to stay known as removed, but not under a private name.
    await customStatement(
      'UPDATE categories SET name = NULL '
      'WHERE deleted_at < ?1 AND built_in IS NOT NULL',
      [until],
    );
    const oldCategories =
        'FROM categories WHERE deleted_at < ?1 AND built_in IS NULL '
        'AND id NOT IN '
        '(SELECT category_id FROM entries WHERE category_id IS NOT NULL) '
        'AND id NOT IN (SELECT category_id FROM fixed_items)';
    await customStatement(
      'UPDATE occasion_items SET category_id = NULL '
      'WHERE category_id IN (SELECT id $oldCategories)',
      [until],
    );
    await customStatement('DELETE $oldCategories', [until]);
  });

  /// Version 3 kept the last payment as the ID of a month.
  Future<void> _lastMonthsToDays() async {
    final stored = await customSelect(
      "SELECT value FROM settings WHERE key = 'monthStarts'",
    ).getSingleOrNull();
    final calendar = MonthCalendar.fromStored(
      stored == null ? null : jsonDecode(stored.read<String>('value')),
    );
    final rows = await customSelect(
      'SELECT id, last_month FROM fixed_series WHERE last_month IS NOT NULL',
    ).get();
    for (final row in rows) {
      final [year, month] = row
          .read<String>('last_month')
          .split('-')
          .map(int.parse)
          .toList();
      final last = calendar.containing(Day.clamped(year, month, 31)).lastDay;
      await customStatement(
        'UPDATE fixed_series SET last_day = ? WHERE id = ?',
        ['$last', row.read<String>('id')],
      );
    }
    await customStatement('ALTER TABLE fixed_series DROP COLUMN last_month');
  }

  /// Cash and card bills came later, so they go to the end of the list.
  Future<void> _addCategoriesOfVersion6() async {
    final last = await customSelect(
      'SELECT coalesce(max(sort_order), 0) AS last FROM categories',
    ).getSingle();
    var order = last.read<int>('last') + 1;
    for (final (key, bucket) in builtInCategories) {
      if (!unsortedCategories.contains(key)) continue;
      await into(categories).insert(
        CategoriesCompanion.insert(
          id: 'builtin-$key',
          builtIn: Value(key),
          bucket: bucket,
          sortOrder: order++,
        ),
      );
    }
  }

  /// Personal care goes to the end of the list.
  Future<void> _addCategoryOfVersion11() async {
    final last = await customSelect(
      'SELECT coalesce(max(sort_order), 0) AS last FROM categories',
    ).getSingle();
    await into(categories).insert(
      CategoriesCompanion.insert(
        id: 'builtin-care',
        builtIn: const Value('care'),
        bucket: Bucket.need,
        sortOrder: last.read<int>('last') + 1,
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> _addBuiltInCategories() => batch((batch) {
    var order = 0;
    for (final (key, bucket) in builtInCategories) {
      batch.insert(
        categories,
        CategoriesCompanion.insert(
          // The same on every phone, so backups and copies line up.
          id: 'builtin-$key',
          builtIn: Value(key),
          bucket: bucket,
          sortOrder: order++,
        ),
      );
    }
  });
}

const builtInCategories = [
  ('groceries', Bucket.need),
  ('eatingOut', Bucket.want),
  ('transport', Bucket.need),
  ('shopping', Bucket.want),
  ('home', Bucket.need),
  ('utilities', Bucket.need),
  ('health', Bucket.need),
  ('care', Bucket.need),
  ('fun', Bucket.want),
  ('family', Bucket.need),
  ('gifts', Bucket.want),
  ('loans', Bucket.need),
  ('other', Bucket.want),
  ('cash', Bucket.want),
  ('cardBill', Bucket.want),
];

/// These can hold anything, so they are neither needs nor wants, whatever is
/// stored for them.
const unsortedCategories = {'cash', 'cardBill'};

/// The data was written by a newer version of the app.
final class NewerDatabaseException implements Exception {
  const NewerDatabaseException(this.found, this.supported);

  final int found;
  final int supported;

  @override
  String toString() => 'NewerDatabaseException($found > $supported)';
}
