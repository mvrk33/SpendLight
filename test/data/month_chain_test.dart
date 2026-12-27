import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/reminder_plan.dart';

final calendar = MonthCalendar(const StartDay(1));
final february = calendar.containing(Day(2027, 2, 1));
final march = calendar.after(february);
final april = calendar.after(march);

/// A month has to come to the same amount wherever it is looked at from.
void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  test('a balance check says the same from the month after', () async {
    await store.setSalary(60000, period: february, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: february);
    await store.setSalaryState(SalaryState.received, period: march);
    // Rent of February is still open, so its money is still in the account.
    await store.addFixed(
      period: february,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
    );
    await store.startMonth(period: march, copy: const []);
    await store.decideCarry(march, decidedOn: 40000, carryIn: 40000);
    await store.checkBalance(
      period: march,
      day: Day(2027, 3, 10),
      inHand: 115000,
    );
    final today = Day(2027, 4, 2);
    final own = (await store.month(march, calendar)).summary(today);
    expect((own.untracked, own.left), (5000, 95000));
    final next = await store.month(april, calendar);
    expect(next.undecidedCarry(today), own.left);
  });

  test('Insights sees every month as its own screen does', () async {
    final january = calendar.before(february);
    await store.addFixed(
      period: february,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
    );
    await store.setSalary(60000, period: january, onlyThisMonth: false);
    for (final period in [january, february, march, april]) {
      await store.addEntry(
        amount: 700,
        day: period.start.addDays(3),
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await store.checkBalance(
        period: period,
        day: period.start.addDays(5),
        inHand: 50000,
      );
    }
    final today = Day(2027, 4, 20);
    final data = await store.watchInsights(april, calendar).first;
    expect(data.months, hasLength(6));
    expect(data.months.last.period, april);
    for (final seen in [data.before, ...data.months]) {
      final own = await store.month(seen.period, calendar);
      final (a, b) = (seen.summary(today), own.summary(today));
      expect(
        (a.left, a.needs, a.wants, a.savings, a.unsorted, a.byCategory.length),
        (b.left, b.needs, b.wants, b.savings, b.unsorted, b.byCategory.length),
        reason: seen.period.id,
      );
      expect(seen.needsSetup, own.needsSetup);
    }
    expect(data.oldest!.id.compareTo(january.id) <= 0, isTrue);
  });

  test('a paused look at the months catches up once', () async {
    var seen = 0;
    final looking = store.watchInsights(april, calendar).listen((_) => seen++);
    addTearDown(looking.cancel);
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 60));
    await settle();
    expect(seen, 1);
    looking.pause();
    for (var i = 0; i < 5; i++) {
      await store.addEntry(
        amount: 1,
        day: april.start,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await settle();
    }
    looking.resume();
    await settle();
    expect(seen, 2);
  });

  test('reminders are planned from what is saved and what will come', () async {
    final rent = await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 20000,
      categoryId: 'builtin-home',
      dueDay: 20,
      reminder: BillReminder.automatic,
    );
    const settings = ReminderSettings(isOn: true);
    final today = Day(2027, 4, 12);
    Future<List<String>> plan() async => [
      for (final r in (await store.watchReminders(today, calendar).first).plan(
        settings,
        today,
      ))
        '${r.day}'.substring(5) + (r.bills.isEmpty ? '' : ' ${r.bills.length}'),
    ];
    // This month, the next two, their set-up days and the last notice.
    expect(await plan(), [
      '04-19 1',
      '05-01',
      '05-19 1',
      '06-01',
      '06-19 1',
      '07-01',
    ]);
    await store.markPaid(rent);
    expect((await plan()).first, '05-01');
    // A bill that was removed is not expected either.
    await store.deleteFixed(rent);
    expect(await plan(), isEmpty);
  });

  test('years of checks and leftovers stay quick, and stay right', () async {
    // The app offers a check every week, and a leftover every month.
    var period = calendar.step(april, -30);
    await store.setSalary(60000, period: period, onlyThisMonth: false);
    final today = Day(2027, 4, 20);
    await db.transaction(() async {
      while (period.start <= april.start) {
        await store.startMonth(period: period, copy: const []);
        await store.setSalaryState(
          SalaryState.received,
          period: period,
          // The next salary comes after the check, which is the hard case.
          receivedAt: period.end.toDateTime().millisecondsSinceEpoch * 2,
        );
        for (var i = 0; i < 20; i++) {
          await store.addEntry(
            amount: 100 + i,
            day: period.start.addDays(i),
            calendar: calendar,
            categoryId: 'builtin-fun',
          );
        }
        final left = (await store.month(
          period,
          calendar,
        )).undecidedCarry(today);
        if (left != null) {
          await store.decideCarry(period, decidedOn: left, carryIn: left);
        }
        await store.checkBalance(
          period: period,
          day: period.start.addDays(9),
          inHand: 40000,
        );
        period = calendar.after(period);
      }
    });
    final watch = Stopwatch()..start();
    final data = await store.month(april, calendar);
    for (var i = 0; i < 20; i++) {
      data
        ..summary(today)
        ..undecidedCarry(today);
    }
    // Far below a second. Adding it all up twice per month took hours.
    expect(watch.elapsedMilliseconds, lessThan(2000));
    final before = await store.month(calendar.before(april), calendar);
    expect(data.previous!.summary(today).left, before.summary(today).left);
  });
}
