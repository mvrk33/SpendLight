import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/files/csv_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/csv_codec.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/state/insights.dart';

import 'settle.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(Day(2027, 4, 1));
final march = calendar.before(april);
final today = Day(2027, 4, 12);

/// What was lent and borrowed, wherever a month is looked at.
void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = LedgerStore(db);
    await db
        .into(db.people)
        .insert(PeopleCompanion.insert(id: 'ravi', name: 'Ravi'));
  });
  tearDown(() => db.close());

  Future<void> move(
    String id,
    DebtMoveKind kind,
    int amount,
    Day day, {
    bool counts = true,
    MonthCalendar? months,
    int? savedAt,
  }) async {
    final period = (months ?? calendar).containing(day);
    await store.ensureMonth(period);
    await db
        .into(db.debtMoves)
        .insert(
          DebtMovesCompanion.insert(
            id: id,
            personId: 'ravi',
            monthId: period.id,
            kind: kind,
            amount: amount,
            day: day,
            countsInMonth: Value(counts),
            createdAt: savedAt == null ? const Value.absent() : Value(savedAt),
          ),
        );
  }

  Future<void> remove(String id) =>
      (db.update(db.debtMoves)..where((m) => m.id.equals(id))).write(
        const DebtMovesCompanion(deletedAt: Value(5), updatedAt: Value(5)),
      );

  test('an open month follows every change, and only what counts', () async {
    await store.setSalary(60000, period: april, onlyThisMonth: false);
    MonthData? seen;
    final looking = store
        .watchMonth(april, calendar)
        .listen((data) => seen = data);
    addTearDown(looking.cancel);
    Future<void> expectLeft(int left) async {
      await settleStreams();
      expect(seen!.summary(today).left, left);
    }

    await expectLeft(60000);
    await move('a', DebtMoveKind.lent, 5000, today);
    await expectLeft(55000);
    await move('b', DebtMoveKind.borrowed, 2000, april.start);
    await expectLeft(57000);
    expect([for (final row in seen!.debtMoves) row.id], ['a', 'b']);
    await move('old', DebtMoveKind.lent, 9000, today, counts: false);
    await expectLeft(57000);
    await remove('a');
    await expectLeft(62000);
  });

  test('is left over, or short, for the next month', () async {
    await store.setSalary(60000, period: march, onlyThisMonth: false);
    await move('a', DebtMoveKind.lent, 45000, march.start);
    final before = await store.month(march, calendar);
    expect(before.summary(today).left, 15000);
    final now = await store.month(april, calendar);
    // A month with nothing else in it counts as used.
    expect(now.previous, isNotNull);
    expect(now.undecidedCarry(today), 15000);
    await store.decideCarry(april, decidedOn: 15000, carryIn: 15000);
    expect((await store.month(april, calendar)).undecidedCarry(today), isNull);
    // Written down later, so it is asked again.
    await move('b', DebtMoveKind.gotBack, 1000, march.lastDay);
    expect((await store.month(april, calendar)).undecidedCarry(today), 16000);
  });

  test('is not missing at a balance check, also seen from later', () async {
    await store.setSalary(60000, period: march, onlyThisMonth: false);
    await store.setSalaryState(
      SalaryState.received,
      period: march,
      receivedAt: 1,
    );
    await move('a', DebtMoveKind.lent, 10000, march.start, savedAt: 1);
    await store.checkBalance(
      period: march,
      day: march.start.addDays(9),
      inHand: 48000,
    );
    final own = (await store.month(march, calendar)).summary(today);
    expect((own.untracked, own.left), (2000, 48000));
    final insights = await store.watchInsights(april, calendar).first;
    final seen = insights.months[insights.months.length - 2].summary(today);
    expect((seen.untracked, seen.lent, seen.left), (2000, 10000, 48000));
    final earlier = await store.watchEarlier(april, calendar).first;
    expect(earlier.months.last.summary(today).left, 48000);
  });

  test('nothing is ever missing when everything was written down', () async {
    final random = Random(11);
    for (final start in [
      const StartDay(25),
      const StartDay(28),
      StartDay.last,
    ]) {
      final months = MonthCalendar(start);
      final first = months.containing(Day(2027, 1, 10));
      var period = first;
      // What is really in the account, counted along.
      var cash = 0;
      // Every salary comes after the last check of the month before.
      var arrivedAt = 1;
      final ends = <String, int>{};
      for (var i = 0; i < 5; i++) {
        final reason = 'months on ${start.day}, ${period.id}';
        final later = months.after(period).start;
        await store.setSalary(60000, period: period, onlyThisMonth: false);
        await store.setSalaryState(
          SalaryState.received,
          period: period,
          receivedAt: arrivedAt,
        );
        final carry = (await store.month(
          period,
          months,
        )).undecidedCarry(period.start);
        expect(carry ?? 0, cash, reason: reason);
        if (carry != null) {
          await store.decideCarry(period, decidedOn: carry, carryIn: carry);
        }
        cash += 60000;
        for (var day = period.start; day < later; day = day.addDays(1)) {
          final amount = 1 + random.nextInt(4000);
          final id = '${start.day} $day';
          switch (random.nextInt(4)) {
            case 0:
              await store.addEntry(
                amount: amount,
                day: day,
                calendar: months,
                categoryId: 'builtin-fun',
                recordedAt: 1,
              );
              cash -= amount;
            case 1:
              final kind = DebtMoveKind.values[random.nextInt(4)];
              await move(id, kind, amount, day, months: months, savedAt: 1);
              cash += switch (kind) {
                DebtMoveKind.gotBack || DebtMoveKind.borrowed => amount,
                DebtMoveKind.lent || DebtMoveKind.paidBack => -amount,
              };
            case 2:
              // Owed since long before, so no money moved now.
              await move(
                id,
                DebtMoveKind.borrowed,
                amount,
                day,
                months: months,
                counts: false,
              );
            case _:
              if (day.day % 9 == 0) {
                await store.checkBalance(
                  period: period,
                  day: day,
                  inHand: cash,
                );
              }
          }
        }
        await store.checkBalance(
          period: period,
          day: period.lastDay,
          inHand: cash,
        );
        final month = await store.month(period, months);
        arrivedAt = month.check!.checkedAt + 1;
        final own = month.summary(period.start);
        expect(
          (own.untracked, own.balanceAdjustment, own.left),
          (0, 0, cash),
          reason: reason,
        );
        ends[period.id] = own.left;
        period = months.after(period);
      }
      // Each month is the same when seen from a later one.
      final seen = await store.watchInsights(period, months).first;
      for (final month in seen.months.where(
        (m) => ends.containsKey(m.period.id),
      )) {
        expect(month.summary(today).left, ends[month.period.id]);
      }
      for (final table in [
        'entries', 'debt_moves', 'balance_checks', //
        'salary_rates', 'budget_months',
      ]) {
        await db.customStatement('DELETE FROM $table');
      }
    }
  });

  test(
    'Insights begins where something was lent, not where it was owed',
    () async {
      final january = calendar.step(april, -3);
      await move('old', DebtMoveKind.lent, 9, january.start, counts: false);
      expect((await store.watchInsights(april, calendar).first).oldest, isNull);
      await move('a', DebtMoveKind.lent, 700, march.start);
      final data = await store.watchInsights(april, calendar).first;
      expect(data.oldest, march);
      final months = data.months;
      final month = insightMonth(months[months.length - 2], today);
      // Something happened, but it was not spending.
      expect((month.isEmpty, month.hasSpending), (false, false));
      expect(month.summary.billsAndSpending, 0);
      expect(insightMonth(months.first, today).isEmpty, isTrue);
    },
  );

  test('earlier months are read again only when one of them changes', () async {
    await store.setSalary(60000, period: march, onlyThisMonth: false);
    final seen = <EarlierMonths>[];
    final looking = store.watchEarlier(april, calendar).listen(seen.add);
    addTearDown(looking.cancel);
    await settleStreams();
    await move('now', DebtMoveKind.lent, 5000, today);
    await settleStreams();
    expect(seen, hasLength(1));
    await move('before', DebtMoveKind.lent, 5000, march.start);
    await settleStreams();
    expect(seen, hasLength(2));
    expect(seen.last.months.last.summary(today).left, 55000);
    await remove('before');
    await settleStreams();
    expect(seen.last.months.last.summary(today).left, 60000);
  });

  test('keeps the days months start on from changing under it', () async {
    Future<StartDayChange> change(int day, MonthCalendar from) =>
        store.changeStartDay(StartDay(day), calendar: from, today: today);
    await move('later', DebtMoveKind.lent, 5, Day(2027, 6, 2));
    expect(
      (await change(20, calendar) as StartDayBlocked).problem,
      StartDayProblem.laterMonthInUse,
    );
    await remove('later');
    final longer = await change(20, calendar);
    expect(longer, isA<StartDayAllowed>());
    // The removed one lay in a month that is made anew.
    expect(await db.select(db.debtMoves).get(), isEmpty);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);

    final changed = calendar.changedTo(const StartDay(20), today);
    expect(changed.containing(today).end, Day(2027, 5, 20));
    await move('a', DebtMoveKind.lent, 5, Day(2027, 5, 10), months: changed);
    expect(
      (await change(1, changed) as StartDayBlocked).problem,
      StartDayProblem.laterDaysInUse,
    );
  });

  test('a file with other months cannot move what was lent', () async {
    final other = AppDatabase(NativeDatabase.memory());
    addTearDown(other.close);
    final days = MonthCalendar(const StartDay(25));
    await LedgerStore(other).addEntry(
      amount: 5,
      day: today,
      calendar: days,
      categoryId: 'builtin-fun',
    );
    await move('a', DebtMoveKind.lent, 5, today);
    await SettingsStore(other).setCalendar(days);
    final rows = readCsv(
      await CsvStore(
        other,
      ).export(currency: 'INR', categoryName: (category) => category.builtIn!),
    );
    await expectLater(
      CsvStore(db).importOwn(rows),
      throwsA(isA<OtherMonthsException>()),
    );
  });

  test('lending something is a sign that nothing is forgotten', () async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    Future<bool> offers() async =>
        (await store.month(april, calendar)).offersCheck(today);
    expect(await offers(), isTrue);
    await move('a', DebtMoveKind.lent, 5, Day(2027, 4, 6));
    expect(await offers(), isFalse);
    await remove('a');
    expect(await offers(), isTrue);
  });

  test('every amount locks the currency', () async {
    expect(await store.hasAmounts(), isFalse);
    await move('a', DebtMoveKind.lent, 5, today);
    expect(await store.hasAmounts(), isTrue);
    await remove('a');
    expect(await store.hasAmounts(), isFalse);

    await db
        .into(db.occasions)
        .insert(
          OccasionsCompanion.insert(
            id: 'diwali',
            name: 'Diwali',
            kind: OccasionKind.festival,
            startDay: today,
          ),
        );
    expect(await store.hasAmounts(), isFalse);
    await db
        .into(db.occasionItems)
        .insert(
          OccasionItemsCompanion.insert(
            id: 'sweets',
            occasionId: 'diwali',
            name: 'Sweets',
            planned: 5,
            rank: 0,
          ),
        );
    expect(await store.hasAmounts(), isTrue);
    await db.delete(db.occasionItems).go();
    await db
        .into(db.loans)
        .insert(
          LoansCompanion.insert(
            id: 'bike',
            name: 'Bike',
            balance: 0,
            asOf: today,
            rate: 0,
            payment: 1,
          ),
        );
    expect(await store.hasAmounts(), isTrue);
  });

  test('the tables refuse impossible values', () async {
    await move('a', DebtMoveKind.lent, 5, today);
    for (final statement in [
      'UPDATE debt_moves SET amount = 0',
      'UPDATE debt_moves SET person_id = NULL',
      'UPDATE people SET name = NULL',
    ]) {
      await expectLater(db.customStatement(statement), throwsA(anything));
    }
  });
}
