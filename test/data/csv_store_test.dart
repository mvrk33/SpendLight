import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/files/csv_store.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/csv_codec.dart';
import 'package:spendlight/domain/csv_import.dart';
import 'package:spendlight/domain/models.dart';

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

  group('loans, people and occasions', () {
    Future<void> change(String statement) => db.customStatement(statement);

    setUp(() async {
      await db.close();
      db = AppDatabase(NativeDatabase.memory());
      await fillSampleWithNewTables(db);
      await change("UPDATE debt_moves SET note = '=trip', batch_id = 'b'");
      await change(
        "UPDATE fixed_series SET repeat = 'week', every = 2, "
        "first_due = '2027-05-07' "
        "WHERE id = (SELECT series_id FROM loans WHERE id = 'loan')",
      );
      await change("UPDATE occasions SET end_day = '2027-11-09', done_at = 7");
      await change('UPDATE occasions SET goal_id = (SELECT id FROM goals)');
      await change('UPDATE occasion_items SET done_at = 8');
      await change('UPDATE loans SET closed_at = 9');
    });

    /// Everything but when a row was last changed.
    Future<Map<String, Set<String>>> rowsOf(AppDatabase db) async => {
      for (final (table, columns) in [
        (
          'fixed_series',
          'id, due_day, last_day, reminder, repeat, every, first_due',
        ),
        (
          'loans',
          'id, name, balance, as_of, rate, payment, series_id, original, '
              'balance_at, closed_at, deleted_at',
        ),
        ('people', 'id, name, deleted_at'),
        (
          'debt_moves',
          'id, person_id, month_id, kind, amount, day, note, counts_in_month, '
              'entry_id, batch_id, created_at, deleted_at',
        ),
        (
          'occasions',
          'id, name, kind, budget, start_day, end_day, goal_id, done_at, '
              'deleted_at',
        ),
        (
          'occasion_items',
          'id, occasion_id, name, planned, category_id, rank, done_at, '
              'deleted_at',
        ),
        ('entries', 'id, loan_id, occasion_id, occasion_item_id'),
      ])
        table: {
          for (final row
              in await db
                  .customSelect(
                    'SELECT $columns FROM $table'
                    "${table == 'entries' ? ' WHERE deleted_at IS NULL' : ''}",
                  )
                  .get())
            '${row.data}',
        },
    };

    test('come back whole', () async {
      final rows = readCsv(await export());
      final result = await CsvStore(other).importOwn(rows);
      expect(result.skipped, 0);
      expect(await rowsOf(other), await rowsOf(db));
      expect(await totals(other), await totals(db));
      expect(await CsvStore(other).importOwn(rows), (
        added: 0,
        skipped: result.added,
      ));
    });

    test('nothing points at what was removed', () async {
      final before = await totals(db);
      for (final table in ['loans', 'occasions', 'people', 'goals']) {
        await change('UPDATE $table SET deleted_at = 5');
      }
      // The money that is still owed keeps its person, but not the own share.
      await change(
        'UPDATE entries SET deleted_at = 5 '
        "WHERE id = (SELECT entry_id FROM debt_moves WHERE id = 'lent')",
      );
      await change('DELETE FROM goal_moves');
      await change('UPDATE entries SET goal_id = NULL, from_goal = 0');
      await change('UPDATE fixed_items SET goal_id = NULL, from_goal = 0');
      await CsvStore(other).importOwn(readCsv(await export()));
      expect(await totals(other), isNot(before));
      expect(await totals(other), await totals(db));
      expect(await other.select(other.loans).get(), isEmpty);
      expect(await other.select(other.occasions).get(), isEmpty);
      expect(await other.select(other.occasionItems).get(), isEmpty);
      expect((await other.select(other.people).get()).single.name, 'Ravi');
      final moves = await other.select(other.debtMoves).get();
      expect(moves.map((move) => move.entryId), [null, null]);
    });

    test('a rhythm or a sum that cannot be is refused', () async {
      final text = await export();
      for (final (good, bad) in [
        ('""every"":2', '""every"":13'),
        ('""repeat"":""week""', '""repeat"":""hour""'),
        ('""rate"":1050', '""rate"":-1'),
        ('""payment"":350000', '""payment"":0'),
      ]) {
        expect(text, contains(good));
        await expectLater(
          CsvStore(other).importOwn(readCsv(text.replaceAll(good, bad))),
          throwsA(isA<BadFileException>()),
          reason: bad,
        );
      }
      expect(await other.select(other.loans).get(), isEmpty);
    });
  });

  group('a household that has everything', () {
    late AppDatabase home;

    setUp(() async {
      home = AppDatabase(NativeDatabase.memory());
      await fillHousehold(home);
    });
    tearDown(() => home.close());

    Future<List<CsvRow>> file() async => readCsv(
      await CsvStore(home)
          .export(currency: 'INR', categoryName: (c) => c.name ?? c.builtIn!),
    );

    /// Every live row, without what the file leaves out on purpose.
    Future<Map<String, List<String>>> rowsOf(AppDatabase db) async {
      const isTimed = {'entries', 'debt_moves', 'goal_moves'};
      bool isInFile(String table, String column) => switch (column) {
        'updated_at' => false,
        // Only where it says on which side of a balance something is.
        'created_at' => isTimed.contains(table),
        // Only to undo the setup of a month.
        'batch_id' => table != 'fixed_items',
        _ => true,
      };
      final rows = <String, List<String>>{};
      for (final table in db.allTables.map((t) => t.actualTableName)) {
        if (const {'settings', 'categories', 'limits'}.contains(table)) {
          continue;
        }
        final live = table == 'fixed_series'
            ? 'id IN (SELECT series_id FROM fixed_items '
                  'WHERE deleted_at IS NULL)'
            : 'deleted_at IS NULL';
        rows[table] = [
          for (final row
              in await db
                  .customSelect('SELECT * FROM $table WHERE $live')
                  .get())
            '${{for (final MapEntry(:key, :value) in row.data.entries)
              if (isInFile(table, key)) key: value}}',
        ]..sort();
      }
      return rows;
    }

    /// What the pages say about it.
    Future<List<Object?>> shown(AppDatabase db) async => [
      await totals(db),
      for (final view in await LoanStore(db).all())
        (
          view.loan.name,
          view.balance,
          view.lastPaid,
          view.bill?.name,
          view.steps.length,
        ),
      for (final person in await DebtStore(db).all())
        (person.person.name, person.balance),
      for (final view in await OccasionStore(db).all())
        (
          view.name,
          view.goalId,
          view.sum.spent,
          [for (final cost in view.costs) (cost.name, cost.sum.spent)].join(),
        ),
      for (final bill in await LedgerStore(db).billsWithRhythm())
        (bill.name, bill.planned, bill.rhythm, bill.lastDay, bill.reminder),
    ];

    /// The order of rows that were added together may differ.
    void expectSame(List<Object?> a, List<Object?> b) => expect(
      [for (final part in a) '$part']..sort(),
      [for (final part in b) '$part']..sort(),
    );

    test('comes back with everything and every link', () async {
      final rows = await file();
      final result = await CsvStore(other).importOwn(rows);
      expect(result.skipped, 0);
      expect(await rowsOf(other), await rowsOf(home));
      expectSame(await shown(other), await shown(home));
      expect(await other.select(other.loans).get(), hasLength(2));
      // Who was taken out of the list is not back in it.
      expect([
        for (final p in await other.select(other.people).get()) p.name,
      ], contains('Meera'));
      expect([
        for (final p in await DebtStore(other).all()) p.person.name,
      ], isNot(contains('Meera')));

      // A second time adds nothing, and what was exported is the same.
      expect(await CsvStore(other).importOwn(rows), (
        added: 0,
        skipped: result.added,
      ));
      expect(await rowsOf(other), await rowsOf(home));
    });

    test('brings back what was removed, and only that', () async {
      final rows = await file();
      final before = await shown(home);
      final ledger = LedgerStore(home);
      final entries = await home.select(home.entries).get();
      await ledger.deleteEntry(
        entries.firstWhere((e) => e.note == 'Dinner at home').id,
      );
      await LoanStore(home).remove(
        (await LoanStore(
          home,
        ).all()).firstWhere((view) => view.loan.name == '-Car loan').loan.id,
      );
      expect('${await shown(home)}', isNot('$before'));
      await CsvStore(home).importOwn(rows);
      expectSame(await shown(home), before);
    });

    test('keeps what a bill is like by now', () async {
      final rows = await file();
      final ledger = LedgerStore(home);
      final may = sampleCalendar.containing(sampleToday);
      final insurance = (await ledger.billsWithRhythm()).firstWhere(
        (bill) => bill.name == 'Insurance',
      );
      // Now it is due in this month, and costs more.
      await ledger.updateBillWithRhythm(
        insurance.seriesId,
        period: may,
        calendar: sampleCalendar,
        today: sampleToday,
        name: insurance.name,
        planned: 990000,
        categoryId: insurance.categoryId,
        rhythm: BillRhythm(BillRepeat.month, 12, Day(2027, 5, 20), dueDay: 20),
        lastDay: null,
        reminder: insurance.reminder,
      );
      await CsvStore(home).importOwn(rows);
      final now = (await ledger.billWithRhythm(insurance.seriesId))!;
      expect((now.planned, now.rhythm.firstDue), (990000, Day(2027, 5, 20)));
    });

    test('a friend who is here already stays one person', () async {
      final debts = DebtStore(other);
      await SettingsStore(other).setCurrency('INR');
      await SettingsStore(other).setCalendar(sampleCalendar);
      await debts.add(
        name: 'anu',
        kind: DebtMoveKind.borrowed,
        amount: 100000,
        day: sampleToday,
        calendar: sampleCalendar,
      );
      await CsvStore(other).importOwn(await file());
      final all = {
        for (final person in await debts.all())
          person.person.name: person.balance,
      };
      expect(all, {'anu': 430000, '=Ravi': 30000, 'Sam': -9000});
    });

    test('a bill never pays two loans', () async {
      final rows = await file();
      final loans = LoanStore(home);
      final car = (await loans.all()).firstWhere((v) => v.bill != null);
      await loans.remove(car.loan.id);
      await loans.add(
        name: 'Again',
        figure: 31000000,
        asOf: sampleToday,
        rate: 925,
        payment: 700000,
        seriesId: car.bill!.seriesId,
      );
      await CsvStore(home).importOwn(rows);
      expect(
        {for (final view in await loans.all()) view.loan.name: view.bill?.name},
        {'Again': '-Loan', '-Car loan': null, 'Phone': null},
      );
    });
  });

  test('a file from before loans and people still comes back', () async {
    final text = await export();
    const version = '""version"":3';
    expect(text, contains(version));
    await CsvStore(other)
        .importOwn(readCsv(text.replaceFirst(version, '""version"":2')));
    expect(await totals(other), await totals(db));
  });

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
      period: MonthCalendar(const StartDay(1)).containing(sampleToday),
      onlyThisMonth: false,
    );
    await expectLater(
      CsvStore(other).importOwn(rows),
      throwsA(isA<OtherCurrencyException>()),
    );
    await settings.setCurrency('INR');
    final calendar = MonthCalendar(const StartDay(1));
    await LedgerStore(other).addEntry(
      amount: 5,
      day: sampleToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    await expectLater(
      CsvStore(other).importOwn(rows),
      throwsA(isA<OtherMonthsException>()),
    );
    expect(await other.select(other.entries).get(), hasLength(1));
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

    // One that was split stays, or the share of the friend would be left alone.
    await LedgerStore(other).updateEntry(
      saved.first.id,
      amount: 300,
      day: saved.first.day,
      calendar: calendar,
      categoryId: saved.first.categoryId,
      note: saved.first.note,
      owed: [(name: 'Ravi', kind: DebtMoveKind.lent, amount: 200)],
    );
    await store.undoImport(batch);
    expect((await store.existingKeys()).values, [1]);
    await LedgerStore(other).deleteEntry(saved.first.id);
    expect(await store.existingKeys(), isEmpty);
    expect(await DebtStore(other).all(), isEmpty);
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

  test('categories keep their names, groups and archive', () async {
    final store = CategoryStore(db);
    await store.update(
      'builtin-shopping',
      name: null,
      bucket: Bucket.need,
      icon: null,
    );
    await store.update(
      'builtin-fun',
      name: 'Hobbies',
      bucket: Bucket.want,
      icon: 'games',
    );
    final pets = (await store.all()).firstWhere((c) => c.icon == 'pets');
    await store.setArchived(pets.id, isArchived: true);
    await LedgerStore(db).addEntry(
      amount: 500000,
      day: sampleToday,
      calendar: sampleCalendar,
      categoryId: 'builtin-shopping',
    );
    await CsvStore(other).importOwn(readCsv(await export()));
    expect(await totals(other), await totals(db));
    final all = {for (final c in await CategoryStore(other).all()) c.id: c};
    expect(all['builtin-fun']!.name, 'Hobbies');
    expect(all['builtin-shopping']!.bucket, Bucket.need);
    expect(all[pets.id]!.archivedAt, isNotNull);
  });

  test('built-in categories that were removed stay away', () async {
    Future<List<String>> ids(AppDatabase from) async => [
      for (final c in await CategoryStore(from).all()) c.id,
    ];
    final store = CategoryStore(db);
    const gone = 'builtin-gifts';
    await store.delete(gone, moveTo: 'builtin-other');
    final rows = readCsv(await export());
    // Somebody who has used the app before keeps what is there.
    final used = AppDatabase(NativeDatabase.memory());
    await fillSample(used);
    await CsvStore(used).importOwn(rows);
    expect(await ids(used), contains(gone));
    await used.close();

    await CsvStore(other).importOwn(rows);
    expect(await ids(other), await ids(db));
    expect(await totals(other), await totals(db));
  });

  test('the own file has nothing new on the same phone', () async {
    final first = MonthCalendar(const StartDay(1));
    await SettingsStore(other).setCalendar(first);
    await LedgerStore(other).addEntry(
      amount: 100,
      day: sampleToday,
      calendar: first,
      categoryId: 'builtin-fun',
    );
    final store = CsvStore(other);
    final rows = readCsv(
      await store.export(currency: 'INR', categoryName: (c) => c.builtIn!),
    );
    expect(await store.importOwn(rows), (added: 0, skipped: 2));
  });

  test('an import completes months that were only touched', () async {
    final rows = readCsv(await export());
    // A new phone where the pay was entered again and something was undone.
    final store = LedgerStore(other);
    await SettingsStore(other).setCalendar(sampleCalendar);
    await SettingsStore(other).setCurrency('INR');
    final may = sampleCalendar.containing(sampleToday);
    await store.setSalary(6000000, period: may, onlyThisMonth: false);
    await store.deleteEntry(
      await store.addEntry(
        amount: 1,
        day: sampleToday,
        calendar: sampleCalendar,
        categoryId: 'builtin-fun',
      ),
    );
    await CsvStore(other).importOwn(rows);
    expect(await totals(other), await totals(db));
  });

  test(
    'left-over months from another start day do not get in the way',
    () async {
      final store = LedgerStore(other);
      final first = MonthCalendar(const StartDay(1));
      await store.deleteEntry(
        await store.addEntry(
          amount: 1,
          day: sampleToday,
          calendar: first,
          categoryId: 'builtin-fun',
        ),
      );
      await CsvStore(other).importOwn(readCsv(await export()));
      expect(await totals(other), await totals(db));
    },
  );

  test('an older change of the start day is no obstacle', () async {
    final changed = MonthCalendar(const StartDay(1))
        .changedTo(const StartDay(25), Day(2026, 11, 3));
    await SettingsStore(db).setCalendar(changed);
    await SettingsStore(other).setCalendar(sampleCalendar);
    await SettingsStore(other).setCurrency('INR');
    await LedgerStore(other).setSalary(
      1,
      period: sampleCalendar.containing(sampleToday),
      onlyThisMonth: false,
    );
    final rows = readCsv(await export());
    expect((await CsvStore(other).importOwn(rows)).added, greaterThan(0));
  });

  test('bank rows from the day of a check are not counted twice', () async {
    final calendar = MonthCalendar(const StartDay(1));
    final store = LedgerStore(other);
    final period = calendar.containing(sampleToday);
    await store.setSalary(10000, period: period, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: period);
    await store.checkBalance(period: period, day: sampleToday, inHand: 9500);
    await CsvStore(other).importEntries(
      [
        ImportEntry(
          day: sampleToday,
          amount: 500,
          isIncome: false,
          note: 'Lunch',
          category: '',
        ),
      ],
      calendar: calendar,
      categoryIds: const {},
      otherwise: 'builtin-other',
    );
    final s = (await store.month(period, calendar)).summary(sampleToday);
    expect((s.untracked, s.left), (0, 9500));
  });

  test('an old file cannot make a goal pay more than it holds', () async {
    final calendar = MonthCalendar(const StartDay(1));
    final april = calendar.containing(Day(2027, 4, 1));
    final goals = GoalStore(other);
    final ledger = LedgerStore(other);
    final id = await goals.add(name: 'Goa', type: GoalType.trip, target: 5000);
    await goals.setAside({id: 1000}, period: april, day: april.start);
    final expense = await ledger.addEntry(
      amount: 800,
      day: april.start,
      calendar: calendar,
      categoryId: 'builtin-fun',
      goalId: id,
      fromGoal: 800,
    );
    final rows = readCsv(
      await CsvStore(other)
          .export(currency: 'INR', categoryName: (c) => c.name ?? c.builtIn!),
    );
    await ledger.deleteEntry(expense);
    await goals.addMove(
      id,
      kind: GoalMoveKind.takeOut,
      amount: 1000,
      period: april,
      day: april.start,
    );
    await expectLater(
      CsvStore(other).importOwn(rows),
      throwsA(isA<NotEnoughInGoalException>()),
    );
    expect((await ledger.month(april, calendar)).entries, isEmpty);
  });

  test('income stays tied to its goal through a file', () async {
    final calendar = MonthCalendar(const StartDay(1));
    final ledger = LedgerStore(db);
    final goal = (await db.select(db.goals).get()).first.id;
    final id = await ledger.addEntry(
      kind: EntryKind.income,
      amount: 700,
      day: Day(2027, 4, 2),
      calendar: calendar,
      toGoal: goal,
    );
    await CsvStore(other).importOwn(readCsv(await export()));
    expect((await LedgerStore(other).moveOfIncome(id))!.goalId, goal);
  });

  test('years of expenses come back quickly, with removed ones', () async {
    final month = (await db.select(db.budgetMonths).get()).first;
    await db.batch((batch) {
      for (var i = 0; i < 24000; i++) {
        batch.customStatement(
          'INSERT INTO entries (id, month_id, kind, amount, day, '
          "category_id, created_at, updated_at) VALUES (?, ?, 'expense', 5, "
          "?, 'builtin-fun', 1, 1)",
          ['n$i', month.id, '${month.startDay}'],
        );
      }
    });
    final rows = readCsv(await export());
    final watch = Stopwatch()..start();
    final result = await CsvStore(other).importOwn(rows);
    expect(watch.elapsed, lessThan(const Duration(seconds: 8)));
    expect(result.skipped, 0);
    expect(await totals(other), await totals(db));

    await other.customStatement(
      "UPDATE entries SET deleted_at = 1 WHERE id = 'n7'",
    );
    final again = await CsvStore(other).importOwn(rows);
    expect(again.added, 1);
    expect(await totals(other), await totals(db));
  });

  test('an amount that cannot be is reported with its line', () async {
    final rows = readCsv(await export());
    final at = rows.indexWhere((row) => row.cells.first == 'expense');
    final column = rows.first.cells.indexOf('amount');
    final row = rows[at];
    rows[at] = (line: row.line, cells: [...row.cells]..[column] = '0');
    await expectLater(
      CsvStore(other).importOwn(rows),
      throwsA(isA<BadFileException>().having((e) => e.line, 'line', row.line)),
    );
  });

  test('the same expense twice in one file is added once', () async {
    final rows = readCsv(await export());
    final expense = rows.firstWhere((row) => row.cells.first == 'expense');
    await CsvStore(other).importOwn([...rows, expense]);
    expect(await totals(other), await totals(db));
  });
}
