import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/activity_store.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/activity_search.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/money.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final march = calendar.before(april);

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late ActivityStore activity;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    ledger = LedgerStore(db);
    activity = ActivityStore(db);
  });
  tearDown(() => db.close());

  Future<String> spend(int amount, Day day, {String note = ''}) =>
      ledger.addEntry(
        amount: amount,
        day: day,
        calendar: calendar,
        categoryId: 'builtin-fun',
        note: note,
      );
  Future<String> bill(String name, {int planned = 900}) => ledger.addFixed(
    period: march,
    calendar: calendar,
    name: name,
    planned: planned,
    categoryId: 'builtin-home',
    dueDay: 5,
  );

  test('everything from every month, newest first', () async {
    final goals = GoalStore(db);
    final trip = await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 5000,
    );
    await spend(100, Day(2027, 3, 2));
    final bag = await spend(200, Day(2027, 4, 3), note: 'Bag');
    await ledger.saveMoneyBack(
      expenseId: bag,
      amount: 50,
      day: Day(2027, 4, 5),
      calendar: calendar,
    );
    await ledger.addEntry(
      kind: EntryKind.income,
      amount: 700,
      day: Day(2027, 4, 1),
      calendar: calendar,
    );
    final rent = await bill('Rent');
    await bill('Still open');
    // Paid late, so it happened in April although it belongs to March.
    await ledger.markPaid(
      rent,
      actual: 950,
      paidAt: DateTime(2027, 4, 4, 12).millisecondsSinceEpoch,
    );
    await goals.setAside({trip: 60}, period: april, day: Day(2027, 4, 2));

    final rows = await activity.latest(100);
    expect(
      [for (final r in rows) '${r.day.day} ${r.kind.name} ${r.amount}'],
      [
        '5 moneyBack 50',
        '4 bill 950',
        '3 expense 200',
        '2 setAside 60',
        '1 income 700',
        '2 expense 100',
      ],
    );
    expect(rows[1].monthId, march.id);
    expect((rows[2].text, rows[2].cameBack), ('Bag', 50));
    expect((rows[3].text, rows[3].goalId), ('Goa', trip));
    expect(await activity.latest(2), hasLength(2));
  });

  test('what was deleted is gone, and a deleted goal has no page', () async {
    final id = await spend(100, Day(2027, 4, 2));
    final goals = GoalStore(db);
    final trip = await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 5000,
    );
    await goals.setAside({trip: 60}, period: april, day: Day(2027, 4, 2));
    await db.customStatement('UPDATE goals SET deleted_at = 1');
    await ledger.deleteEntry(id);
    final rows = await activity.latest(10);
    expect(rows.single.kind, LogKind.setAside);
    expect(rows.single.goalId, isNull);
  });

  /// 24,000 expenses over 60 months.
  Future<void> addManyYears() => db.batch((batch) {
    final months = [for (var i = 0; i < 60; i++) calendar.step(april, -i)];
    batch.insertAll(db.budgetMonths, [
      for (final month in months)
        BudgetMonthsCompanion.insert(
          id: month.id,
          startDay: month.start,
          endDay: month.end,
        ),
    ]);
    batch.insertAll(db.entries, [
      for (var i = 0; i < 24000; i++)
        EntriesCompanion.insert(
          id: 'e$i',
          monthId: months[i % 60].id,
          kind: EntryKind.expense,
          amount: 100 + i,
          day: months[i % 60].start.addDays(i % 28),
          note: Value(i.isEven ? 'Petrol' : 'Édith $i'),
        ),
    ]);
  });

  test('many years are read quickly', () async {
    await addManyYears();
    final watch = Stopwatch()..start();
    expect(await activity.latest(100), hasLength(100));
    expect(await activity.latest(5000), hasLength(5000));
    expect(watch.elapsedMilliseconds, lessThan(2000));
  });

  group('search', () {
    final today = Day(2027, 4, 12);

    Future<ActivityFound> find(
      String text, {
      MonthCalendar? of,
      bool isHidden = false,
      int limit = 100,
    }) => activity.find(
      parseSearch(
        text,
        categories: const {
          'builtin-fun': 'मनोरंजन',
          'builtin-home': 'Rent and home',
        },
        months: const [
          'January', 'February', 'March', 'April', 'May', 'June', //
          'July', 'August', 'September', 'October', 'November', 'December',
        ],
        over: const {'over'},
        under: const {'under'},
        amountOf: isHidden ? null : (text) => parseMinor(text, exponent: 2),
      ),
      calendar: of ?? calendar,
      today: today,
      limit: limit,
    );
    Future<List<String>> texts(
      String text, {
      MonthCalendar? of,
      bool isHidden = false,
    }) async {
      final found = await find(text, of: of, isHidden: isHidden);
      expect(found.count, found.rows.length);
      return [for (final row in found.rows) '${row.text} ${row.day}'];
    }

    test('every word has to match', () async {
      await spend(150000, Day(2027, 4, 2), note: 'Petrol');
      await spend(90000, Day(2027, 3, 2), note: 'petrol Shell');
      await spend(150000, Day(2027, 3, 4), note: 'Bike service');
      await spend(80000, Day(2027, 2, 4), note: 'Service');
      expect(await texts('petrol april'), ['Petrol 2027-04-02']);
      expect(await texts('service 1500'), ['Bike service 2027-03-04']);
      expect(await texts('shell petr'), ['petrol Shell 2027-03-02']);
      expect(await texts('petrol 2026'), isEmpty);
      expect(await texts('petrol 2027'), hasLength(2));
      expect(await texts(''), hasLength(4));
      expect(await texts('petorl'), isEmpty);
    });

    test('a month is what stands under its heading, too', () async {
      final from25 = MonthCalendar(const StartDay(25));
      for (final day in [
        Day(2026, 12, 26),
        Day(2027, 3, 24),
        Day(2027, 3, 25),
        Day(2027, 4, 30),
        Day(2027, 5, 1),
      ]) {
        await ledger.addEntry(
          amount: 100,
          day: day,
          calendar: from25,
          note: 'x',
        );
      }
      expect(await texts('april', of: from25), [
        'x 2027-04-30',
        'x 2027-03-25',
      ]);
      expect(await texts('x january 2027', of: from25), ['x 2026-12-26']);
      expect(await texts('december 2026', of: from25), ['x 2026-12-26']);
      expect(await texts('december 2027', of: from25), isEmpty);
    });

    test('a number that is no year here does not narrow the month', () async {
      await spend(150000, Day(2027, 4, 2), note: 'Petrol');
      expect(await texts('1500 april'), ['Petrol 2027-04-02']);
    });

    test('special characters are searched as written', () async {
      for (final note in [
        '100% juice',
        '1000 juice',
        'a_b',
        'axb',
        r'c\d',
        'cd',
        "O'Neill",
      ]) {
        await spend(1, Day(2027, 4, 2), note: note);
      }
      expect(await texts('100%'), ['100% juice 2027-04-02']);
      expect(await texts('a_b'), ['a_b 2027-04-02']);
      expect(await texts(r'c\d'), [r'c\d 2027-04-02']);
      expect(await texts("o'n"), ["O'Neill 2027-04-02"]);
      expect(await texts('%'), hasLength(1));
      expect(await texts("' OR 1=1 --"), isEmpty);
    });

    test('every script is found', () async {
      await spend(1, Day(2027, 4, 1), note: 'Édith');
      await ledger.addEntry(
        amount: 1,
        day: Day(2027, 4, 2),
        calendar: calendar,
        note: 'सुबह की चाय',
      );
      await ledger.addEntry(
        amount: 1,
        day: Day(2027, 4, 3),
        calendar: calendar,
        note: 'रिक्\u200Dशा',
      );
      expect(await texts('édith'), ['Édith 2027-04-01']);
      expect(await texts('ÉDITH'), ['Édith 2027-04-01']);
      expect(await texts('चाय'), ['सुबह की चाय 2027-04-02']);
      // The invisible joiner makes no difference.
      expect(await texts('रिक्शा'), hasLength(1));
      // The translated name of its category.
      expect(await texts('मनो'), ['Édith 2027-04-01']);
    });

    test('a dot below is found however it was stored', () async {
      const notes = ['पढ\u093Cाई की फीस', 'प\u095Dाई की किताब'];
      for (final note in notes) {
        await spend(1, Day(2027, 4, 1), note: note);
      }
      expect(await texts('पढ\u093Cाई'), hasLength(2));
      expect(await texts('प\u095Dाई'), hasLength(2));
    });

    test('an amount may have its sign beside it', () async {
      await spend(150000, Day(2027, 4, 2), note: 'Petrol');
      for (final text in ['₹ 1,500', 'Rs. 1500', 'petrol over ₹ 1,000']) {
        expect(await texts(text), hasLength(1), reason: text);
      }
    });

    test('a file with very old and far days does no harm', () async {
      for (final day in [Day(1900, 1, 1), Day(2027, 4, 2), Day(2200, 12, 31)]) {
        await spend(100, day, note: 'Old');
      }
      final from25 = MonthCalendar(const StartDay(25));
      final watch = Stopwatch()..start();
      expect(await texts('april', of: from25), ['Old 2027-04-02']);
      expect(await texts('jan feb mar apr may june july', of: from25), isEmpty);
      expect(watch.elapsedMilliseconds, lessThan(1000));
      expect(await texts('old december 2200', of: from25), hasLength(1));
      expect((await find('old')).lastTime!.day, Day(2027, 4, 2));
    });

    test('a new user finds nothing, and nothing breaks', () async {
      for (final text in ['', 'april 2027', 'over 5', 'chai', '₹']) {
        final found = await find(text);
        expect((found.count, found.lastTime), (0, null));
        expect(found.rows, isEmpty);
      }
    });

    test('money back is found by itself, and never the last time', () async {
      final id = await spend(200, Day(2027, 4, 1), note: 'Bag');
      await ledger.saveMoneyBack(
        expenseId: id,
        amount: 50,
        day: Day(2027, 4, 5),
        calendar: calendar,
      );
      final all = await find('मनो');
      expect(all.lastTime!.kind, LogKind.expense);
      expect((all.lastTime!.amount, all.lastTime!.cameBack), (200, 50));
      expect((await find('0.50')).rows.single.kind, LogKind.moneyBack);
      // Undo of one row leaves the other as it was.
      final back = (await find('0.50')).rows.single.id;
      await ledger.deleteEntry(back);
      expect((await find('bag')).rows.single.cameBack, 0);
      expect((await find('0.50')).count, 0);
    });

    test('over and under make a range', () async {
      for (final amount in [100000, 100100, 150000, 200000]) {
        await spend(amount, Day(2027, 4, 2), note: '$amount');
      }
      expect(await texts('over 1000 under 2000'), [
        '150000 2027-04-02',
        '100100 2027-04-02',
      ]);
      expect(await texts('over 1500'), ['200000 2027-04-02']);
    });

    test('hidden amounts are not given away', () async {
      await spend(150000, Day(2027, 4, 2), note: 'Petrol');
      expect(await texts('1500'), hasLength(1));
      expect(await texts('1500', isHidden: true), isEmpty);
      expect(await texts('over 1000', isHidden: true), isEmpty);
      expect(await texts('petrol under 2000', isHidden: true), isEmpty);
    });

    test('bills and goals are found by name', () async {
      final rent = await bill('Flat');
      await bill('Flat, still open');
      await ledger.markPaid(
        rent,
        paidAt: DateTime(2027, 4, 4, 12).millisecondsSinceEpoch,
      );
      final goals = GoalStore(db);
      final trip = await goals.add(
        name: 'Flat in Goa',
        type: GoalType.trip,
        target: 5000,
      );
      await goals.setAside({trip: 60}, period: april, day: Day(2027, 4, 6));
      expect(await texts('flat'), [
        'Flat in Goa 2027-04-06',
        'Flat 2027-04-04',
      ]);
      expect(await texts('home'), ['Flat 2027-04-04']);
      // Setting money aside is not a time it was paid.
      final last = (await find('flat')).lastTime!;
      expect((last.kind, last.day), (LogKind.bill, Day(2027, 4, 4)));
    });

    test('the last time is not in the future', () async {
      await spend(100, Day(2027, 4, 1), note: 'Service');
      await spend(200, Day(2027, 4, 19), note: 'Service');
      final found = await find('service', limit: 1);
      expect((found.count, found.rows.single.amount), (2, 200));
      expect(found.lastTime!.amount, 100);
      expect((await find('april')).lastTime, isNull);
      expect((await find('nothing')).lastTime, isNull);
    });

    test('what was deleted is not found', () async {
      final id = await spend(100, Day(2027, 4, 1), note: 'Service');
      await ledger.deleteEntry(id);
      final found = await find('service april');
      expect(found.rows, isEmpty);
      expect((found.count, found.lastTime), (0, null));
    });

    test('many years are searched quickly, and pages have no gaps', () async {
      await addManyYears();
      final watch = Stopwatch()..start();
      final first = await find('édith');
      expect(watch.elapsedMilliseconds, lessThan(1000));
      expect((first.rows.length, first.count), (100, 12000));

      watch.reset();
      await find('petrol april over 50 2027 e');
      expect(watch.elapsedMilliseconds, lessThan(1000));

      final all = [
        for (final row in await activity.latest(24000))
          if (row.text.startsWith('É')) row.id,
      ];
      for (final limit in [100, 300, 500]) {
        final page = await find('édith', limit: limit);
        expect([for (final row in page.rows) row.id], all.take(limit));
      }
    });

    test('a search looks again after a change', () async {
      final found = activity.watchSearch(
        const ActivitySearch([SearchWord(text: 'chai')]),
        calendar: calendar,
        today: today,
        limit: 10,
      );
      final counts = expectLater(
        found.map((f) => f.count),
        emitsInOrder([0, 1]),
      );
      await pumpEventQueue();
      await spend(100, Day(2027, 4, 1), note: 'Chai');
      await counts;
    });

    test('a very long text does no harm', () async {
      expect(await texts('may 2027 a% ' * 500), isEmpty);
      expect(await texts('%' * 90000), isEmpty);
    });
  });

  test('an expense can be added again, without an old category', () async {
    final id = await spend(100, Day(2027, 4, 2), note: 'Cinema');
    expect(await activity.toAddAgain(id), (
      amount: 100,
      note: 'Cinema',
      categoryId: 'builtin-fun',
      memberId: null,
    ));
    await CategoryStore(db).setArchived('builtin-fun', isArchived: true);
    expect((await activity.toAddAgain(id))!.categoryId, isNull);
    await ledger.deleteEntry(id);
    expect(await activity.toAddAgain(id), isNull);
  });
}
