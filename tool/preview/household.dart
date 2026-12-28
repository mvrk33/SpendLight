/// The made-up household that the previews show.
library;

import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/debts.dart';
import 'package:spendlight/domain/models.dart';

import '../../test/app/pump_app.dart';

/// Five bills, two of them paid, and a few purchases in April 2027.
class Household {
  Household() : db = memoryDatabase();

  final AppDatabase db;
  late final ledger = LedgerStore(db);
  late final goals = GoalStore(db);
  late final debts = DebtStore(db);
  final calendar = MonthCalendar(const StartDay(1));
  late final april = calendar.containing(testToday);

  /// By name, once they are there.
  final goalIds = <String, String>{};

  static const _bills = [
    ('Rent', 1800000, 5, 'home'),
    ('Car loan', 700000, 10, 'loans'),
    ('Internet', 100000, 15, 'utilities'),
    ('Electricity', 250000, 18, 'utilities'),
    ('Parents', 350000, 20, 'family'),
  ];

  Future<String> spend(
    int amount,
    Day day,
    String category, {
    String note = '',
    int hour = 9,
  }) => ledger.addEntry(
    amount: amount,
    day: day,
    calendar: calendar,
    categoryId: 'builtin-$category',
    note: note,
    recordedAt: DateTime(
      day.year,
      day.month,
      day.day,
      hour,
      30,
    ).millisecondsSinceEpoch,
  );

  Future<void> _addBills(Period month) async {
    for (final (name, amount, day, category) in _bills) {
      await ledger.addFixed(
        period: month,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-$category',
        dueDay: day,
      );
    }
  }

  Future<void> _copyBills(Period month) async {
    await ledger.startMonth(
      period: month,
      copy: [
        for (final row in CopyPlan.of(
          from: await ledger.copySources(calendar.before(month)),
          to: month,
          calendar: calendar,
          existing: const {},
        ).ready)
          (row: row, planned: row.source.planned),
      ],
    );
  }

  /// Money lent to a friend this month.
  Future<void> lend() async {
    await ledger.ensureMonth(april);
    await db
        .into(db.people)
        .insert(PeopleCompanion.insert(id: 'ravi', name: 'Ravi'));
    await db
        .into(db.debtMoves)
        .insert(
          DebtMovesCompanion.insert(
            id: 'lent',
            personId: 'ravi',
            monthId: april.id,
            kind: DebtMoveKind.lent,
            amount: 500000,
            day: testToday,
          ),
        );
  }

  /// A dinner that was split, a taxi that Sam paid, and what was open before.
  /// Returns the ID of the dinner.
  Future<String> shareWithFriends() async {
    for (final (name, kind, amount, day, note, counts) in [
      ('Meera', DebtMoveKind.lent, 200000, 2, 'Concert', true),
      ('Meera', DebtMoveKind.gotBack, 200000, 8, '', true),
      ('Ravi', DebtMoveKind.lent, 500000, 1, 'Deposit', false),
      ('Ravi', DebtMoveKind.gotBack, 200000, 6, '', true),
    ]) {
      await debts.add(
        name: name,
        kind: kind,
        amount: amount,
        day: Day(2027, 4, day),
        calendar: calendar,
        note: note,
        countsInMonth: counts,
      );
    }
    Future<String> split(int typed, BillSplit split, int day, String note) {
      final parts = split.of(typed)!;
      return ledger.addEntry(
        amount: parts.own,
        day: Day(2027, 4, day),
        calendar: calendar,
        categoryId: 'builtin-eatingOut',
        note: note,
        owed: parts.owed,
      );
    }

    await split(18000, const SomeonePaid('Sam'), 10, 'Taxi');
    return split(120000, const IPaid(['Anu', 'Ravi', 'Priya']), 11, 'Dinner');
  }

  /// Without a decision about what March left.
  Future<void> copyToApril() => _copyBills(april);

