import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

import 'sample_data.dart' show fillNewTables;

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 12));
final today = Day(2027, 4, 12);

const _v1 =
    'CREATE TABLE "settings" ("key" TEXT NOT NULL, "value" TEXT NOT NULL, '
    'PRIMARY KEY ("key")) STRICT;';

/// The same data in the oldest form that could hold it.
const _data = """
INSERT INTO categories (id, built_in, bucket, sort_order, created_at, updated_at)
  VALUES ('builtin-home', 'home', 'need', 0, 1, 1),
         ('builtin-fun', 'fun', 'want', 1, 1, 1);
INSERT INTO budget_months (id, start_day, end_day, created_at, updated_at)
  VALUES ('2027-04', '2027-04-01', '2027-05-01', 1, 1);
INSERT INTO salary_rates (from_month, amount, created_at, updated_at)
  VALUES ('2027-04', 20000, 1, 1);
INSERT INTO fixed_series (id, due_day, created_at, updated_at)
  VALUES ('s', 5, 1, 1);
INSERT INTO fixed_items (id, month_id, series_id, name, category_id, planned,
    actual, status, created_at, updated_at)
  VALUES ('i', '2027-04', 's', 'Rent', 'builtin-home', 8000, 8200, 'paid', 1, 1);
INSERT INTO entries (id, month_id, kind, amount, day, category_id, created_at,
    updated_at)
  VALUES ('e', '2027-04', 'expense', 500, '2027-04-03', 'builtin-fun', 1, 1);
""";

/// The real layouts of every version that was ever published. Files under
/// schemas/ come from those versions and must never be edited.
void main() {
  String schema(int version) => version == 1
      ? _v1
      : File('test/data/schemas/v$version.sql').readAsStringSync();

  void create(sqlite.Database raw, int version, {String extra = ''}) {
    raw.execute(schema(version));
    if (version > 1) raw.execute(_data);
    raw.execute("INSERT INTO settings VALUES ('theme', '\"dark\"')");
    if (extra.isNotEmpty) raw.execute(extra);
    raw.execute('PRAGMA user_version = $version');
  }

  Future<Map<String, Object?>> layout(AppDatabase db) async => {
    for (final table in db.allTables)
      table.actualTableName: [
        for (final column
            in await db
                .customSelect('PRAGMA table_info(${table.actualTableName})')
                .get())
          (
            column.data['name'],
            column.data['type'],
            column.data['notnull'],
            '${column.data['dflt_value']}',
          ),
      ]..sort((a, b) => '$a'.compareTo('$b')),
  };

  Future<Set<String>> indexes(AppDatabase db) async => {
    for (final row
        in await db
            .customSelect(
              "SELECT sql FROM sqlite_master WHERE type = 'index' "
              'AND sql IS NOT NULL',
            )
            .get())
      row.read<String>('sql'),
  };

  test('a layout is kept for every earlier version', () {
    final current = AppDatabase(NativeDatabase.memory()).schemaVersion;
    for (var version = 2; version < current; version++) {
      expect(schema(version), contains('CREATE TABLE'));
    }
  });

  for (var version = 1; version < AppDatabase.currentVersion; version++) {
    test('version $version upgrades with everything still there', () async {
      final fresh = AppDatabase(NativeDatabase.memory());
      final db = AppDatabase(
        NativeDatabase.memory(setup: (raw) => create(raw, version)),
      );
      expect((await db.select(db.settings).get()).single.value, '"dark"');
      expect(await layout(db), await layout(fresh));
      expect(await indexes(db), await indexes(fresh));
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);

      final categories = await db.select(db.categories).get();
      expect(
        categories.map((c) => c.builtIn),
        // Databases made by version 6 or later start with the last two.
        containsAll([
          'home',
          'fun',
          if (version < 6) ...['cash', 'cardBill'],
        ]),
      );
      if (version > 1) {
        final data = await LedgerStore(db).watchMonth(april, calendar).first;
        expect(data.summary(today).left, 20000 - 8200 - 500);
        expect(data.fixed.single.status, FixedStatus.paid);
        // Every bill there was is an ordinary monthly one.
        final series = await db.select(db.fixedSeries).getSingle();
        expect(
          (series.repeat, series.every, series.firstDue, series.dueDay),
          (BillRepeat.month, 1, null, 5),
        );
        final entry = await db.select(db.entries).getSingle();
        expect(
          (entry.loanId, entry.occasionId, entry.occasionItemId),
          (null, null, null),
        );
        // The new tables can be used, and point at what was there before.
        await fillNewTables(
          db,
          month: april.id,
          day: today,
          seriesId: 's',
          entryId: 'e',
        );
        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
      }
      await db.close();
      await fresh.close();
    });
  }

  test('a loan end saved as a month becomes a date', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => create(
          raw,
          3,
          extra: "UPDATE fixed_series SET last_month = '2027-06'",
        ),
      ),
    );
    final series = await db.select(db.fixedSeries).getSingle();
    expect(series.lastDay, Day(2027, 6, 30));
    await db.close();
  });

  test('a failed upgrade leaves the old version exactly as it was', () async {
    final raw = sqlite.sqlite3.openInMemory();
    // The last step adds columns, so it fails when one is there already.
    create(raw, 5, extra: 'ALTER TABLE entries ADD COLUMN from_goal INTEGER');
    final db = AppDatabase(
      NativeDatabase.opened(raw, closeUnderlyingOnClose: false),
    );
    await expectLater(db.select(db.settings).get(), throwsA(anything));
    await db.close();
    expect(raw.userVersion, 5);
    expect(
      raw.select(
        "SELECT name FROM sqlite_master WHERE name = 'balance_checks'",
      ),
      isEmpty,
    );
    expect(raw.select('SELECT amount FROM entries').single['amount'], 500);
    raw.close();
  });
}
