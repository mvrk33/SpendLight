import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/history_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/bill_habits.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final may = calendar.after(april);
final today = Day(2027, 4, 12);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
  });
  tearDown(() => db.close());

  Future<MonthData> month(Period period) => store.month(period, calendar);

  Future<String> spend(Day day, {int amount = 120000, int? recordedAt}) =>
      store.addEntry(
        amount: amount,
        day: day,
        calendar: calendar,
        categoryId: 'builtin-health',
        note: 'Gym',
        recordedAt: recordedAt,
      );

  Future<FixedMove?> move(String id) =>
      store.moveSpendingToFixed(id, name: 'Gym', dueDay: 5, calendar: calendar);

  Future<List<CopyRow>> rowsFor(Period to, {required Period from}) async =>
      CopyPlan.of(
        from: await store.copySources(from),
        to: to,
        calendar: calendar,
        existing: {for (final i in (await month(to)).fixed) i.seriesId},
      ).ready.toList();

  group('payments', () {
    Future<Map<String, List<BillPayment>>> payments(Period from, Period to) =>
        store.billPayments(from: from, to: to, calendar: calendar);

    /// The same bill in every month from [first] to April, paid each time.
    Future<String> yearsOfPower(Period first) async {
      await store.addFixed(
        period: first,
        calendar: calendar,
        name: 'Power',
        planned: 1000,
        categoryId: 'builtin-home',
      );
      for (var at = first; at.start < april.start; at = calendar.after(at)) {
        final next = calendar.after(at);
        await store.startMonth(
          period: next,
          copy: [
            for (final row in await rowsFor(next, from: at))
              (row: row, planned: row.source.planned),
          ],
        );
      }
      for (var at = first; at.start <= april.start; at = calendar.after(at)) {
        await store.markPaid(
          (await month(at)).fixed.single.id,
          actual: 1000 + at.start.month,
        );
      }
      return (await month(april)).fixed.single.seriesId;
    }

    test('are those of the last 13 months, newest first', () async {
      final series = await yearsOfPower(calendar.step(april, -15));
      final paid = (await payments(april, may))[series]!;
      expect(paid, hasLength(13));
      expect(paid.first.period, april);
      expect(paid.first.actual, 1004);
      expect(paid.last.period, calendar.step(may, -13));
      final row = (await rowsFor(may, from: april)).single;
      expect(
        betterAmount(row, paid: paid, to: may)!.reason,
        AmountReason.lastPaid,
      );
    });

    test('of an older month are left out', () async {
      await yearsOfPower(calendar.before(april));
      expect(await payments(calendar.before(april), may), isEmpty);
      expect(await payments(april, may), hasLength(1));
    });

    test('go by the bills that are still there', () async {
      final series = await yearsOfPower(calendar.step(april, -2));
      await store.deleteFixed((await month(april)).fixed.single.id);
      final march = calendar.before(april);
      // The list on the screen starts with the same month.
      expect((await month(may)).copySources.first, march);
      expect(await payments(april, may), isEmpty);
      final paid = (await payments(march, may))[series]!;
      expect(paid.map((p) => p.actual), [1003, 1002]);
    });

    test('that were ticked, open, skipped or from a goal', () async {
      final series = await yearsOfPower(calendar.step(april, -4));
      Future<String> itemOf(int ago) async =>
          (await month(calendar.step(april, -ago))).fixed.single.id;
      await store.markPaid(await itemOf(0));
      await store.markOpen(await itemOf(1));
      await store.markSkipped(await itemOf(2));
      await db.customStatement(
        'UPDATE fixed_items SET from_goal = 5 WHERE id = ?',
        [await itemOf(3)],
      );
      final paid = (await payments(april, may))[series]!;
      expect(paid.map((p) => p.actual), [null, 1012]);
    });
  });

  group('an expense that becomes a bill', () {
    /// All that must not change.
    Future<List<int>> totals() async {
      final MonthSummary summary = (await month(april)).summary(today);
      return [
        summary.left,
        summary.needs,
        summary.wants,
        summary.unsorted,
        summary.untracked,
        summary.balanceAdjustment,
      ];
    }

    setUp(() => store.setSalary(6000000, period: april, onlyThisMonth: false));

    test('takes nothing more from the month, and can be undone', () async {
      final id = await spend(Day(2027, 4, 6));
      final before = await totals();
      final moved = (await move(id))!;
      final data = await month(april);
      expect(data.entries, isEmpty);
      final bill = data.fixed.single;
      expect(bill.id, moved.itemId);
      expect(
        (bill.name, bill.planned, bill.actual, bill.status, bill.categoryId),
        ('Gym', 120000, 120000, FixedStatus.paid, 'builtin-health'),
      );
      expect(bill.dueDate, Day(2027, 4, 5));
      expect(await totals(), before);

      await store.undoMoveToFixed(moved);
      final after = await month(april);
      expect((after.fixed.length, after.entries.single.id), (0, id));
      expect(await totals(), before);
    });

    test('stays on its side of a balance check', () async {
      await store.setSalaryState(
        SalaryState.received,
        period: april,
        receivedAt: 1,
      );
      await store.checkBalance(period: april, day: today, inHand: 5000000);
      final at = (await month(april)).check!.checkedAt;
      for (final (day, recordedAt) in [
        (today, at - 5000),
        (today, at),
        (today, at + 5000),
        // Logged later for a day before, and earlier for a day after.
        (Day(2027, 4, 6), at + 5000),
        (Day(2027, 4, 14), at - 5000),
      ]) {
        final id = await spend(day, recordedAt: recordedAt);
        final before = await totals();
        final moved = (await move(id))!;
        expect(await totals(), before, reason: '$day ${recordedAt - at}');
        await store.undoMoveToFixed(moved);
        expect(await totals(), before);
        await store.deleteEntry(id);
      }
    });

    test('is checked again first', () async {
      final id = await spend(Day(2027, 4, 5));
      final both = await Future.wait([move(id), move(id)]);
      expect(both.nonNulls, hasLength(1));
      expect((await month(april)).fixed, hasLength(1));

      final refunded = await spend(Day(2027, 4, 5));
      await store.saveMoneyBack(
        expenseId: refunded,
        amount: 5,
        day: today,
        calendar: calendar,
      );
      expect(await move(refunded), isNull);
      expect((await month(april)).entries, hasLength(2));
    });

    test('gets the date it was paid for in a longer month', () async {
      final changed = calendar.changedTo(const StartDay(28), today);
      await store.changeStartDay(
        const StartDay(28),
        calendar: calendar,
        today: today,
      );
      final id = await store.addEntry(
        amount: 120000,
        day: Day(2027, 5, 6),
        calendar: changed,
        categoryId: 'builtin-health',
        note: 'Gym',
      );
      await store.moveSpendingToFixed(
        id,
        name: 'Gym',
        dueDay: 5,
        calendar: changed,
      );
      final data = await store.month(changed.containing(today), changed);
      expect(data.fixed.single.dueDate, Day(2027, 5, 5));
    });

    test('is not found with removed rows or money back', () async {
      final history = HistoryStore(db);
      Future<int> found() async => monthlyExpenses(
        await history.load(),
        last: april,
        calendar: calendar,
        salary: 6000000,
        offered: const {'builtin-health'},
        bills: const [],
      ).length;
      final ids = [
        for (var month = 2; month <= 4; month++)
          await spend(Day(2027, month, 5)),
      ];
      expect(await found(), 1);
      final second = await spend(Day(2027, 3, 9));
      expect(await found(), 0);
      await store.deleteEntry(second);
      expect(await found(), 1);

      final back = await store.saveMoneyBack(
        expenseId: ids[1],
        amount: 5,
        day: today,
        calendar: calendar,
      );
      expect(await found(), 0);
      await store.deleteEntry(back);
      expect(await found(), 1);

      final moved = (await move(ids.last))!;
      expect(await found(), 0);
      await store.undoMoveToFixed(moved);
      expect(await found(), 1);
    });

    test('is in the list of the next month once', () async {
      for (var month = 2; month <= 4; month++) {
        await spend(Day(2027, month, 5));
      }
      Future<List<MonthlyExpense>> found(List<KnownBill> bills) async =>
          monthlyExpenses(
            await HistoryStore(db).load(),
            last: april,
            calendar: calendar,
            salary: 6000000,
            offered: const {'builtin-health'},
            bills: bills,
          );
      final gym = (await found(const [])).single;
      await store.moveSpendingToFixed(
        gym.latest.id,
        name: gym.label,
        dueDay: gym.dueDay,
        calendar: calendar,
      );
      final rows = await rowsFor(may, from: april);
      expect(rows.single.source.name, 'Gym');
      expect(rows.single.dueDates, [Day(2027, 5, 5)]);
      expect(await found(const []), isEmpty);
    });
  });

  group('a new bill in the list of a new month', () {
    final gym = NewBill(
      may,
      calendar: calendar,
      name: 'Gym',
      categoryId: 'builtin-health',
      planned: 120000,
      dueDay: 5,
    );

    test('counts as it was shown before, and is undone with it', () async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Rent',
        planned: 800000,
        categoryId: 'builtin-home',
      );
      final rows = await rowsFor(may, from: april);
      final empty = await month(may);
      final shown = empty.summary(
        today,
        adding: [
          for (final row in rows)
            FixedItem(id: 'r', name: 'Rent', planned: row.source.planned),
          for (final _ in gym.dueDates)
            FixedItem(id: 'g', name: gym.name, planned: gym.planned),
        ],
      );
      final start = await store.startMonth(
        period: may,
        copy: [for (final row in rows) (row: row, planned: 800000)],
        newBills: [gym],
      );
      expect(start.added, 2);
      final data = await month(may);
      expect(data.summary(today).left, shown.left);
      final saved = data.fixed.firstWhere((i) => i.name == 'Gym');
      expect(
        (saved.status, saved.dueDate, (await store.seriesOf(saved)).dueDay),
        (FixedStatus.open, Day(2027, 5, 5), 5),
      );

      await store.undoStart(start);
      expect((await month(may)).fixed, isEmpty);
    });

    test('is not added beside a copied one of the same name', () async {
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'gym ',
        planned: 100000,
        categoryId: 'builtin-home',
      );
      final start = await store.startMonth(
        period: may,
        copy: [
          for (final row in await rowsFor(may, from: april))
            (row: row, planned: 100000),
        ],
        newBills: [gym, gym],
      );
      expect(start.added, 1);
      expect((await month(may)).fixed.single.planned, 100000);
    });

    test('comes back after Undo, and stays when it was paid', () async {
      Future<MonthStart> start() =>
          store.startMonth(period: may, copy: const [], newBills: [gym]);
      await store.undoStart(await start());
      final again = await start();
      expect(again.added, 1);
      // Not in the same millisecond, or it would look untouched.
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await store.markPaid((await month(may)).fixed.single.id);
      await store.undoStart(again);
      expect((await month(may)).fixed, hasLength(1));
    });

    test('that was typed is added as it is, beside one of that name', () async {
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Gym',
        planned: 100000,
        categoryId: 'builtin-health',
      );
      final typed = NewBill(
        may,
        calendar: calendar,
        name: 'Gym',
        categoryId: 'builtin-health',
        planned: 90000,
        dueDay: 12,
        lastDay: Day(2027, 8, 31),
        reminder: BillReminder.automatic,
        isTyped: true,
      );
      final start = await store.startMonth(
        period: may,
        copy: [
          for (final row in await rowsFor(may, from: april))
            (row: row, planned: 100000),
        ],
        newBills: [typed, gym],
      );
      expect(start.added, 2);
      final saved = (await month(may)).fixed
          .singleWhere((item) => item.planned == 90000);
      final series = await store.seriesOf(saved);
      expect(
        (saved.dueDate, series.lastDay, series.reminder),
        (Day(2027, 5, 12), Day(2027, 8, 31), BillReminder.automatic),
      );
    });

    test('is not added again by a second tap', () async {
      await Future.wait([
        store.startMonth(period: may, copy: const [], newBills: [gym]),
        store.startMonth(period: may, copy: const [], newBills: [gym]),
      ]);
      expect((await month(may)).fixed, hasLength(1));
    });
  });
}
