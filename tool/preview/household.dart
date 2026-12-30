/// The made-up household that the previews show.
library;

import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/debts.dart';
import 'package:spendlight/domain/festivals.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/l10n/app_localizations.dart';

import '../../test/app/pump_app.dart';

/// Five bills, two of them paid, and a few purchases in April 2027.
class Household {
  Household({this.isHindi = false, this.texts}) : db = memoryDatabase();

  /// Whether its people write in Hindi.
  final bool isHindi;

  /// Of another language, for people who name their bills and purchases in it.
  final Texts? texts;

  static const _hindi = {
    'Rent': 'किराया',
    'Car loan': 'कार लोन',
    'Internet': 'इंटरनेट',
    'Electricity': 'बिजली',
    'Parents': 'माँ-पापा',
    'Chai': 'चाय',
    'Auto': 'ऑटो',
    'Monthly groceries': 'महीने का राशन',
    'Petrol': 'पेट्रोल',
    'Dinner with friends': 'दोस्तों के साथ खाना',
    'Clothes': 'कपड़े',
    'Medicines': 'दवाइयाँ',
    'Cinema': 'फ़िल्म',
    'Running shoes': 'जूते',
    'Coffee with Anu': 'अनु के साथ कॉफ़ी',
    'Rainy day': 'मुश्किल समय',
    'Goa trip': 'गोवा यात्रा',
    "Mum's birthday": 'माँ का जन्मदिन',
    'New phone': 'नया फ़ोन',
  };

  static String? _inWordsOf(Texts texts, String name) => switch (name) {
    'Rent' => texts.billRent,
    'Car loan' => texts.billLoan,
    'Internet' => texts.billInternet,
    'Electricity' => texts.billElectricity,
    'Parents' => texts.billFamily,
    'Monthly groceries' => texts.categoryGroceries,
    'Petrol' || 'Auto' => texts.categoryTransport,
    'Dinner with friends' || 'Chai' => texts.categoryEatingOut,
    'Clothes' => texts.categoryShopping,
    'Medicines' => texts.categoryHealth,
    'Cinema' => texts.categoryFun,
    _ => null,
  };

  String written(String name) =>
      (isHindi ? _hindi[name] : null) ??
      (texts == null ? null : _inWordsOf(texts!, name)) ??
      name;

  final AppDatabase db;
  late final ledger = LedgerStore(db);
  late final goals = GoalStore(db);
  late final occasions = OccasionStore(db);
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

  /// Number keys instead of one line, for a new expense.
  Future<void> useKeys() => numberKeys(db);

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
    note: written(note),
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
        name: written(name),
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

  /// The loan that the bill "Car loan" pays, known since January, and a small
  /// one that is paid off.
  Future<String> addLoans() async {
    final loans = LoanStore(db);
    final car = (await ledger.month(
      april,
      calendar,
    )).fixed.firstWhere((bill) => bill.name == 'Car loan');
    final old = await loans.add(
      name: 'Phone on EMI',
      figure: 0,
      asOf: testToday,
      rate: 0,
      payment: 250000,
    );
    await loans.close(old, period: april);
    final id = await loans.add(
      name: 'Car loan',
      figure: 32500000,
      asOf: Day(2027, 1, 12),
      rate: 925,
      payment: 700000,
      original: 60000000,
      seriesId: car.seriesId,
    );
    await loans.payExtra(
      id,
      amount: 1500000,
      day: Day(2027, 3, 20),
      calendar: calendar,
    );
    return id;
  }

