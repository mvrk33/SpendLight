import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/month_rules.dart';

final calendar = MonthCalendar(const StartDay(1));
final today = Day(2027, 4, 12);
final april = calendar.containing(today);
final may = calendar.after(april);

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late LoanStore loans;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    ledger = LedgerStore(db);
    loans = LoanStore(db);
    await ledger.setSalary(6000000, period: april, onlyThisMonth: false);
  });
  tearDown(() => db.close());

  Future<String> bill({
    String name = 'Car loan',
    int planned = 700000,
    int? dueDay = 15,
    Period? period,
    Day? lastDay,
    String category = 'builtin-loans',
  }) => ledger.addFixed(
    period: period ?? april,
    calendar: calendar,
    name: name,
    planned: planned,
    categoryId: category,
    dueDay: dueDay,
    lastDay: lastDay,
  );
  Future<String> seriesOf(String item) async =>
      (await ledger.fixedItem(item))!.seriesId;

  /// ₹3,00,000 at 12 %, so 1 % a month, with an EMI of ₹7,000.
  Future<String> add({String? series, NewLoanBill? newBill, Day? asOf}) =>
      loans.add(
        name: 'Car loan',
        figure: 30000000,
        asOf: asOf ?? today,
        rate: 1200,
        payment: 700000,
        seriesId: series,
        newBill: newBill,
      );
  Future<LoanView> view(String id) async => (await loans.one(id))!;
  Future<int> owed(String id) async => (await view(id)).balance;
  Future<MonthSummary> month([Period? period]) async =>
      (await ledger.month(period ?? april, calendar)).summary(today);
  Future<String> extra(String loan, int amount, {Day? day}) => loans.payExtra(
    loan,
    amount: amount,
    day: day ?? today,
    calendar: calendar,
  );
  Future<void> copyToMay() async => ledger.startMonth(
    period: may,
    copy: [
      for (final row in CopyPlan.of(
        from: await ledger.copySources(april),
        to: may,
        calendar: calendar,
        existing: const {},
      ).ready)
        (row: row, planned: row.source.planned),
    ],
  );

  group('what is still owed', () {
    late String item;
    late String loan;

    setUp(() async {
      item = await bill();
      loan = await add(series: await seriesOf(item));
    });

    test('goes down by the principal of a paid EMI, and back up', () async {
      expect(await owed(loan), 30000000);
      await ledger.markPaid(item);
      // ₹3,000 of the ₹7,000 is interest.
      expect(await owed(loan), 29600000);
      expect((await view(loan)).lastPaid, Day(2027, 4, 15));
      expect((await view(loan)).nextPayment(today), Day(2027, 5, 15));

      await ledger.markPaid(item, actual: 800000);
      expect(await owed(loan), 29500000);
      await ledger.markOpen(item);
      expect(await owed(loan), 30000000);
      expect((await view(loan)).nextPayment(today), Day(2027, 4, 15));
      await ledger.markSkipped(item);
      expect(await owed(loan), 30000000);
      await ledger.markPaid(item);
      await ledger.deleteFixed(item);
      expect(await owed(loan), 30000000);
      await ledger.restoreFixed(item);
      expect(await owed(loan), 29600000);
    });

    test('follows the bill into the next months', () async {
      await ledger.markPaid(item);
      await copyToMay();
      final next = (await ledger.month(may, calendar)).fixed.single;
      await ledger.markPaid(next.id);
      expect(await owed(loan), 29600000 - (700000 - 296000));
      // An older one that is corrected changes the interest of the later one.
      await ledger.markPaid(item, actual: 5700000);
      expect(await owed(loan), 24600000 - (700000 - 246000));
      expect((await view(loan)).bill!.itemId, next.id);
    });

    test('has every EMI in it that was due before its day', () async {
      final early = await add(
        series: await seriesOf(await bill(name: 'Old', dueDay: 5)),
      );
      // The bank took it on the 5th. It is only ticked now.
      final items = (await ledger.month(april, calendar)).fixed;
      await ledger.markPaid(items.firstWhere((i) => i.name == 'Old').id);
      expect(await owed(early), 30000000);
      expect((await view(early)).nextPayment(today), Day(2027, 5, 5));
    });

    test('goes down by all of an extra payment', () async {
      final id = await extra(loan, 1000000);
      expect(await owed(loan), 29000000);
      await ledger.markPaid(item);
      expect(await owed(loan), 28590000);
      // It is an expense like any other, and changes with it.
      await ledger.updateEntry(
        id,
        amount: 2000000,
        day: today,
        calendar: calendar,
        categoryId: 'builtin-loans',
        note: 'Bonus',
      );
      expect(await owed(loan), 28000000 - (700000 - 280000));
      final removed = await ledger.deleteEntry(id);
      expect(await owed(loan), 29600000);
      await ledger.restoreEntries(removed);
      expect(await owed(loan), 27580000);
    });

    test('goes up again by what the bank gave back', () async {
      final id = await extra(loan, 1000000);
      final back = await ledger.saveMoneyBack(
        expenseId: id,
        amount: 400000,
        day: today,
        calendar: calendar,
      );
      expect(await owed(loan), 29400000);
      await ledger.deleteEntry(back);
      expect(await owed(loan), 29000000);
    });
  });

  group('the month', () {
    test('counts an EMI and an extra payment once', () async {
      final item = await bill();
      final before = await month();
      expect(before.left, 5300000);
      final loan = await add(series: await seriesOf(item));
      expect((await month()).left, 5300000);
      await ledger.markPaid(item);
      expect((await month()).left, 5300000);
      await extra(loan, 1000000);
      final after = await month();
      expect(
        (after.left, after.everyday, after.fixed),
        (4300000, 1000000, 700000),
      );
      final entry = (await ledger.month(april, calendar)).entries.single;
      expect(
        (entry.categoryId, entry.loanId, entry.note, entry.kind),
        ('builtin-loans', loan, 'Car loan', EntryKind.expense),
      );
      await loans.correct(loan, figure: 1000, asOf: today);
      await loans.close(loan, period: april);
      expect((await month()).left, 4300000);
    });

    test('keeps the bill and the expenses of a loan that is removed', () async {
      final item = await bill();
      final loan = await add(series: await seriesOf(item));
      await extra(loan, 1000000);
      await loans.remove(loan);
      expect(await loans.all(), isEmpty);
      expect((await month()).left, 4300000);
      expect((await ledger.month(april, calendar)).fixed, hasLength(1));
      expect((await ledger.month(april, calendar)).entries, hasLength(1));
      await loans.restore(loan);
      expect(await owed(loan), 29000000);
      expect((await view(loan)).bill!.name, 'Car loan');
    });
  });

  group('the bill', () {
    test('is made with the loan, once', () async {
      final loan = await add(
        newBill: (period: april, calendar: calendar, dueDay: 10),
      );
      final item = (await ledger.month(april, calendar)).fixed.single;
      expect(
        (item.name, item.planned, item.categoryId, item.dueDate),
        ('Car loan', 700000, 'builtin-loans', Day(2027, 4, 10)),
      );
      final bill = (await view(loan)).bill!;
      expect(
        (bill.seriesId, bill.dueDay, bill.lastDay),
        (item.seriesId, 10, null),
      );
    });

    test('pays one loan only, and has to be monthly', () async {
      final series = await seriesOf(await bill());
      final loan = await add(series: series);
      await expectLater(
        add(series: series),
        throwsA(isA<BillNotFreeException>()),
      );
      expect(await loans.all(), hasLength(1));
      // Its own bill is no other one.
      await loans.update(
        loan,
        name: 'Car',
        figure: 30000000,
        asOf: today,
        rate: 1200,
        payment: 700000,
        original: 50000000,
        seriesId: series,
      );
      expect((await view(loan)).loan.original, 50000000);

      final yearly = await seriesOf(await bill(name: 'Insurance'));
      await db.customStatement(
        "UPDATE fixed_series SET every = 3, first_due = '2027-04-15' "
        'WHERE id = ?',
        [yearly],
      );
      await expectLater(
        add(series: yearly),
        throwsA(isA<BillNotFreeException>()),
      );
      expect([
        for (final bill in await loans.freeBills(since: april, today: today))
          bill.name,
      ], isEmpty);
    });

    test('is offered while it is still paid, loans first', () async {
      await bill(name: 'Ant', category: 'builtin-home');
      await bill(name: 'Over', lastDay: Day(2027, 4, 11));
      await bill(
        name: 'Long ago',
        period: calendar.containing(Day(2026, 11, 1)),
      );
      await bill(name: 'Bike');
      Future<List<String>> free([String? loan]) async => [
        for (final bill in await loans.freeBills(
          since: calendar.step(april, -2),
          today: today,
          loanId: loan,
        ))
          bill.name,
      ];
      expect(await free(), ['Bike', 'Ant']);
      final old = (await ledger.month(
        calendar.containing(Day(2026, 11, 1)),
        calendar,
      )).fixed.single;
      // The bill of a loan is always there, or changing the loan would lose it.
      final loan = await add(series: old.seriesId);
      expect(await free(), ['Bike', 'Ant']);
      expect(await free(loan), ['Bike', 'Long ago', 'Ant']);
    });

    test('should end with the loan, once somebody agrees', () async {
      final series = await seriesOf(await bill());
      final loan = await add(series: series);
      Future<Day?> suggested() async {
        final it = await view(loan);
        return it.billEnd(it.schedule(today), calendar);
      }

      // 57 EMIs from April 2027.
      expect((await view(loan)).schedule(today).months, hasLength(57));
      expect(await suggested(), Day(2031, 12, 31));
      expect(await loans.setBillEnd(series, Day(2031, 12, 31)), null);
      expect(await suggested(), null);
      // Another day of the same month says the same.
      await loans.setBillEnd(series, Day(2031, 12, 15));
      expect(await suggested(), null);
      await extra(loan, 10000000);
      expect(await suggested(), Day(2030, 1, 31));
      expect(
        (await ledger.copySources(april)).single.lastDay,
        Day(2031, 12, 15),
      );
      // Rounding leaves a little after the last EMI. That is no bill more.
      await loans.setBillEnd(series, april.lastDay);
      await loans.correct(loan, figure: 14700, asOf: Day(2027, 4, 15));
      expect(await suggested(), null);
    });
  });

  group('the figure of the bank', () {
    test('takes the place of what was counted, and can be undone', () async {
      final item = await bill(dueDay: 5);
      final loan = await add(
        series: await seriesOf(item),
        asOf: Day(2027, 4, 1),
      );
      await ledger.markPaid(item);
      expect(await owed(loan), 29600000);
      final before = await loans.correct(loan, figure: 29512345, asOf: today);
      expect(await owed(loan), 29512345);
      expect((await view(loan)).steps, isEmpty);
      await loans.undoCorrect(before);
      expect(await owed(loan), 29600000);
    });

    test(
      'has the extra payments of that day in it, but no later ones',
      () async {
        final loan = await add();
        await extra(loan, 1000000);
        await loans.correct(loan, figure: 28900000, asOf: today);
        expect(await owed(loan), 28900000);
        expect((await view(loan)).figure, 28900000);
        // Noted right after the balance, on the same day.
        await extra(loan, 500000);
        expect(await owed(loan), 28400000);
        expect((await view(loan)).figure, 28400000);
        // Saving the loan again as it stands changes nothing.
        await loans.update(
          loan,
          name: 'Car loan',
          figure: 28400000,
          asOf: today,
          rate: 1200,
          payment: 700000,
          original: null,
        );
        expect(await owed(loan), 28400000);
        await expectLater(
          extra(loan, 100, day: today.addDays(-1)),
          throwsArgumentError,
        );
        expect((await ledger.month(april, calendar)).entries, hasLength(2));
      },
    );
  });

  group('a loan that is paid off', () {
    test('has nothing to do with what its bill pays next', () async {
      final item = await bill(dueDay: 5);
      final series = await seriesOf(item);
      final first = await add(series: series, asOf: Day(2027, 4, 1));
      int at(Day day) =>
          DateTime(day.year, day.month, day.day, 12).millisecondsSinceEpoch;
      await ledger.markPaid(item, paidAt: at(Day(2027, 4, 5)));
      await copyToMay();
      await loans.close(first, period: april);
      await (db.update(db.loans)..where((l) => l.id.equals(first))).write(
        LoansCompanion(closedAt: Value(at(today))),
      );
      final second = await add(series: series);
      final next = (await ledger.month(may, calendar)).fixed.single;
      await ledger.markPaid(next.id, paidAt: at(Day(2027, 5, 5)));
      expect((await view(first)).steps, hasLength(1));
      expect((await view(first)).balance, 29600000);
      expect((await view(second)).steps.single.payment.id, next.id);
      // An EMI from before that is ticked late still counts.
      await ledger.markPaid(item, paidAt: at(Day(2027, 5, 5)));
      expect((await view(first)).steps, hasLength(1));
    });

    test('ends its bill, which can be undone', () async {
      final item = await bill();
      final series = await seriesOf(item);
      final loan = await add(series: series);
      final closed = await loans.close(loan, period: april);
      expect((await view(loan)).isClosed, isTrue);
      expect(
        (await ledger.copySources(april)).single.lastDay,
        Day(2027, 4, 30),
      );
      await copyToMay();
      expect((await ledger.month(may, calendar)).fixed, isEmpty);
      await expectLater(extra(loan, 100), throwsStateError);
      await loans.undoClose(closed);
      expect((await view(loan)).isClosed, isFalse);
      expect((await ledger.copySources(april)).single.lastDay, null);
    });

    test('ends the bill before a month that has none of it yet', () async {
      final item = await bill();
      final loan = await add(series: await seriesOf(item));
      await loans.close(loan, period: may);
      expect(
        (await ledger.copySources(april)).single.lastDay,
        Day(2027, 4, 30),
      );
    });

    test('gives its bill free, and takes it back only when it can', () async {
      final series = await seriesOf(await bill());
      final first = await add(series: series);
      await loans.close(first, period: april);
      final second = await add(series: series);
      await loans.reopen(first);
      expect((await view(first)).bill, null);
      expect((await view(second)).bill!.seriesId, series);
      await loans.remove(second);
      final third = await add(series: series);
      await loans.restore(second);
      expect((await view(second)).bill, null);
      expect((await view(third)).bill!.seriesId, series);
    });
  });

  test('a page hears of every change that matters', () async {
    final item = await bill();
    final loan = await add(series: await seriesOf(item));
    final seen = <int>[];
    final listening = loans.watch().listen(
      (all) => seen.add(all.single.balance),
    );
    Future<void> rest() =>
        Future<void>.delayed(const Duration(milliseconds: 50));
    await rest();
    await ledger.markPaid(item);
    await rest();
    await extra(loan, 1000000);
    await rest();
    await listening.cancel();
    expect(seen.toSet(), {30000000, 29600000, 28590000});
  });
}
