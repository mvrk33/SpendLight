import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';

final calendar = MonthCalendar(const StartDay(1));
final first = calendar.containing(Day(2026, 11, 1));
final months = [for (var i = 0; i < 6; i++) calendar.step(first, i)];

/// The database chooses the latest payment of every bill that does not come each
/// month. Here the same is worked out in plain Dart, from every payment.
void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
    for (final month in months) {
      await store.ensureMonth(month);
    }
  });
  tearDown(() => db.close());

  Future<void> addSeries(String id, {bool isMonthly = false, Day? lastDay}) =>
      db
          .into(db.fixedSeries)
          .insert(
            FixedSeriesCompanion.insert(
              id: id,
              dueDay: const Value(7),
              repeat: Value(isMonthly ? BillRepeat.month : BillRepeat.week),
              every: Value(isMonthly ? 1 : 2),
              firstDue: Value(isMonthly ? null : first.start),
              lastDay: Value(lastDay),
              reminder: const Value(BillReminder.automatic),
            ),
          );

  Future<void> addItem(
    String id,
    String series,
    Period month, {
    required int occurrence,
    Day? due,
    bool isDeleted = false,
    int? actual,
  }) => db
      .into(db.fixedItems)
      .insert(
        FixedItemsCompanion.insert(
          id: id,
          monthId: month.id,
          seriesId: series,
          occurrence: Value(occurrence),
          name: 'Bill $id',
          categoryId: 'builtin-home',
          planned: 100,
          actual: Value(actual),
          status: Value(
            occurrence == 0
                ? FixedStatus.skipped
                : actual == null
                ? FixedStatus.open
                : FixedStatus.paid,
          ),
          dueDate: Value(due),
          deletedAt: Value(isDeleted ? 1 : null),
        ),
      );

  String told(CopySource source) => [
    source.seriesId,
    source.name,
    source.planned,
    source.actual,
    source.categoryId,
    source.dueDay,
    source.rhythm.repeat,
    source.rhythm.every,
    source.rhythm.firstDue,
    source.lastDay,
    source.reminder,
  ].join(' ');

  Future<List<({CopySource source, String? paidIn})>> plain() async {
    final series = {
      for (final row in await db.select(db.fixedSeries).get()) row.id: row,
    };
    // Without an order these come as they were added.
    final all = await db.select(db.fixedItems).get();
    final items =
        [
          for (final (nr, item) in all.indexed)
            if (item.deletedAt == null &&
                series[item.seriesId]!.firstDue != null)
              (nr: nr, item: item),
        ]..sort((a, b) {
          var by = b.item.monthId.compareTo(a.item.monthId);
          if (by != 0) return by;
          int kept(FixedItemRow item) => item.occurrence == 0 ? 0 : 1;
          by = kept(a.item) - kept(b.item);
          if (by != 0) return by;
          by = (b.item.dueDate?.toString() ?? '').compareTo(
            a.item.dueDate?.toString() ?? '',
          );
          return by != 0 ? by : b.nr - a.nr;
        });
    final latest = <String, CopySource>{};
    final paidIn = <String, String>{};
    for (final (nr: _, :item) in items) {
      final row = series[item.seriesId]!;
      latest[row.id] ??= CopySource(
        seriesId: row.id,
        name: item.name,
        planned: item.planned,
        actual: item.status == FixedStatus.paid ? item.actual : null,
        categoryId: item.categoryId,
        dueDay: row.dueDay,
        rhythm: row.rhythm,
        lastDay: row.lastDay,
        reminder: row.reminder,
      );
      if (item.occurrence != 0) paidIn[row.id] ??= item.monthId;
    }
    return [
      for (final MapEntry(:key, :value) in latest.entries)
        (source: value, paidIn: paidIn[key]),
    ];
  }

  test('is the same as when every payment is looked at', () async {
    final random = Random(7);
    for (var s = 0; s < 80; s++) {
      final isMonthly = s % 10 == 9;
      // Those that are over show in which month they were paid last.
      final hasEnded = random.nextInt(3) > 0;
      await addSeries(
        's$s',
        isMonthly: isMonthly,
        lastDay: hasEnded ? months[random.nextInt(4)].lastDay : null,
      );
      for (final (m, month) in months.indexed) {
        // Some months have nothing, only what is kept, or both.
        for (var o = random.nextInt(2); o < random.nextInt(5); o++) {
          await addItem(
            '$s-$m-$o',
            's$s',
            month,
            occurrence: o,
            // Often the same day, and at times none.
            due: o == 0 || random.nextInt(6) == 0
                ? null
                : month.start.addDays(random.nextInt(3)),
            isDeleted: random.nextInt(4) == 0,
            actual: random.nextBool() ? 100 + random.nextInt(50) : null,
          );
        }
      }
    }
    final wanted = await plain();
    expect(wanted.length, greaterThan(50));
    expect(wanted.where((bill) => bill.paidIn == null), isNotEmpty);
    expect(
      [for (final bill in await store.billsWithRhythm()) told(bill)],
      [for (final bill in wanted) told(bill.source)],
    );
    var lastPaidHere = 0;
    for (final month in months) {
      final offered = [
        for (final (:source, :paidIn) in wanted)
          if (paidIn == month.id || !source.isOver(month.end)) told(source),
      ];
      lastPaidHere += [
        for (final (:source, :paidIn) in wanted)
          if (paidIn == month.id && source.isOver(month.end)) source,
      ].length;
      expect(
        [
          for (final source in await store.copySources(month))
            if (!source.rhythm.isOrdinary) told(source),
        ],
        offered,
        reason: month.id,
      );
    }
    // Or the month of the last payment would not have been looked at.
    expect(lastPaidHere, greaterThan(10));
  });

  test('takes the one that was added last of two on the same day', () async {
    await addSeries('gym');
    final due = months[2].start;
    await addItem('b', 'gym', months[2], occurrence: 1, due: due);
    await addItem('a', 'gym', months[2], occurrence: 2, due: due);
    expect((await store.billsWithRhythm()).single.name, 'Bill a');
  });

  test('what is kept counts before the payments of its month', () async {
    await addSeries('gym', lastDay: months[1].lastDay);
    await addItem(
      'paid',
      'gym',
      months[1],
      occurrence: 1,
      due: months[1].start,
      actual: 90,
    );
    await addItem('kept', 'gym', months[1], occurrence: 0);
    final bill = (await store.billsWithRhythm()).single;
    expect((bill.name, bill.actual), ('Bill kept', null));
    expect(await store.copySources(months[1]), hasLength(1));
    expect(await store.copySources(months[2]), isEmpty);
  });

  test('whoever watches is told of a change', () async {
    await addSeries('gym');
    await addItem('a', 'gym', months[0], occurrence: 1, due: months[0].start);
    final names = store.watchBillsWithRhythm().map((b) => b.single.name);
    final seen = expectLater(names, emitsInOrder(['Bill a', 'Bill b']));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await addItem('b', 'gym', months[1], occurrence: 1, due: months[1].start);
    await seen;
  });
}