  /// A maid who is paid every week, school fees that are due this month, and two
  /// bills that are not.
  Future<void> addSeldomBills() async {
    for (final (name, amount, category, repeat, every, first) in [
      ('Maid', 50000, 'home', BillRepeat.week, 1, Day(2027, 4, 2)),
      ('School fees', 1200000, 'family', BillRepeat.month, 3, Day(2027, 4, 14)),
      ('Water tax', 90000, 'utilities', BillRepeat.month, 6, Day(2027, 6, 1)),
      ('Insurance', 1480000, 'other', BillRepeat.month, 12, Day(2028, 1, 20)),
    ]) {
      await ledger.addFixed(
        period: april,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-$category',
        rhythm: BillRhythm(repeat, every, first),
      );
    }
    final maid = (await ledger.month(
      april,
      calendar,
    )).fixed.where((bill) => bill.name == 'Maid').toList();
    await ledger.markPaid(maid[0].id);
    await ledger.markPaid(maid[1].id, actual: 60000);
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

  /// November to March, or that many [months] up to March, alike but not the
  /// same. With [hasMonthlyShop] the same big shop comes every month.
  Future<void> liveBefore({bool hasMonthlyShop = false, int months = 5}) async {
    for (var ago = months; ago > 0; ago--) {
      final month = calendar.step(april, -ago);
      final turn = ago % 6;
      if (ago == months) {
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
          actual: bill.name == written('Internet') && ago < 3 ? 109900 : null,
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
        (6, 110000 + turn * 5500, 'transport', 'Petrol'),
        (9, 62000 + turn * 2300, 'eatingOut', 'Dinner with friends'),
        (14, 154900 + turn * 21000, 'shopping', 'Clothes'),
        (17, 80000 + turn * 7000, 'groceries', ''),
        (20, 120000 - turn * 9000, 'transport', 'Petrol'),
        (22, 45000 + turn * 6000, 'health', 'Medicines'),
        (24, 90000 + turn * 12500, 'fun', 'Cinema'),
        (26, 130000 - turn * 11000, 'groceries', ''),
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
        name: written(name),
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

  /// Everything at once: a loan, bills of every rhythm, friends who owe
  /// something, and a festival that a goal pays for.
  Future<String> liveWithEverything() async {
    await liveBefore();
    await live();
    await addLoans();
    await addSeldomBills();
    await shareWithFriends();
    return planDiwali();
  }

  /// Festivals of a family from Hyderabad: what the last ones cost, one of this
  /// month with money in its goal, and one that is on a wrong day.
  Future<({String diwali, String dasara, String rama})>
  liveWithFestivals() async {
    await SettingsStore(db).setFestivalGroups({
      FestivalGroup.telugu,
      FestivalGroup.hindi,
      FestivalGroup.india,
    });
    Future<String> plan(
      String name,
      Day start,
      List<(String name, String category, int planned, int paid)> costs, {
      int? budget,
    }) async {
      final id = await occasions.add(
        name: name,
        kind: OccasionKind.festival,
        start: start,
        budget: budget,
        costs: [
          for (final (name, category, planned, _) in costs)
            (name: name, categoryId: 'builtin-$category', planned: planned),
        ],
      );
      final places = (await occasions.one(id))!.costs;
      for (final (index, (name, category, _, paid)) in costs.indexed) {
        if (paid == 0) continue;
        final expense = await spend(
          paid,
          start.addDays(-3 - index),
          category,
          note: name,
        );
        await occasions.place([expense], (id: id, costId: places[index].id));
      }
      return id;
    }

    final diwali = await plan('Diwali 2026', Day(2026, 11, 8), [
      ('Clothes', 'shopping', 500000, 540000),
      ('Gifts', 'gifts', 400000, 510000),
      ('Sweets and snacks', 'groceries', 200000, 205000),
      ('Lights and decorations', 'home', 130000, 165000),
      ('Crackers', 'fun', 0, 0),
    ]);
    await plan('Akshaya Tritiya 2026', Day(2026, 4, 19), [
      ('Coin', 'shopping', 0, 620000),
    ]);
    await plan('Vaisakhi 2026', Day(2026, 4, 14), [
      ('Feast', 'groceries', 0, 300000),
    ]);
    final rama = await plan('Rama Navami 2027', Day(2027, 4, 15), [
      ('Puja items', 'family', 90000, 0),
      ('Sweets and snacks', 'groceries', 60000, 0),
    ]);
    await occasions.addGoal(rama, () async {
      final id = await goals.add(
        name: 'Rama Navami 2027',
        type: GoalType.want,
        target: 150000,
        date: Day(2027, 4, 15),
      );
      return goalIds['Rama Navami'] = id;
    });
    await goals.setAside(
      {goalIds['Rama Navami']!: 150000},
      period: april,
      day: Day(2027, 4, 2),
    );
    // A year after the last one, as the app did it before it knew the days.
    final dasara = await plan('Dasara 2027', Day(2027, 10, 20), [
      ('Clothes', 'shopping', 350000, 0),
      ('Sweets and snacks', 'groceries', 150000, 0),
    ]);
    return (diwali: diwali, dasara: dasara, rama: rama);
  }

  /// A festival in a week, half of it paid, with the one before it.
  Future<String> planDiwali() async {
    Future<String> plan(
      String name,
      Day start,
      List<(String name, String category, int planned, int paid)> costs,
    ) async {
      final id = await occasions.add(
        name: name,
        kind: OccasionKind.festival,
        start: start,
        end: start.addDays(2),
        budget: 2500000,
        costs: [
          for (final (name, category, planned, _) in costs)
            (name: name, categoryId: 'builtin-$category', planned: planned),
        ],
      );
      final places = (await occasions.one(id))!.costs;
      for (final (index, (name, category, _, paid)) in costs.indexed) {
        if (paid == 0) continue;
        final expense = await spend(
          paid,
          start.addDays(-9 - index),
          category,
          note: name,
        );
        await occasions.place([expense], (id: id, costId: places[index].id));
      }
      return id;
    }

    // Without a year in its name, or it would not be Diwali in April.
    final before = await plan('Diwali', Day(2026, 4, 28), [
      ('Clothes', 'shopping', 700000, 745000),
      ('Sweets and snacks', 'groceries', 300000, 280000),
      ('Gifts', 'gifts', 400000, 510000),
      ('Travel', 'transport', 600000, 625000),
    ]);
    await occasions.setDone(before, isDone: true);
    final now = await plan('Diwali', Day(2027, 4, 19), [
      ('Clothes', 'shopping', 800000, 540000),
      ('Sweets and snacks', 'groceries', 300000, 345000),
      ('Gifts', 'gifts', 500000, 0),
      ('Lights and decorations', 'home', 200000, 164000),
      ('Puja items', 'family', 0, 0),
      ('Travel', 'transport', 600000, 0),
    ]);
    final lights = (await occasions.one(now))!.costs[3];
    await occasions.setSettled(lights.id, isSettled: true);
    await occasions.addGoal(now, () async {
      final id = await goals.add(
        name: 'Diwali',
        type: GoalType.want,
        target: 2500000,
        opening: 1800000,
        date: Day(2027, 4, 19),
      );
      return goalIds['Diwali'] = id;
    });
    return now;
  }
}
