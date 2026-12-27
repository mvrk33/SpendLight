import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/files/csv_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/csv_codec.dart';
import 'package:spendlight/domain/csv_import.dart';

import 'sample_data.dart';

void main() {
  late AppDatabase db;
  late AppDatabase other;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    other = AppDatabase(NativeDatabase.memory());
    await fillSample(db);
  });
  tearDown(() async {
    await db.close();
    await other.close();
  });

  Future<String> export() =>
      CsvStore(db)
          .export(currency: 'INR', categoryName: (c) => c.name ?? c.builtIn!);

  test(
    'exporting, starting over and importing gives the same totals',
    () async {
      final rows = readCsv(await export());
      expect(CsvStore.isOwnFile(rows), isTrue);
      final result = await CsvStore(other).importOwn(rows);
      expect(result.skipped, 0);
      expect(await totals(other), await totals(db));

      final again = await CsvStore(other).importOwn(rows);
      expect(again, (added: 0, skipped: result.added));
      expect(await totals(other), await totals(db));
    },
  );

  test('no cell in the export can run as a formula', () async {
    for (final row in readCsv(await export()).skip(1)) {
      for (final (index, cell) in row.cells.indexed) {
        // Amounts and balance checks may be negative numbers.
        if (index == 5 || index == 6) {
          expect(cell, matches(RegExp(r'^(-?\d+(\.\d+)?)?$')));
        } else {
          expect(cell.startsWith(RegExp('[=+@\t-]')), isFalse, reason: cell);
        }
      }
    }
  });

  test('removed entries come back, and only what is missing', () async {
    final rows = readCsv(await export());
    final before = await totals(db);
    final entries = await db.select(db.entries).get();
    await LedgerStore(db)
        .deleteEntry(entries.firstWhere((e) => e.note.contains('Dinner')).id);
    expect(await totals(db), isNot(before));
    expect((await CsvStore(db).importOwn(rows)).added, 2);
    expect(await totals(db), before);
  });

  test('another currency or month start is refused, not mixed in', () async {
    final rows = readCsv(await export());
    final settings = SettingsStore(other);
    await settings.setCurrency('USD');
    await LedgerStore(other).setSalary(
      1,
      period: sampleCalendar.containing(sampleToday),
      onlyThisMonth: false,
    );
    await expectLater(
      CsvStore(other).importOwn(rows),
      throwsA(isA<OtherCurrencyException>()),
    );
    await settings.setCurrency('INR');
    await expectLater(
      CsvStore(other).importOwn(rows),
      throwsA(isA<OtherMonthsException>()),
    );
    expect(await other.select(other.entries).get(), isEmpty);
  });

  test('a damaged file names the line and changes nothing', () async {
    final text = (await export()).replaceFirst('123.45', '123.4x');
    final rows = readCsv(text);
    final line = rows.firstWhere((r) => r.cells.contains('123.4x')).line;
    await expectLater(
      CsvStore(other).importOwn(rows),
      throwsA(isA<BadFileException>().having((e) => e.line, 'line', line)),
    );
    expect(await other.select(other.budgetMonths).get(), isEmpty);
    expect(await SettingsStore(other).watchCurrency().first, isNull);
  });

  test('entries from another app, their duplicates, and undo', () async {
    final store = CsvStore(other);
    final calendar = MonthCalendar(const StartDay(1));
    ImportPlan plan(Map<String, int> existing) => ImportPlan.of(
      readCsv(
        '12/4/2027,-5,Coffee,Fun\n12/4/2027,-5,Coffee,Fun\n'
        '3/5/2027,-20,Shoes,Clothes\n3/5/2027,100,Pay,\n',
      ),
      const ImportColumns(
        date: 0,
        amount: 1,
        note: 2,
        category: 3,
        order: DateOrder.dayFirst,
        spent: SpentSign.negative,
      ),
      exponent: 2,
      existing: existing,
    );
    final batch = await store.importEntries(
      plan(await store.existingKeys()).entries,
      calendar: calendar,
      categoryIds: {'fun': 'builtin-fun'},
      otherwise: 'builtin-other',
    );
    final saved = await other.select(other.entries).get();
    expect(saved.map((e) => (e.monthId, e.categoryId)), [
      ('2027-04', 'builtin-fun'),
      ('2027-04', 'builtin-fun'),
      ('2027-05', 'builtin-other'),
      ('2027-05', null),
    ]);
    final again = plan(await store.existingKeys());
    expect(again.entries, isEmpty);
    expect(again.duplicates, hasLength(4));

    await store.undoImport(batch);
    expect(await store.existingKeys(), isEmpty);
  });

  test('ten thousand rows are quick enough', () async {
    final watch = Stopwatch()..start();
    final text = writeCsv([
      for (var i = 0; i < 10000; i++)
        [
          '${Day(2024, 1, 1).addDays(i ~/ 10)}',
          '-${i % 900 + 1}.50',
          'Shop $i',
        ],
    ]);
    final plan = ImportPlan.of(
      readCsv(text),
      const ImportColumns(
        date: 0,
        amount: 1,
        note: 2,
        order: DateOrder.yearFirst,
        spent: SpentSign.negative,
      ),
      exponent: 2,
    );
    await CsvStore(other).importEntries(
      plan.entries,
      calendar: MonthCalendar(const StartDay(1)),
      categoryIds: const {},
      otherwise: 'builtin-other',
    );
    expect(await other.select(other.entries).get(), hasLength(10000));
    expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
  });
}
