import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/history_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/domain/yearly_costs.dart';

import 'sample_data.dart';

void main() {
  late AppDatabase db;
  late HistoryStore store;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = HistoryStore(db);
  });
  tearDown(() => db.close());

  Future<void> addMonth(int index, {int entries = 0}) async {
    final first = DateTime.utc(2027, 4 - index);
    final next = DateTime.utc(2027, 5 - index);
    final id = '${Day.of(first)}'.substring(0, 7);
    await db.customStatement(
      'INSERT INTO budget_months (id, start_day, end_day, created_at, '
      'updated_at) VALUES (?, ?, ?, 1, 1)',
      [id, '${Day.of(first)}', '${Day.of(next)}'],
    );
    await db.batch((batch) {
      for (var i = 0; i < entries; i++) {
        batch.customStatement(
          'INSERT INTO entries (id, month_id, kind, amount, day, note, '
          "created_at, updated_at) VALUES (?, ?, 'expense', 5, ?, ?, 1, 1)",
          [
            '$id-$i',
            id,
            '$id-${'${i % 28 + 1}'.padLeft(2, '0')}',
            'Note ${i % 90}x',
          ],
        );
      }
    });
  }

  test('reads live expenses only, newest first', () async {
    await fillSample(db);
    final history = await store.load();
    expect(history.newestFirst, isNotEmpty);
    final live = await db
        .customSelect(
          "SELECT id FROM entries WHERE kind = 'expense' AND deleted_at IS NULL",
        )
        .get();
    expect(
      {for (final e in history.newestFirst) e.id},
      {for (final row in live) row.read<String>('id')},
    );
    expect(history.newestFirst.any((e) => e.hasMoneyBack), isTrue);
    for (var i = 1; i < history.newestFirst.length; i++) {
      expect(
        history.newestFirst[i].day <= history.newestFirst[i - 1].day,
        isTrue,
      );
    }
  });

  test('tells the time only when it means something', () async {
    await addMonth(0);
    final noon = DateTime(2027, 4, 9, 12, 30).millisecondsSinceEpoch;
    Future<void> add(
      String id,
      String day,
      int at, {
      String? batch,
    }) => db.customStatement(
      'INSERT INTO entries (id, month_id, kind, amount, day, created_at, '
      "updated_at, batch_id) VALUES (?, '2027-04', 'expense', 5, ?, ?, 1, ?)",
      [id, day, at, batch],
    );
    await add('told', '2027-04-09', noon);
    await add('later', '2027-04-08', noon);
    await add('imported', '2027-04-09', noon, batch: 'x');
    await db.customStatement(
      'INSERT INTO balance_checks (id, month_id, day, checked_at, in_hand, '
      "created_at, updated_at) VALUES ('c', '2027-04', '2027-04-09', ?, 1, 1, 1)",
      [noon + 60000],
    );
    await add('before-check', '2027-04-09', noon + 59999);
    final history = await store.load();
    expect(
      {
        for (final e in history.newestFirst)
          if (e.minuteOfDay != null) e.id: e.minuteOfDay,
      },
      {'told': 12 * 60 + 30},
    );
  });

  test('never reads half a month, and after a change only that one', () async {
    for (var i = 0; i < 24; i++) {
      await addMonth(i, entries: 1000);
    }
    final watch = Stopwatch()..start();
    final history = await store.load();
    expect(watch.elapsedMilliseconds, lessThan(1500));
    expect(history.newestFirst, hasLength(6000));
    expect(history.coversFrom, Day(2026, 11, 1));

    await db.customStatement(
      "UPDATE entries SET note = 'New', updated_at = 9 WHERE id = '2027-02-3'",
    );
    final again = await store.load();
    expect(store.lastRead, {'2027-02'});
    expect(again.withKey('new'), hasLength(1));
    await store.load();
    expect(store.lastRead, isEmpty);
  });

  test('a time in the future does not hide later changes', () async {
    await addMonth(0, entries: 3);
    // Entered while the clock of the phone was a day ahead.
    await db.customStatement(
      "UPDATE entries SET updated_at = 9000 WHERE id = '2027-04-0'",
    );
    await store.load();
    await db.customStatement(
      "UPDATE entries SET amount = 7, updated_at = 20 WHERE id = '2027-04-1'",
    );
    final history = await store.load();
    expect(store.lastRead, {'2027-04'});
    expect(history.newestFirst.where((e) => e.amount == 7), hasLength(1));
  });

  test('a single payment is found with its day, while it counts', () async {
    await addMonth(0, entries: 2);
    await db.customStatement(
      "UPDATE entries SET deleted_at = 5 WHERE id = '2027-04-1'",
    );
    final payment = (await store.payment('2027-04-0'))!;
    expect(
      (payment.name, payment.amount, payment.day),
      ('Note 0x', 5, Day(2027, 4, 1)),
    );
    expect(await store.payment('2027-04-1'), isNull);
    expect(await store.payment('nothing'), isNull);
  });

  group('a year ago', () {
    final today = Day(2027, 4, 12);

    Future<void> add(
      String id,
      String day,
      String note, {
      int amount = 9000,
      String kind = 'expense',
      String? category,
      String? refersTo,
      int fromGoal = 0,
      int? deletedAt,
    }) => db.customStatement(
      'INSERT INTO entries (id, month_id, kind, amount, day, note, '
      'category_id, refers_to, from_goal, deleted_at, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, 1)',
      [
        id, day.substring(0, 7), kind, amount, day, note, category, //
        refersTo, fromGoal, deletedAt,
      ],
    );

    Future<void> addBill(
      String id,
      Day day,
      String name, {
      String status = 'paid',
      int? actual,
      int fromGoal = 0,
    }) async {
      await db.customStatement(
        'INSERT INTO fixed_series (id, created_at, updated_at) '
        'VALUES (?, 1, 1)',
        [id],
      );
      await db.customStatement(
        'INSERT INTO fixed_items (id, month_id, series_id, name, category_id, '
        'planned, actual, status, due_date, paid_at, from_goal, created_at, '
        "updated_at) VALUES (?, ?, ?, ?, 'builtin-home', 8000, ?, ?, ?, ?, ?, "
        '1, 1)',
        [
          id,
          '$day'.substring(0, 7),
          id,
          name,
          actual,
          status,
          '$day',
          status == 'paid'
              ? DateTime(
                  day.year,
                  day.month,
                  day.day,
                  12,
                ).millisecondsSinceEpoch
              : null,
          fromGoal,
        ],
      );
    }

    Future<List<String>> coming() async => [
      for (final cost in yearlyCostsComing(
        await store.yearAgo(today: today, salary: 100000),
        today: today,
        salary: 100000,
        planned: const [],
        choices: const SuggestionChoices(),
      ))
        cost.name,
    ];

    test('reads expenses and paid bills that count', () async {
      for (var i = 0; i < 26; i++) {
        await addMonth(i);
      }
      await add('a', '2026-06-01', 'Road tax', category: 'builtin-transport');
      await add('small', '2026-06-01', 'LIC a', amount: 4999);
      await add('goal', '2026-06-01', 'LIC b', fromGoal: 1);
      await add('gone', '2026-06-01', 'LIC c', deletedAt: 5);
      await add('back', '2026-06-01', 'LIC d');
      await add('r', '2026-06-02', '', kind: 'moneyBack', refersTo: 'back');
      await add('early', '2026-04-20', 'LIC e');
      await addBill('b', Day(2026, 6, 9), 'House tax', actual: 7000);
      await addBill('open', Day(2026, 6, 9), 'LIC f', status: 'open');
      await addBill('goal bill', Day(2026, 6, 9), 'LIC g', fromGoal: 1);

      final past = await store.yearAgo(today: today, salary: 100000);
      expect(
        {
          for (final p in past.payments)
            (p.id, p.amount, '${p.day}', p.builtIn),
        },
        {
          ('a', 9000, '2026-06-01', 'transport'),
          ('b', 7000, '2026-06-09', 'home'),
        },
      );
      expect(await coming(), ['Road tax', 'House tax']);
      for (final salary in [null, 0]) {
        final none = await store.yearAgo(today: today, salary: salary);
        expect(none.payments, isEmpty);
      }
    });

    test('sees the same name in other months, as expense or bill', () async {
      for (var i = -1; i < 26; i++) {
        await addMonth(i);
      }
      await add('a', '2026-06-01', 'Road tax');
      await add('b', '2026-06-02', 'House tax');
      await add('c', '2026-06-03', 'Diwali gift');
      await add('d', '2025-06-20', 'diwali GIFT!', amount: 5);
      expect(await coming(), ['Road tax', 'House tax']);
      // Not in that month after all.
      await addBill('skipped', Day(2027, 2, 9), 'Road tax', status: 'skipped');
      expect(await coming(), ['Road tax', 'House tax']);
      await addBill('bill', Day(2027, 2, 9), 'ROAD TAX', status: 'open');
      expect(await coming(), ['House tax', 'Diwali gift']);
      // Already written down for this year.
      await add('later', '2027-05-30', 'house tax', amount: 5);
      expect(await coming(), ['Diwali gift']);
    });

    test('does not take what came back for a payment', () async {
      for (var i = 0; i < 26; i++) {
        await addMonth(i);
      }
      await add('now', '2026-06-01', 'Goa flight');
      await add('before', '2025-06-05', 'Goa flight');
      expect(await coming(), ['Goa flight']);
      await add('r', '2025-06-09', '', kind: 'moneyBack', refersTo: 'before');
      expect(await coming(), isEmpty);
      // Money back that was removed again changes nothing.
      await db.customStatement(
        "UPDATE entries SET deleted_at = 5 WHERE id = 'r'",
      );
      expect(await coming(), ['Goa flight']);
      // It was still there in another month.
      await add('other', '2027-01-05', 'Goa flight');
      await add('r2', '2027-01-06', '', kind: 'moneyBack', refersTo: 'other');
      expect(await coming(), isEmpty);
    });

    test('goes by the months of the user, not of the calendar', () async {
      Future<void> month(String id, String start, String end) =>
          db.customStatement(
            'INSERT INTO budget_months (id, start_day, end_day, created_at, '
            'updated_at) VALUES (?, ?, ?, 1, 1)',
            [id, start, end],
          );
      await month('2026-04', '2026-04-25', '2026-05-25');
      await month('2026-05', '2026-05-25', '2026-06-25');
      Future<void> pay(
        String id,
        String month,
        String day,
        String note,
      ) => db.customStatement(
        'INSERT INTO entries (id, month_id, kind, amount, day, note, '
        "created_at, updated_at) VALUES (?, ?, 'expense', 9000, ?, ?, 1, 1)",
        [id, month, day, note],
      );
      // Two parts in one month, and two parts in two months.
      await pay('a', '2026-04', '2026-04-28', 'School fees');
      await pay('b', '2026-04', '2026-05-03', 'School fees');
      await pay('c', '2026-04', '2026-05-24', 'College fees');
      await pay('d', '2026-05', '2026-05-26', 'College fees');
      expect(await coming(), ['School fees']);
    });

    test('reads many different names and tiny amounts quickly', () async {
      for (var i = 0; i < 24; i++) {
        await addMonth(i, entries: 1);
      }
      // No two notes are the same, in any script.
      await db.customStatement(
        'WITH RECURSIVE n(i) AS (SELECT 0 UNION ALL SELECT i + 1 FROM n '
        'WHERE i < 23999) '
        'INSERT INTO entries (id, month_id, kind, amount, day, note, '
        "created_at, updated_at) SELECT 'm' || i, m.id, 'expense', 5, "
        "substr(m.start_day, 1, 8) || printf('%02d', i % 28 + 1), "
        "'दिवाली \"x\" ' || i || 'k', 1, 1 "
        'FROM n JOIN (SELECT id, start_day, row_number() OVER '
        '(ORDER BY id) AS nr FROM budget_months) m ON m.nr = i % 24 + 1',
      );
      final watch = Stopwatch()..start();
      // A month with hardly any income.
      final past = await store.yearAgo(today: today, salary: 1);
      expect(past.payments.length, greaterThan(2000));
      expect(past.seen, hasLength(greaterThan(2000)));
      expect(watch.elapsedMilliseconds, lessThan(1500));
    });

    test('never overlooks a monthly cost among many expenses', () async {
      for (var i = 0; i < 26; i++) {
        await addMonth(i, entries: 1000);
      }
      await add('then', '2026-06-01', 'School fees');
      await add('yearly', '2026-06-01', 'Road tax');
      await add('again', '2026-05-02', 'School fees', amount: 5);
      final watch = Stopwatch()..start();
      expect(await coming(), ['Road tax']);
      expect(watch.elapsedMilliseconds, lessThan(1500));
      // The history itself does not reach that far.
      expect((await store.load()).coversFrom, Day(2026, 11, 1));
    });
  });

  test('two quick changes of the choices do not lose each other', () async {
    final settings = SettingsStore(db);
    final today = Day(2027, 4, 12);
    await Future.wait([
      settings.changeSuggestions(
        today,
        (c) => c.turned(SuggestionKind.usual, on: false),
      ),
      settings.changeSuggestions(
        today,
        (c) => c.turned(SuggestionKind.range, on: false),
      ),
    ]);
    final choices = await settings.watchSuggestions().first;
    expect(choices.off, {SuggestionKind.usual, SuggestionKind.range});
  });
}
