import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/history_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/suggestions.dart';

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
