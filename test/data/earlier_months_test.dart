import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';

import 'settle.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final march = calendar.before(april);
final today = Day(2027, 4, 12);

/// Longer than two changes need to get different times.
Future<void> settle() => settleStreams();

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  Future<String> spend(int amount, Day day) => store.addEntry(
    amount: amount,
    day: day,
    calendar: calendar,
    categoryId: 'builtin-fun',
  );

  test('gives the six months before, as their own screens show them', () async {
    await store.setSalary(
      60000,
      period: calendar.step(april, -8),
      onlyThisMonth: false,
    );
    for (var i = -8; i <= 0; i++) {
      final period = calendar.step(april, i);
      await spend(700, period.start.addDays(3));
      await store.checkBalance(
        period: period,
        day: period.start.addDays(5),
        inHand: 50000,
      );
    }
    final found = await store.watchEarlier(april, calendar).first;
    expect(
      [for (final month in found.months) month.period],
      [for (var i = -6; i < 0; i++) calendar.step(april, i)],
    );
    expect(found.firstLogged, calendar.step(april, -8).start.addDays(3));
    for (final seen in found.months) {
      final own = await store.month(seen.period, calendar);
      final (a, b) = (seen.summary(today), own.summary(today));
      expect(
        (a.everyday, a.untracked, a.left),
        (b.everyday, b.untracked, b.left),
      );
    }
  });

  test('has nothing to say about an empty app', () async {
    final found = await store.watchEarlier(april, calendar).first;
    expect(found.firstLogged, isNull);
    expect(found.months, hasLength(6));
    expect(found.months.every((month) => month.isEmpty), isTrue);
  });

  test('follows months that began on another day', () async {
    final changed = calendar.changedTo(const StartDay(15), march.start);
    final now = changed.containing(Day(2027, 4, 20));
    final found = await store.watchEarlier(now, changed).first;
    expect(found.months.last.period, Period(march.start, now.start));
    expect(found.months.last.period.length, 45);
  });

  test('looks again only after a change to an earlier month', () async {
    final old = await spend(700, march.start);
    final rent = await store.addFixed(
      period: march,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
    );
    final seen = <EarlierMonths>[];
    final looking = store.watchEarlier(april, calendar).listen(seen.add);
    addTearDown(looking.cancel);
    await settle();
    expect(seen, hasLength(1));

    // Everything a normal day brings.
    final recent = await spend(90, today);
    await store.setSalary(60000, period: april, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: april);
    await store.checkBalance(period: april, day: today, inHand: 50000);
    await settle();
    expect(seen, hasLength(1));

    Future<void> expectOneMore(Future<void> Function() change) async {
      final before = seen.length;
      await change();
      await settle();
      expect(seen, hasLength(before + 1));
    }

    int marchSpending() => seen.last.months.last.summary(today).everyday;
    Future<void> correct(String id, int amount, Day day) => store.updateEntry(
      id,
      amount: amount,
      day: day,
      calendar: calendar,
      categoryId: 'builtin-fun',
      note: '',
    );
    await expectOneMore(() => correct(old, 800, march.start));
    expect(marchSpending(), 800);
    await expectOneMore(() => correct(recent, 90, march.lastDay));
    expect(marchSpending(), 890);
    await expectOneMore(() => correct(recent, 90, today));
    expect(marchSpending(), 800);
    await expectOneMore(() => store.markPaid(rent, actual: 21000));
    expect(seen.last.months.last.summary(today).fixed, 21000);
    await expectOneMore(() => store.deleteEntry(old));
    expect(marchSpending(), 0);
    expect(seen.last.firstLogged, today);
    await expectOneMore(() => store.restoreEntries([old]));
    expect(marchSpending(), 800);
  });

  test('sees a change also after the clock was once ahead', () async {
    await spend(10, march.start);
    await db.customStatement('UPDATE entries SET updated_at = updated_at * 2');
    final old = await spend(700, march.start);
    var seen = 0;
    final looking = store.watchEarlier(april, calendar).listen((_) => seen++);
    addTearDown(looking.cancel);
    await settle();
    await store.updateEntry(
      old,
      amount: 800,
      day: march.start,
      calendar: calendar,
      categoryId: 'builtin-fun',
      note: '',
    );
    await settle();
    expect(seen, 2);
  });

  test('older data and older bills change what the months are worth', () async {
    await spend(700, march.start.addDays(9));
    EarlierMonths? seen;
    final looking = store
        .watchEarlier(april, calendar)
        .listen((found) => seen = found);
    addTearDown(looking.cancel);
    await settle();
    expect(seen!.firstLogged, march.start.addDays(9));
    expect(seen!.months.last.needsSetup, isFalse);

    // Both are from long before the six months.
    final longAgo = calendar.step(april, -9);
    await spend(50, longAgo.start);
    await settle();
    expect(seen!.firstLogged, longAgo.start);
    await store.addFixed(
      period: longAgo,
      calendar: calendar,
      name: 'वाड़ेकरी',
      planned: 20000,
      categoryId: 'builtin-home',
    );
    await settle();
    expect(seen!.months.last.needsSetup, isTrue);
  });

  test('missing money follows later corrections', () async {
    await store.setSalary(60000, period: march, onlyThisMonth: false);
    await store.setSalaryState(
      SalaryState.received,
      period: march,
      receivedAt: 1,
    );
    await store.checkBalance(period: march, day: march.lastDay, inHand: 50000);
    EarlierMonths? seen;
    final looking = store
        .watchEarlier(april, calendar)
        .listen((found) => seen = found);
    addTearDown(looking.cancel);
    int untracked() => seen!.months.last.summary(today).untracked;
    await settle();
    expect(untracked(), 10000);
    await spend(4000, march.start);
    await settle();
    expect(untracked(), 6000);
    await store.setSalary(55000, period: march, onlyThisMonth: false);
    await settle();
    expect(untracked(), 1000);
  });

  test('years of expenses are read once, not after every save', () async {
    for (var i = 0; i < 24; i++) {
      final period = calendar.step(april, -i);
      await store.ensureMonth(period);
      await db.batch((batch) {
        for (var n = 0; n < 1000; n++) {
          batch.customStatement(
            'INSERT INTO entries (id, month_id, kind, amount, day, '
            "created_at, updated_at) VALUES (?, ?, 'expense', 5, ?, 1, 1)",
            ['$i-$n', period.id, '${period.start.addDays(n % 28)}'],
          );
        }
      });
    }
    var seen = 0;
    final looking = store.watchEarlier(april, calendar).listen((found) {
      seen++;
      expect(found.months.map((month) => month.entries.length), [
        for (var i = 0; i < 6; i++) 1000,
      ]);
    });
    addTearDown(looking.cancel);
    while (seen == 0) {
      await settle();
    }
    for (var i = 0; i < 10; i++) {
      await spend(90, today);
      await settle();
    }
    expect(seen, 1);
  });

  test('looks again when a bill of this month was in an old check', () async {
    await store.setSalary(60000, period: march, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: march);
    final rent = await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
    );
    await store.checkBalance(period: march, day: march.lastDay, inHand: 40000);
    final seen = <EarlierMonths>[];
    final looking = store.watchEarlier(april, calendar).listen(seen.add);
    addTearDown(looking.cancel);
    int missing() => seen.last.months.last.summary(today).untracked;
    await settle();
    expect(missing(), 20000);
    final at = (await store.month(march, calendar)).check!.checkedAt;
    await store.markPaid(rent, paidAt: at);
    await settle();
    expect(missing(), 0);
    await store.markOpen(rent);
    await settle();
    expect(missing(), 20000);
  });
}
