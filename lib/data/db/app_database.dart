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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _addBuiltInCategories();
    },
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
          ]) {
            await m.createTable(table);
          }
          await m.createIndex(entriesByMonth);
          await _addBuiltInCategories();
        } else if (from < 3) {
          // Tables made above are already up to date.
          await m.addColumn(budgetMonths, budgetMonths.isSetUp);
          await m.addColumn(budgetMonths, budgetMonths.carryIn);
          await m.addColumn(budgetMonths, budgetMonths.carryDecidedOn);
          await m.addColumn(fixedSeries, fixedSeries.lastMonth);
          await m.addColumn(fixedItems, fixedItems.batchId);
        }
        await customStatement('PRAGMA user_version = $to');
      });
    },
  );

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
  ('fun', Bucket.want),
  ('family', Bucket.need),
  ('gifts', Bucket.want),
  ('loans', Bucket.need),
  ('other', Bucket.want),
];

/// The data was written by a newer version of the app.
final class NewerDatabaseException implements Exception {
  const NewerDatabaseException(this.found, this.supported);

  final int found;
  final int supported;

  @override
  String toString() => 'NewerDatabaseException($found > $supported)';
}
