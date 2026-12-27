import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// App preferences. Values are JSON, so a new preference needs no migration.
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};

  @override
  bool get isStrict => true;
}

@DriftDatabase(tables: [Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      // Drift reports any version difference as an upgrade, so an older app
      // opening newer data has to be stopped here.
      if (from > to) throw NewerDatabaseException(from, to);
    },
  );
}

/// The data was written by a newer version of the app.
final class NewerDatabaseException implements Exception {
  const NewerDatabaseException(this.found, this.supported);

  final int found;
  final int supported;

  @override
  String toString() => 'NewerDatabaseException($found > $supported)';
}
