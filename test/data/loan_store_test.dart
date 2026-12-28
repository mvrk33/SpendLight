import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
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

    test('is little only when an EMI left it', () async {
      await loans.correct(loan, figure: 710000, asOf: today);
      expect((await view(loan)).isLittleLeft, isFalse);
      await ledger.markPaid(item);
      // ₹71 of interest came to it.
      expect(await owed(loan), 17100);
      expect((await view(loan)).isLittleLeft, isTrue);
      final it = await view(loan);
      expect(it.billEnd(it.schedule(today), calendar), isNull);
      await ledger.markOpen(item);

      // Somebody who pays most of it at once still owes the rest.
      await extra(loan, 700000);
      expect(await owed(loan), 10000);
      expect((await view(loan)).isLittleLeft, isFalse);
      await loans.correct(loan, figure: 750000, asOf: today);
      await ledger.markPaid(item);
      expect(await owed(loan), 57500);
      expect((await view(loan)).isLittleLeft, isFalse);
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

    test('typed anew each month is offered once, as the latest', () async {
      for (final offset in [-2, -1]) {
        await bill(name: 'Car loan', period: calendar.step(april, offset));
      }
      final latest = await seriesOf(await bill(name: 'Car loan'));
      Future<List<String>> free() async => [
        for (final bill in await loans.freeBills(
          since: calendar.step(april, -2),
          today: today,
        ))
          bill.seriesId,
      ];
      expect(await free(), [latest]);
      // Two of them side by side are really two.
      final second = await seriesOf(await bill(name: 'Car loan'));
      expect(await free(), unorderedEquals([latest, second]));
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
      await ledger.setBillEnd(
        series,
        Day(2031, 12, 31),
        calendar: calendar,
        today: today,
      );
      expect(await suggested(), null);
      // Another day of the same month says the same.
      await ledger.setBillEnd(
        series,
        Day(2031, 12, 15),
        calendar: calendar,
        today: today,
      );
      expect(await suggested(), null);
      await extra(loan, 10000000);
      expect(await suggested(), Day(2030, 1, 31));
      expect(
        (await ledger.copySources(april)).single.lastDay,
        Day(2031, 12, 15),
      );
      // Rounding leaves a little after the last EMI. That is no bill more.
      await ledger.setBillEnd(
        series,
        april.lastDay,
        calendar: calendar,
        today: today,
      );
      await loans.correct(loan, figure: 14700, asOf: Day(2027, 4, 15));
      expect(await suggested(), null);
    });
  });

  test('money for it never goes to a category that was deleted', () async {
    final categories = CategoryStore(db);
    await categories.delete('builtin-loans', moveTo: 'builtin-home');
    final loan = await add(
      newBill: (period: april, calendar: calendar, dueDay: 20),
    );
    await extra(loan, 1000);
    final data = await ledger.month(april, calendar);
    expect(data.fixed.single.categoryId, 'builtin-other');
    expect(data.entries.single.categoryId, 'builtin-other');

    await categories.delete('builtin-other', moveTo: 'builtin-home');
    final id = await extra(loan, 1000);
    expect(
      (await ledger.entry(id))!.categoryId,
      (await categories.offered()).first.id,
    );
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
        expect((await view(loan)).steps, isEmpty);
        // Noted right after the balance, on the same day.
        await extra(loan, 500000);
        expect(await owed(loan), 28400000);
        expect((await view(loan)).loan.balance, 28900000);
        // Another name with the balance as it stands changes nothing.
        await loans.update(
          loan,
          name: 'Car',
          figure: 28900000,
          asOf: today,
          rate: 1200,
          payment: 700000,
          original: null,
        );
        expect(await owed(loan), 28400000);
        expect((await view(loan)).steps, hasLength(1));
        await expectLater(
          extra(loan, 100, day: today.addDays(-1)),
          throwsArgumentError,
        );
        expect((await ledger.month(april, calendar)).entries, hasLength(2));
      },
    );
  });

  group('an extra payment on the day of the balance', () {
    Future<void> change(String id, int amount, Day day) => ledger.updateEntry(
      id,
      amount: amount,
      day: day,
      calendar: calendar,
      categoryId: 'builtin-loans',
      note: '',
    );

    test('noted before it changes nothing, whatever happens to it', () async {
      final loan = await add(asOf: Day(2027, 4, 1));
      final before = await extra(loan, 1000000);
      final undo = await loans.correct(loan, figure: 28900000, asOf: today);
      await change(before, 300000, today);
      expect(await owed(loan), 28900000);
      await change(before, 300000, today.addDays(-3));
      expect(await owed(loan), 28900000);
      final removed = await ledger.deleteEntry(before);
      expect(await owed(loan), 28900000);
      await ledger.restoreEntries(removed);
      expect(await owed(loan), 28900000);
      // Undo brings back the older balance, which knew nothing of it.
      await loans.undoCorrect(undo);
      expect(await owed(loan), 29700000);
    });

    test('noted after it always counts', () async {
      final loan = await add();
      final after = await extra(loan, 1000000);
      expect(await owed(loan), 29000000);
      await change(after, 400000, today);
      expect(await owed(loan), 29600000);
      await ledger.deleteEntry(after);
      expect(await owed(loan), 30000000);
      // And another one beside one that was there before the balance.
      await extra(loan, 200000);
      await loans.correct(loan, figure: 29500000, asOf: today);
      await extra(loan, 500000);
      expect(await owed(loan), 29000000);
    });

    test('counts also when it was paid before a check of that day', () async {
      final loan = await add();
      final first = await extra(loan, 100000);
      await loans.correct(loan, figure: 29000000, asOf: today);
      // "Before the check" gives it the moment of that check.
      final check = (await view(loan)).loan.balanceAt - 60000;
      await loans.payExtra(
        loan,
        amount: 500000,
        day: today,
        calendar: calendar,
        recordedAt: check,
      );
      expect(await owed(loan), 28500000);
      expect((await ledger.month(april, calendar)).entries.map((e) => e.id), [
        first,
        isNot(first),
      ]);
    });

    test('is in the balance also when the clock was ahead', () async {
      final loan = await add(asOf: Day(2027, 4, 1));
      await loans.payExtra(
        loan,
        amount: 500000,
        day: today,
        calendar: calendar,
        recordedAt: DateTime(2100).millisecondsSinceEpoch,
      );
      await loans.correct(loan, figure: 29000000, asOf: today);
      expect(await owed(loan), 29000000);
      await extra(loan, 1000000);
      expect(await owed(loan), 28000000);
    });
  });

  group('the rhythm of its bill', () {
    Future<void> repeat(String item, BillRhythm rhythm) async =>
        ledger.updateFixed(
          (await ledger.fixedItem(item))!,
          calendar: calendar,
          today: today,
          name: 'Car loan',
          planned: 700000,
          categoryId: 'builtin-loans',
          dueDay: 15,
          lastDay: null,
          rhythm: rhythm,
        );
    BillRhythm every(BillRepeat unit, int every) =>
        BillRhythm(unit, every, Day(2027, 4, 15), dueDay: 15);

    test('stays monthly as long as the loan is there', () async {
      final item = await bill();
      final loan = await add(series: await seriesOf(item));
      for (final other in [
        every(BillRepeat.week, 1),
        every(BillRepeat.month, 3),
      ]) {
        await expectLater(
          repeat(item, other),
          throwsA(isA<BillPaysLoanException>()),
        );
      }
      expect((await ledger.month(april, calendar)).fixed, hasLength(1));
      // Another day of the month is still the same EMI.
      await repeat(item, const BillRhythm.monthly(20));
      expect((await view(loan)).dueDay, 20);
      await loans.remove(loan);
      await repeat(item, every(BillRepeat.week, 1));
      expect((await ledger.month(april, calendar)).fixed, hasLength(3));
      // It can no longer be the bill of that loan.
      await loans.restore(loan);
      expect((await view(loan)).bill, null);
    });

    test('may begin next month, with what it costs then', () async {
      final item = await ledger.addFixed(
        period: april,
        calendar: calendar,
        name: 'Car loan',
        planned: 700000,
        categoryId: 'builtin-loans',
        rhythm: BillRhythm(BillRepeat.month, 1, Day(2027, 5, 3), dueDay: 3),
      );
      final series = await seriesOf(item);
      expect(
        [
          for (final bill in await loans.freeBills(since: april, today: today))
            (bill.name, bill.itemId),
        ],
        [('Car loan', null)],
      );
      final loan = await add(series: series);
      expect((await view(loan)).bill!.itemId, null);
      expect((await view(loan)).nextPayment(today), Day(2027, 5, 3));
      // Nothing is due in April, so that is no reason to end it later.
      await loans.close(loan, period: april);
      expect(
        (await ledger.seriesOf((await ledger.fixedItem(item))!)).lastDay,
        april.start.addDays(-1),
      );
    });

    test('may change once the loan is paid off', () async {
      final item = await bill();
      final loan = await add(series: await seriesOf(item));
      await loans.close(loan, period: april);
      await repeat(item, every(BillRepeat.month, 3));
      await loans.reopen(loan);
      expect((await view(loan)).bill, null);
    });
  });

  test('an EMI that is kept as spending is no part of the loan', () async {
    final item = await bill();
    final loan = await add(series: await seriesOf(item));
    await ledger.markPaid(item);
    expect(await owed(loan), 29600000);
    await ledger.moveFixedToSpending((await ledger.fixedItem(item))!, today);
    expect(await owed(loan), 30000000);
    expect((await month()).left, 5300000);
  });

  test('an extra payment never becomes a bill', () async {
    final loan = await add();
    final id = await extra(loan, 1000000);
    expect(
      await ledger.moveSpendingToFixed(
        id,
        name: 'Car loan',
        dueDay: 12,
        calendar: calendar,
      ),
      null,
    );
    expect(await owed(loan), 29000000);
  });

  test('an EMI that is in the balance is paid in a new bill', () async {
    Future<FixedItemRow> made(int dueDay, {Day? asOf}) async {
      final loan = await add(
        asOf: asOf,
        newBill: (period: april, calendar: calendar, dueDay: dueDay),
      );
      expect(await owed(loan), 30000000);
      final id = (await view(loan)).bill!.itemId!;
      return (await ledger.fixedItem(id))!;
    }

    final paid = await made(5);
    expect(paid.status, FixedStatus.paid);
    expect(
      Day.of(DateTime.fromMillisecondsSinceEpoch(paid.paidAt!)),
      Day(2027, 4, 5),
    );
    expect((await made(12)).status, FixedStatus.paid);
    expect((await made(13)).status, FixedStatus.open);
    // Its balance is from before, so this one still lowers it.
    expect((await made(5, asOf: Day(2027, 4, 4))).status, FixedStatus.open);
    final summary = await month();
    expect((summary.fixedPaid, summary.fixedOpen), (1400000, 1400000));
  });

  group('an EMI in the balance, on the day of a balance check', () {
    /// What the month has left once the salary is there, the bank has taken the
    /// EMI, and both are written down.
    Future<({int left, int missing})> after({
      required Day day,
      required int checkedAt,
      int? recordedAt,
    }) async {
      await ledger.setSalaryState(
        SalaryState.received,
        period: april,
        receivedAt: 1,
      );
      await db
          .into(db.balanceChecks)
          .insert(
            BalanceChecksCompanion.insert(
              id: 'check',
              monthId: april.id,
              day: day,
              checkedAt: checkedAt,
              inHand: 5300000,
            ),
          );
      await loans.add(
        name: 'Car loan',
        figure: 30000000,
        asOf: today,
        rate: 1200,
        payment: 700000,
        newBill: (period: april, calendar: calendar, dueDay: day.day),
        recordedAt: recordedAt,
      );
      final summary = await month();
      return (left: summary.left, missing: summary.untracked);
    }

    int at(Day day, int hour) =>
        DateTime(day.year, day.month, day.day, hour).millisecondsSinceEpoch;

    for (final day in [today, Day(2027, 4, 5)]) {
      for (final hour in [9, 15]) {
        test('was part of what was missing on $day at $hour', () async {
          expect(
            await after(
              day: day,
              checkedAt: at(day, hour),
              recordedAt: at(day, hour),
            ),
            (left: 5300000, missing: 0),
          );
        });

        test('or came after the check on $day at $hour', () async {
          expect(
            await after(
              day: day,
              checkedAt: at(day, hour),
              recordedAt: at(day, hour) + 1,
            ),
            (left: 4600000, missing: 700000),
          );
        });
      }
    }

    test('is never paid later than it was entered', () async {
      final now = at(today, 8);
      expect(
        await ledger.paidAtOn(today, monthId: april.id, recordedAt: now),
        now,
      );
    });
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
      final next = (await ledger.month(may, calendar)).fixed.single;
      await loans.close(first, period: april);
      await (db.update(db.loans)..where((l) => l.id.equals(first))).write(
        LoansCompanion(closedAt: Value(at(today))),
      );
      final second = await add(series: series);
      // The bill goes on after all.
      await ledger.restoreFixed(next.id);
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

    test('takes EMIs away that a later month has already', () async {
      for (final dueDay in [15, null]) {
        final series = await seriesOf(await bill(dueDay: dueDay));
        final loan = await add(series: series);
        await copyToMay();
        Future<List<String>> inMonth(Period period) async => [
          for (final item in (await ledger.month(period, calendar)).fixed)
            if (item.seriesId == series) item.seriesId,
        ];
        expect(await inMonth(may), hasLength(1));
        final left = (await month(may)).left;
        final closed = await loans.close(loan, period: april);
        expect(await inMonth(may), isEmpty);
        expect((await month(may)).left, left + 700000);
        // That of this month is only over once it is paid.
        expect(await inMonth(april), hasLength(1));
        await loans.undoClose(closed);
        expect(await inMonth(may), hasLength(1));
        // The same when only the end of the bill is set.
        final end = await ledger.setBillEnd(
          series,
          april.lastDay,
          calendar: calendar,
          today: today,
        );
        expect(await inMonth(may), isEmpty);
        await ledger.undoEndBill(end);
        expect(await inMonth(may), hasLength(1));
        expect((await view(loan)).bill!.lastDay, null);
        await loans.close(loan, period: april);
      }
    });

    test('gets its EMIs back when it goes on after all', () async {
      final item = await bill();
      final series = await seriesOf(item);
      final loan = await add(series: series);
      await bill(name: 'Rent');
      Future<void> start(Period period, Period from) async {
        final plan = CopyPlan.of(
          from: await ledger.copySources(from),
          to: period,
          calendar: calendar,
          existing: const {},
        );
        await ledger.startMonth(
          period: period,
          copy: [
            for (final row in plan.ready)
              (row: row, planned: row.source.planned),
          ],
        );
      }

      Future<List<int>> inMonth(Period period) async => [
        for (final i in (await ledger.month(period, calendar)).fixed)
          if (i.seriesId == series) i.planned,
      ];
      Future<BillEnd> goOn({Day? on}) => ledger.setBillEnd(
        series,
        Day(2031, 12, 31),
        calendar: calendar,
        today: on ?? today,
      );

      // May was set up before the end, with an EMI of its own.
      await start(may, april);
      final inMay = (await ledger.month(
        may,
        calendar,
      )).fixed.firstWhere((i) => i.seriesId == series);
      await ledger.updateFixed(
        inMay,
        calendar: calendar,
        today: today,
        name: inMay.name,
        planned: 800000,
        categoryId: inMay.categoryId,
        dueDay: 15,
        lastDay: null,
      );
      await loans.close(loan, period: april);
      expect(await inMonth(may), isEmpty);
      // June only after it.
      final june = calendar.after(may);
      await start(june, may);
      expect(await inMonth(june), isEmpty);
      await loans.reopen(loan);

      final end = await goOn();
      expect(await inMonth(april), [700000]);
      expect(await inMonth(may), [800000]);
      expect(await inMonth(june), [800000]);
      await ledger.undoEndBill(end);
      expect(await inMonth(april), [700000]);
      expect(await inMonth(may), isEmpty);
      expect(await inMonth(june), isEmpty);
      expect((await ledger.copySources(april)).first.lastDay, april.lastDay);

      // What was paid meanwhile stays, and nothing comes twice.
      final again = await goOn();
      final paid = (await ledger.month(
        may,
        calendar,
      )).fixed.firstWhere((i) => i.seriesId == series);
      await ledger.markPaid(paid.id);
      await ledger.undoEndBill(again);
      expect(await inMonth(may), [800000]);
      expect(await inMonth(june), isEmpty);
      // Also late in a month: the next one is copied from it.
      await goOn(on: Day(2027, 6, 20));
      expect(await inMonth(may), [800000]);
      expect(await inMonth(june), [800000]);
      expect(
        (await ledger.copySources(june)).map((s) => s.seriesId),
        contains(series),
      );
    });

    test('does not come alone into a month that was undone', () async {
      final series = await seriesOf(await bill());
      await bill(name: 'Rent');
      final plan = CopyPlan.of(
        from: await ledger.copySources(april),
        to: may,
        calendar: calendar,
        existing: const {},
      );
      final start = await ledger.startMonth(
        period: may,
        copy: [
          for (final row in plan.ready) (row: row, planned: row.source.planned),
        ],
      );
      await ledger.undoStart(start);
      for (final day in [april.lastDay, Day(2031, 12, 31)]) {
        await ledger.setBillEnd(series, day, calendar: calendar, today: today);
      }
      final data = await ledger.month(may, calendar);
      expect(data.fixed, isEmpty);
      expect(data.needsSetup, true);
    });

    test('has no EMI twice that was paid on another day', () async {
      final series = await seriesOf(await bill());
      await ledger.setBillEnd(
        series,
        Day(2027, 4, 1),
        calendar: calendar,
        today: today,
      );
      final other = await ledger.setBillEnd(
        series,
        Day(2031, 12, 31),
        calendar: calendar,
        today: today,
      );
      final item = (await ledger.month(april, calendar)).fixed.single;
      await ledger.markPaid(item.id);
      await (db.update(db.fixedSeries)..where((s) => s.id.equals(series)))
          .write(const FixedSeriesCompanion(dueDay: Value(20)));
      await ledger.undoEndBill(other);
      await ledger.setBillEnd(
        series,
        Day(2031, 12, 31),
        calendar: calendar,
        today: today,
      );
      expect((await ledger.month(april, calendar)).fixed, hasLength(1));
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
