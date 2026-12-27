import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/activity_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';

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

  test('many years are read quickly', () async {
    await db.batch((batch) {
      batch.insertAll(db.budgetMonths, [
        for (var i = 0; i < 60; i++)
          BudgetMonthsCompanion.insert(
            id: calendar.step(april, -i).id,
            startDay: calendar.step(april, -i).start,
            endDay: calendar.step(april, -i).end,
          ),
      ]);
      batch.insertAll(db.entries, [
        for (var i = 0; i < 24000; i++)
          EntriesCompanion.insert(
            id: 'e$i',
            monthId: calendar.step(april, -(i % 60)).id,
            kind: EntryKind.expense,
            amount: 100 + i,
            day: calendar.step(april, -(i % 60)).start.addDays(i % 28),
          ),
      ]);
    });
    final watch = Stopwatch()..start();
    expect(await activity.latest(100), hasLength(100));
    expect(await activity.latest(5000), hasLength(5000));
    expect(watch.elapsedMilliseconds, lessThan(2000));
  });
}