  /// November to March, alike but not the same. With [hasMonthlyShop] the same
  /// big shop comes every month.
  Future<void> liveBefore({bool hasMonthlyShop = false}) async {
    for (var ago = 5; ago > 0; ago--) {
      final month = calendar.step(april, -ago);
      if (ago == 5) {
        await ledger.setSalary(6000000, period: month, onlyThisMonth: false);
        await _addBills(month);
      } else {
        await _startFresh(month);
        await _copyBills(month);
      }
      await ledger.setSalaryState(SalaryState.received, period: month);
      for (final bill in (await ledger.month(month, calendar)).fixed) {
        await ledger.markPaid(
          bill.id,
          actual: bill.name == 'Internet' && ago < 3 ? 109900 : null,
        );
      }
      Day on(int day) => month.start.addDays(day - 1);
      for (var day = 1; day <= 28; day++) {
        if (day % 7 < 5) {
          await spend(2000, on(day), 'eatingOut', note: 'Chai');
        }
        if (day % 3 == 1) {
          await spend(6000, on(day), 'transport', note: 'Auto', hour: 10);
        }
      }
      await spend(
        ago < 4 ? 245000 : 190000,
        on(3),
        'groceries',
        note: hasMonthlyShop ? 'Monthly groceries' : '',
      );
      for (final (day, amount, category, note) in [
        (6, 110000 + ago * 5500, 'transport', 'Petrol'),
        (9, 62000 + ago * 2300, 'eatingOut', 'Dinner with friends'),
        (14, 154900 + ago * 21000, 'shopping', 'Clothes'),
        (17, 80000 + ago * 7000, 'groceries', ''),
        (20, 120000 - ago * 9000, 'transport', 'Petrol'),
        (22, 45000 + ago * 6000, 'health', 'Medicines'),
        (24, 90000 + ago * 12500, 'fun', 'Cinema'),
        (26, 130000 - ago * 11000, 'groceries', ''),
      ]) {
        await spend(amount, on(day), category, note: note, hour: 18);
      }
    }
  }

  /// Starts [month] without what the one before it left.
  Future<void> _startFresh(Period month) async {
    final data = await ledger.month(month, calendar);
    if (data.undecidedCarry(testToday) case final left?) {
      await ledger.decideCarry(
        month,
        decidedOn: left,
        carryIn: 0,
        today: testToday,
      );
    }
  }

  /// April so far. What was left of March is no longer a question.
  Future<void> live() async {
    if ((await ledger.copySources(calendar.before(april))).isNotEmpty) {
      await _startFresh(april);
      await _copyBills(april);
    } else {
      await ledger.setSalary(6000000, period: april, onlyThisMonth: false);
      await _addBills(april);
    }
    for (final bill in (await ledger.month(april, calendar)).fixed) {
      if (bill.dueDate!.day <= 10) await ledger.markPaid(bill.id);
    }
    for (final (amount, day, category, note) in [
      (245000, 3, 'groceries', 'Monthly groceries'),
      (62000, 9, 'eatingOut', ''),
      (18050, 11, 'transport', ''),
      (124900, 11, 'shopping', 'Running shoes'),
      (9000, 12, 'eatingOut', 'Coffee with Anu'),
    ]) {
      await spend(amount, Day(2027, 4, day), category, note: note);
    }
  }

  Future<void> addGoals({bool hasLimits = true}) async {
    for (final (name, type, target, opening, date, monthly) in [
      ('Rainy day', GoalType.emergency, 9000000, 2000000, null, 300000),
      ('Goa trip', GoalType.trip, 2400000, 0, Day(2027, 8, 10), null),
      ("Mum's birthday", GoalType.gift, 500000, 0, Day(2027, 6, 2), null),
      ('New phone', GoalType.want, 4500000, 0, null, 500000),
    ]) {
      goalIds[name] = await goals.add(
        name: name,
        type: type,
        target: target,
        opening: opening,
        date: date,
        monthly: monthly,
      );
    }
    for (final (ago, day, amount) in [(2, 27, 240000), (1, 28, 360000)]) {
      final month = calendar.step(april, -ago);
      await goals.setAside(
        {goalIds['Goa trip']!: amount},
        period: month,
        day: month.start.addDays(day - 1),
      );
    }
    // That changed what March left.
    await _startFresh(april);
    await goals.setMonthlyAmount(1000000, period: april);
    if (!hasLimits) return;
    await goals.setLimits({
      'need': 3000000,
      'want': 1800000,
      'builtin-groceries': 400000,
    }, period: april);
  }
}
