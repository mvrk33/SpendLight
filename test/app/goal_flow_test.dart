import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/entry/category_grid.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/ui/amount_stepper.dart';
import 'package:spendlight/ui/big_amount.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/keypad.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);

/// Chooses a category on the page for an expense, and saves.
Future<void> _saveAs(WidgetTester tester, String category) async {
  await reachAndTap(
    tester,
    find.descendant(
      of: find.byType(CategoryGrid),
      matching: find.text(category),
    ),
  );
  await tester.tap(
    find.descendant(of: find.byType(EntrySheet), matching: find.text('Save')),
  );
  await tester.pumpAndSettle();
}

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late GoalStore goals;

  setUp(() async {
    db = memoryDatabase();
    ledger = LedgerStore(db);
    goals = GoalStore(db);
    await ledger.setSalary(6000000, period: april, onlyThisMonth: false);
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    textScale: textScale,
    // Everything on a page is in sight.
    size: const Size(1080, 4200),
  );

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  Future<void> type(WidgetTester tester, String label, String text) async {
    final field = find.ancestor(
      of: find.textContaining(label),
      matching: find.byType(TextFormField),
    );
    await tester.ensureVisible(field.first);
    await tester.enterText(field.first, text);
    await tester.pumpAndSettle();
  }

  Future<String> trip({int target = 3000000, int opening = 0}) => goals.add(
    name: 'Goa',
    type: GoalType.trip,
    target: target,
    opening: opening,
    date: Day(2027, 6, 20),
  );
  Future<String> phone() => goals.add(
    name: 'Phone',
    type: GoalType.want,
    target: 2000000,
    monthly: 500000,
  );

  /// The large amount at the top of a page.
  Finder bigAmount(String amount, {bool skipOffstage = true}) =>
      find.widgetWithText(BigAmount, amount, skipOffstage: skipOffstage);

  /// A link that says more to a screen reader than it shows.
  Finder link(String label) =>
      find.byWidgetPredicate((w) => w is LinkButton && w.label == label);

  /// Opens the menu of a goal and taps [text] in it.
  Future<void> choose(WidgetTester tester, String text) async {
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tapText(tester, text);
  }

  /// What a row says as a whole.
  Finder said(String text) =>
      find.bySemanticsLabel(RegExp(RegExp.escape(text)));

  Future<GoalView> view(String id) async => (await goals.one(id, april))!;
  Future<int> left() async =>
      (await ledger.month(april, calendar)).summary(testToday).left;

  testWidgets('a goal is planned, set aside and undone', (tester) async {
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Choose an amount');
    await type(tester, 'Amount a month', '10,000');
    await tapText(tester, 'Save');
    expect(bigAmount('₹10,000'), findsOneWidget);

    await tapText(tester, 'Add goal');
    await type(tester, 'Name', 'Goa');
    await type(tester, 'How much do you need?', '24,000');
    await tapText(tester, 'Each month');
    await type(tester, 'Amount a month', '8,000');
    expect(
      find.text('That is ₹8,000 a month, ready in June 2027.'),
      findsOneWidget,
    );
    await tapText(tester, 'Save');
    expect(find.text('Goa'), findsOneWidget);
    expect(find.text('Ready in June 2027'), findsOneWidget);
    // What no goal needs stays free.
    expect(find.text('Free'), findsOneWidget);
    expect(find.text('₹2,000'), findsOneWidget);
    expect(find.text('Leaves ₹52,000 to spend in April'), findsOneWidget);
    // A plan alone takes nothing from the month.
    expect(await left(), 6000000);

    await tapText(tester, 'Set aside ₹8,000');
    expect(find.text('Left to spend after this: ₹52,000'), findsOneWidget);
    await tapText(tester, 'Set aside ₹8,000');
    expect(await left(), 5200000);
    expect(find.text('₹8,000 of ₹24,000'), findsOneWidget);
    expect(find.text('Set aside ₹8,000'), findsNothing);
    expect(find.text('₹8,000 set aside this month'), findsOneWidget);

    await tapText(tester, 'Undo');
    expect(await left(), 6000000);
  });

  testWidgets('when money is short the most important goal comes first', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await trip();
    await phone();
    await goals.setMonthlyAmount(1200000, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    expect(find.text('The monthly amount ends at Phone'), findsOneWidget);
    expect(said('₹10,000 this month'), findsWidgets);
    expect(said('₹2,000 this month, but it needs ₹5,000'), findsWidgets);

    await tester.tap(find.byTooltip('Move Phone'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Move up');
    expect(said('₹5,000 this month'), findsWidgets);
    expect(said('₹7,000 this month, but it needs ₹10,000'), findsWidgets);
    expect(
      find.text('The monthly amount ends at Goa', skipOffstage: false),
      findsOneWidget,
    );
    await tapText(tester, 'Undo');
    expect(said('₹10,000 this month'), findsWidgets);

    // The same by dragging.
    final finger = await tester.startGesture(
      tester.getCenter(find.byTooltip('Move Phone')),
    );
    for (var i = 0; i < 8; i++) {
      await finger.moveBy(const Offset(0, -20));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await finger.up();
    await tester.pumpAndSettle();
    expect(said('₹7,000 this month, but it needs ₹10,000'), findsWidgets);
    handle.dispose();
  });

  testWidgets('a goal that gets too little leads to the monthly amount', (
    tester,
  ) async {
    await trip();
    await phone();
    await goals.setMonthlyAmount(1200000, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    // Only Phone is short, not Goa.
    expect(link('Phone: Give more'), findsOneWidget);
    expect(find.text('Give more'), findsOneWidget);
    await reachAndTap(tester, link('Phone: Give more'));
    await type(tester, 'Amount a month', '15,000');
    await tapText(tester, 'Save');
    expect(bigAmount('₹15,000'), findsOneWidget);
    expect(find.text('Give more', skipOffstage: false), findsNothing);
  });

  testWidgets('the Month screen offers to set aside, and to take back', (
    tester,
  ) async {
    final id = await trip();
    await goals.setMonthlyAmount(1000000, period: april);
    await open(tester);
    await tapText(tester, 'Set aside ₹10,000 for goals');
    await tapText(tester, 'Set aside ₹10,000');
    expect(findLeft('₹50,000'), findsOneWidget);

    await ledger.addEntry(
      amount: 5400000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    await tester.pumpAndSettle();
    expect(find.text('Over your plan'), findsOneWidget);
    await tapText(tester, 'Cover this from a goal');
    // Exactly what is missing is filled in.
    expect(find.text('4,000'), findsOneWidget);
    await tapText(tester, 'Take out ₹4,000');
    expect(await left(), 0);
    expect((await view(id)).balance, 600000);
  });

  testWidgets('a purchase is paid from a goal as far as it goes', (
    tester,
  ) async {
    final id = await trip(opening: 30000);
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    for (final digit in ['5', '0', '0']) {
      await tester.tap(find.widgetWithText(InkWell, digit).last);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Pay from a goal'));
    await tester.pumpAndSettle();
    // What it can give stands beside its name.
    expect(find.text('₹300'), findsOneWidget);
    await tapText(tester, 'Goa');
    expect(find.text('Paid from Goa'), findsOneWidget);
    expect(find.text('₹300, and ₹200 from this month'), findsOneWidget);
    await _saveAs(tester, 'Fun');
    expect(await left(), 5980000);
    expect((await view(id)).balance, 0);
    expect(find.text('Today, ₹300 from a goal'), findsOneWidget);

    // Opening and saving it again changes nothing, even when there is more.
    await goals.setAside({id: 100000}, period: april, day: testToday);
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Today, ₹300 from a goal'));
    await tapText(tester, 'Save');
    expect((await view(id)).balance, 100000);
    expect(await left(), 5880000);
  });

  testWidgets('a bill can be paid from a goal', (tester) async {
    final id = await trip(opening: 1000000);
    await open(tester);
    await tapText(tester, 'Add a bill');
    await type(tester, 'Name', 'Flight');
    await type(tester, 'Amount', '8,000');
    await tapText(tester, "This month's money");
    await tapText(tester, 'Goa: ₹10,000');
    await tapText(tester, 'Save');
    expect(await left(), 6000000);
    expect((await view(id)).balance, 200000);
  });

  testWidgets('a goal that was a mistake is deleted, with Undo', (
    tester,
  ) async {
    final id = await trip();
    await goals.addMove(
      id,
      kind: GoalMoveKind.setAside,
      amount: 500000,
      period: april,
      day: testToday,
    );
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    await choose(tester, 'Delete this goal');
    expect(find.textContaining('goal that was a mistake'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete this goal'));
    await tester.pumpAndSettle();
    expect(find.text('Goa'), findsNothing);
    expect(await left(), 6000000);
    await tapText(tester, 'Undo');
    expect(find.text('Goa'), findsOneWidget);
    expect(await left(), 5500000);
  });

  testWidgets('ending a goal asks where its money goes', (tester) async {
    final id = await trip();
    final other = await phone();
    await goals.setAside({id: 700000}, period: april, day: testToday);
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    expect(find.text('History'), findsOneWidget);
    await choose(tester, 'End this goal');
    await tapText(tester, 'To Phone');
    expect((await view(id)).goal.state, GoalState.done);
    expect((await view(other)).balance, 700000);
    // Moving money between goals does not touch the month.
    expect(await left(), 5300000);
    await tapText(tester, 'Undo');
    expect((await view(id)).balance, 700000);
    expect((await view(id)).goal.state, GoalState.active);
  });

  testWidgets('what March left can go into a goal', (tester) async {
    await ledger.setSalary(100000, period: march, onlyThisMonth: true);
    await ledger.addEntry(
      amount: 40000,
      day: march.start,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    final id = await trip();
    await open(tester);
    await reachAndTap(tester, find.textContaining('left over'));
    await tapText(tester, 'Put it into Goa');
    expect((await view(id)).balance, 60000);
    expect(await left(), 6000000);
    await tapText(tester, 'Undo');
    expect((await view(id)).balance, 0);
    expect(find.textContaining('left over'), findsOneWidget);
  });

  testWidgets('a new month starts with money set aside', (tester) async {
    await ledger.setSalary(6000000, period: march, onlyThisMonth: false);
    await ledger.addFixed(
      period: march,
      calendar: calendar,
      name: 'Rent',
      planned: 5500000,
      categoryId: 'builtin-home',
    );
    final id = await trip();
    await goals.setMonthlyAmount(1000000, period: april);
    await open(tester);
    await tapText(tester, 'Set up April');
    // Bills come first, so only 5,000 is left for goals.
    expect(find.text('Set aside ₹5,000'), findsOneWidget);
    await tapText(tester, 'Start April');
    expect((await view(id)).balance, 500000);
    expect(await left(), 0);
    await tapText(tester, 'Undo');
    expect((await view(id)).balance, 0);
  });

  testWidgets('a bonus can go straight to a goal', (tester) async {
    final id = await trip();
    await open(tester);
    await tapText(tester, 'Left to spend');
    await tapText(tester, 'Add extra income');
    await type(tester, 'Amount', '5,000');
    await tapText(tester, 'This month');
    await tapText(tester, 'Goa');
    await tapText(tester, 'Save');
    expect((await view(id)).balance, 500000);
    expect(await left(), 6000000);
  });

  testWidgets('money for goals in the same account is no surprise', (
    tester,
  ) async {
    await ledger.setSalaryState(SalaryState.received, period: april);
    final id = await trip(opening: 200000);
    await goals.setAside({id: 1000000}, period: april, day: testToday);
    await open(tester);
    await tapText(tester, 'Left to spend');
    await tapText(tester, 'Check against what you have');
    await type(tester, 'Money you have', '62,000');
    expect(find.textContaining('₹12,000 more than expected'), findsOneWidget);
    await tapText(tester, 'This includes the ₹12,000 I have for goals');
    expect(find.text('That matches exactly.'), findsOneWidget);
    await tapText(tester, 'Save');
    expect(await left(), 5000000);
  });

  testWidgets('limits are chosen, shown and never change what is left', (
    tester,
  ) async {
    await ledger.addEntry(
      amount: 2000000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Set limits');
    await tapText(tester, '50/30/20');
    expect(find.text('30% of your salary'), findsOneWidget);
    await type(tester, 'Wants', '15,000');
    await tapText(tester, 'Save');
    expect(find.text('₹20,000 of ₹15,000'), findsOneWidget);
    // Tapping any of them changes it.
    await tapText(tester, 'Wants');
    expect(find.text('15,000'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    // Savings and the monthly amount for goals are one number.
    expect(find.text('₹0 of ₹12,000'), findsOneWidget);
    expect(bigAmount('₹12,000', skipOffstage: false), findsOneWidget);
    expect(await left(), 4000000);

    await tapText(tester, 'Limit a category');
    await type(tester, 'Limit a month', '4,000');
    await tapText(tester, 'Save');
    expect(find.text('₹0 of ₹4,000'), findsOneWidget);
    await tapText(tester, 'Groceries');
    await tapText(tester, 'Remove this limit');
    expect(find.text('₹0 of ₹4,000'), findsNothing);
  });

  testWidgets('a limit is all it takes to choose the currency', (tester) async {
    await db.delete(db.salaryRates).go();
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Set limits');
    expect(await SettingsStore(db).currency(), isNull);
    await type(tester, 'Wants', '15,000');
    await tapText(tester, 'Save');
    expect(await SettingsStore(db).currency(), 'INR');
  });

  testWidgets('no limit is offered once every category has one', (
    tester,
  ) async {
    final all = await db.select(db.categories).get();
    await goals.setLimits({
      for (final category in all.skip(1)) category.id: 1000,
    }, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Limit a category');
    await type(tester, 'Limit a month', '4,000');
    await tapText(tester, 'Save');
    expect(find.text('₹0 of ₹4,000'), findsOneWidget);
    expect(find.text('Limit a category', skipOffstage: false), findsNothing);
  });

  testWidgets('a goal is late once its day has gone by', (tester) async {
    await goals.setMonthlyAmount(1000000, period: april);
    await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 500000,
      date: Day(2027, 4, 5),
    );
    await open(tester);
    await tapText(tester, 'Plan');
    expect(find.text('Ready in April 2027, too late'), findsOneWidget);
    await tapText(tester, 'Goa');
    expect(
      find.text('Ready in April 2027, but you need it by 5 Apr 2027'),
      findsOneWidget,
    );
  });

  testWidgets('a yearly cost starts again with what is left over', (
    tester,
  ) async {
    final id = await goals.add(
      name: 'Insurance',
      type: GoalType.yearly,
      target: 1200000,
      opening: 1300000,
      date: Day(2027, 4, 30),
      repeatMonths: 12,
    );
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Insurance');
    expect(find.text('Plan the next one'), findsNothing);
    await ledger.addEntry(
      amount: 1200000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-home',
      goalId: id,
      fromGoal: 1200000,
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Plan the next one');
    expect(
      find.textContaining('The ₹1,000 still in it moves along.'),
      findsOneWidget,
    );
    await tapText(tester, 'Start it');
    final all = await goals.all(april);
    final next = all.singleWhere((g) => g.isActive);
    expect((next.goal.date, next.balance), (Day(2028, 4, 30), 100000));
    expect(find.text('Plan the next one'), findsNothing);
    await tapText(tester, 'Undo');
    expect((await view(id)).goal.state, GoalState.active);
    expect(await goals.all(april), hasLength(1));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('goal screens are accessible at text size $scale', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final id = await trip(opening: 100000);
      await phone();
      await goals.setMonthlyAmount(1200000, period: april);
      await goals.setAside({id: 200000}, period: april, day: testToday);
      await goals.setLimits({'want': 100, 'need': 500000}, period: april);
      await open(tester, textScale: scale);
      await expectAccessible(tester);
      await tapText(tester, 'Plan');
      await expectAccessible(tester);
      Future<void> close() async {
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
      }

      for (final button in [
        link('Change: For goals each month'),
        find.text('Add goal'),
        link('Change limits'),
        find.text('Limit a category'),
      ]) {
        await reachAndTap(tester, button);
        await expectAccessible(tester);
        await close();
      }
      await tapText(tester, 'Goa');
      await expectAccessible(tester);
      await tapText(tester, 'Take out');
      await expectAccessible(tester);
      await close();
      await reachAndTap(tester, find.byTooltip('More'));
      await expectAccessible(tester);
      await tapText(tester, 'End this goal');
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('a goal never promises more than the plan can give', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Add goal');
    await type(tester, 'Name', 'Goa');
    await type(tester, 'How much do you need?', '24,000');
    await tapText(tester, 'Each month');
    await type(tester, 'Amount a month', '8,000');
    expect(
      find.textContaining('choose how much goes to goals'),
      findsOneWidget,
    );
    await tapText(tester, 'Save');
    expect(find.text('Needs ₹8,000 a month'), findsOneWidget);
    expect(find.textContaining('Ready in'), findsNothing);
    await tapText(tester, 'Goa');
    expect(
      find.text('Needs ₹8,000 a month, but no money is planned for it yet'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Choose an amount');
    await tapText(tester, 'What your goals need');
    await tapText(tester, 'Save');
    expect(find.text('Ready in June 2027'), findsOneWidget);

    // A second goal is planned behind the first.
    await tapText(tester, 'Add goal');
    await type(tester, 'How much do you need?', '8,000');
    await tapText(tester, 'Each month');
    await type(tester, 'Amount a month', '8,000');
    expect(
      find.textContaining(
        'With the amount you have for goals now, it is ready '
        'in July 2027.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a late salary is named as the reason', (tester) async {
    await trip();
    await goals.setMonthlyAmount(1000000, period: april);
    await ledger.setSalaryState(SalaryState.late, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    expect(find.textContaining('The monthly amount ends'), findsNothing);
    expect(find.textContaining('missing or marked as late'), findsOneWidget);
  });

  testWidgets('a bill gets more from its goal once it is picked again', (
    tester,
  ) async {
    final id = await trip(opening: 40000);
    await ledger.addFixed(
      period: april,
      calendar: calendar,
      name: 'Insurance',
      planned: 1200000,
      categoryId: 'builtin-home',
      goalId: id,
      fromGoal: 40000,
    );
    await goals.setAside({id: 1160000}, period: april, day: testToday);
    await open(tester);
    await reachAndTap(tester, find.text('All bills'));
    await tapText(tester, 'Insurance');
    expect(find.textContaining('The goal pays ₹400.'), findsOneWidget);
    await tapText(tester, 'Goa: ₹12,000');
    await tapText(tester, 'Goa: ₹12,000');
    expect(find.textContaining('The goal pays ₹400.'), findsNothing);
    await tapText(tester, 'Save');
    expect((await view(id)).balance, 0);
    expect(await left(), 6000000 - 1160000);
  });

  testWidgets('correcting a refunded purchase keeps what the goal paid', (
    tester,
  ) async {
    final id = await trip(opening: 700000);
    Future<String> buy(int amount, int fromGoal) => ledger.addEntry(
      amount: amount,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
      goalId: id,
      fromGoal: fromGoal,
      note: 'Bought $amount',
    );
    final first = await buy(1000000, 700000);
    await ledger.saveMoneyBack(
      expenseId: first,
      amount: 500000,
      day: testToday,
      calendar: calendar,
    );
    await buy(500000, 500000);
    expect(await left(), 5700000);
    await open(tester);
    expect(find.textContaining('₹5,000 into a goal'), findsOneWidget);
    await reachAndTap(tester, find.textContaining('₹7,000 from a goal'));
    // 10,000 becomes 10,001.
    // As high as a phone again, or the keys would not be where they are.
    tester.view.physicalSize = const Size(1080, 2400);
    await tester.pumpAndSettle();
    await showKeys(tester);
    await reachAndTap(
      tester,
      find
          .descendant(of: find.byType(Keypad), matching: find.byType(InkWell))
          .last,
    );
    await tester.tap(find.widgetWithText(InkWell, '1').last);
    await tester.pumpAndSettle();
    await tapText(tester, 'Save');
    expect((await view(id)).balance, 0);
    expect(await left(), 5700000 - 100);
  });

  testWidgets('a refund says that it goes back into the goal', (tester) async {
    final id = await trip(opening: 200000);
    await ledger.addEntry(
      amount: 300000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
      goalId: id,
      fromGoal: 200000,
      note: 'Bag',
    );
    await open(tester);
    await tapText(tester, 'Bag');
    await tapText(tester, 'Money back');
    expect(
      find.textContaining(
        '₹2,000 goes back into Goa, because that paid for it '
        'first.',
      ),
      findsOneWidget,
    );
    await type(tester, 'Amount', '1,500');
    expect(
      find.textContaining('What is left to spend stays the same.'),
      findsOneWidget,
    );
  });

  testWidgets('a leftover for a goal counts towards its month', (tester) async {
    await ledger.setSalary(1000000, period: march, onlyThisMonth: false);
    await ledger.setSalary(1000000, period: april, onlyThisMonth: false);
    await ledger.addFixed(
      period: march,
      calendar: calendar,
      name: 'Rent',
      planned: 700000,
      categoryId: 'builtin-home',
    );
    final id = await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 9000000,
      monthly: 500000,
    );
    await goals.setMonthlyAmount(500000, period: april);
    await open(tester);
    await tapText(tester, 'Set up April');
    await tapText(tester, 'Put it into Goa');
    // 3,000 is there already, so 2,000 more completes the 5,000.
    expect(find.text('Set aside ₹2,000'), findsOneWidget);
    await tapText(tester, 'Start April');
    expect((await view(id)).balance, 500000);
    expect(await left(), 100000);
  });

  testWidgets('nothing is set aside before the month begins', (tester) async {
    await ledger.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 700000,
      categoryId: 'builtin-home',
    );
    await trip();
    await goals.setMonthlyAmount(500000, period: april);
    await open(tester);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Set up May');
    expect(find.textContaining('Set aside'), findsNothing);
  });

  testWidgets('money kept for a bill of a later month is still in hand', (
    tester,
  ) async {
    await ledger.setSalaryState(SalaryState.received, period: april);
    final id = await trip(opening: 1200000);
    await ledger.addFixed(
      period: calendar.after(april),
      calendar: calendar,
      name: 'Insurance',
      planned: 1200000,
      categoryId: 'builtin-home',
      goalId: id,
      fromGoal: 1200000,
    );
    await open(tester);
    await tapText(tester, 'Left to spend');
    await tapText(tester, 'Check against what you have');
    await type(tester, 'Money you have', '72,000');
    await tapText(tester, 'This includes the ₹12,000 I have for goals');
    expect(find.text('That matches exactly.'), findsOneWidget);
  });

  testWidgets('other money counts, also without a salary', (tester) async {
    await ledger.setSalaryState(SalaryState.late, period: april);
    await ledger.addEntry(
      kind: EntryKind.income,
      amount: 600000,
      day: testToday,
      calendar: calendar,
    );
    await trip();
    await goals.setMonthlyAmount(1000000, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    expect(find.textContaining('missing or marked as late'), findsNothing);
    expect(
      find.textContaining('After bills, only ₹6,000 is left'),
      findsOneWidget,
    );
    expect(find.text('Set aside ₹6,000'), findsOneWidget);
  });

  testWidgets('a goal that takes a lifetime is described as that', (
    tester,
  ) async {
    await goals.add(
      name: 'House',
      type: GoalType.want,
      target: 500000000,
      monthly: 500000,
    );
    await goals.setMonthlyAmount(1000000, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    const text = 'At this pace it takes more than 50 years.';
    expect(find.text(text), findsOneWidget);
    await tapText(tester, 'House');
    await choose(tester, 'Edit goal');
    expect(find.text(text), findsNWidgets(2));
  });

  testWidgets('correcting a small mistake does not empty the goal', (
    tester,
  ) async {
    final id = await trip(opening: 30000);
    await ledger.addEntry(
      amount: 10000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
      goalId: id,
      fromGoal: 3000,
      note: 'Bag',
    );
    await open(tester);
    await tapText(tester, 'Bag');
    // 100 becomes 1,001.
    await showKeys(tester);
    for (final key in ['1', '0', '0', '1']) {
      await tester.tap(find.widgetWithText(InkWell, key).last);
      await tester.pumpAndSettle();
    }
    await tapText(tester, 'Save');
    expect((await view(id)).balance, 27000);
    expect(await left(), 6000000 - 100100 + 3000);
  });

  testWidgets('each refund names its own part of the goal', (tester) async {
    final id = await trip(opening: 60000);
    final bag = await ledger.addEntry(
      amount: 100000,
      day: Day(2027, 4, 2),
      calendar: calendar,
      categoryId: 'builtin-fun',
      goalId: id,
      fromGoal: 60000,
      note: 'Bag',
    );
    for (final day in [10, 12]) {
      await ledger.saveMoneyBack(
        expenseId: bag,
        amount: 50000,
        day: Day(2027, 4, day),
        calendar: calendar,
      );
    }
    await open(tester);
    await reachAndTap(tester, find.textContaining('₹500 into a goal'));
    expect(find.textContaining('₹500 goes back into Goa'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.textContaining('₹100 into a goal'));
    expect(find.textContaining('₹100 goes back into Goa'), findsOneWidget);
  });

  testWidgets('a leftover that changed is not put into a goal twice', (
    tester,
  ) async {
    await ledger.setSalary(1000000, period: march, onlyThisMonth: false);
    await ledger.addFixed(
      period: march,
      calendar: calendar,
      name: 'Rent',
      planned: 700000,
      categoryId: 'builtin-home',
    );
    final id = await trip();
    await ledger.decideCarry(
      april,
      decidedOn: 250000,
      carryIn: 250000,
      toGoal: id,
      today: testToday,
    );
    await open(tester);
    await tapText(tester, 'Set up April');
    expect(find.text('Bring it into April'), findsOneWidget);
    expect(find.text('Put it into Goa'), findsNothing);
  });

  testWidgets('another amount a month is tried out before it is saved', (
    tester,
  ) async {
    // 24,000 in three months.
    final id = await trip(target: 2400000);
    await goals.setMonthlyAmount(2000000, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    Future<void> press(String tip) => reachAndTap(tester, find.byTooltip(tip));
    Finder pace(String amount) => find.descendant(
      of: find.byType(AmountStepper),
      matching: find.text(amount),
    );
    expect(pace('₹8,000'), findsOneWidget);
    expect(find.text('Ready in June 2027'), findsOneWidget);
    // Any less would be too late.
    await press('Less each month');
    expect(pace('₹8,000'), findsOneWidget);

    for (var i = 0; i < 6; i++) {
      await press('More each month');
    }
    expect(pace('₹12,000'), findsOneWidget);
    expect(find.text('Ready in May 2027'), findsOneWidget);
    expect((await view(id)).goal.monthly, isNull);
    await tapText(tester, 'Cancel');
    expect(pace('₹8,000'), findsOneWidget);

    await press('More each month');
    // The page offers one thing at a time.
    expect(find.text('Set aside ₹8,000'), findsNothing);
    final save = tester.getCenter(find.text('Save ₹8,500'));
    await tester.tapAt(save);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(save);
    await tester.pumpAndSettle();
    // The second tap did not open what took the place of Save.
    expect(find.byType(AmountStepper), findsOneWidget);
    expect(find.byType(TextFormField), findsNothing);
    var goal = (await view(id)).goal;
    expect((goal.monthly, goal.date), (850000, Day(2027, 6, 20)));
    expect(find.text('Set aside ₹8,500'), findsOneWidget);
    // The message can still be there after the goal was edited.
    await goals.update(
      id,
      name: goal.name,
      type: goal.type,
      target: 3000000,
      opening: goal.opening,
      date: goal.date,
      monthly: goal.monthly,
      repeatMonths: goal.repeatMonths,
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Undo');
    goal = (await view(id)).goal;
    expect((goal.monthly, goal.target), (null, 3000000));
  });

  testWidgets('changing the name of a goal keeps its faster pace', (
    tester,
  ) async {
    final id = await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 2400000,
      date: Day(2027, 6, 20),
      monthly: 1200000,
    );
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    await choose(tester, 'Edit goal');
    await type(tester, 'Name', 'Goa in June');
    await tapText(tester, 'Save');
    final goal = (await view(id)).goal;
    expect((goal.name, goal.monthly), ('Goa in June', 1200000));
    expect(goal.date, Day(2027, 6, 20));
  });

  testWidgets('money set aside is taken out of the history after asking', (
    tester,
  ) async {
    final id = await trip();
    await goals.setAside({id: 700000}, period: april, day: testToday);
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    await tapText(tester, '+₹7,000');
    await tapText(tester, 'Close');
    expect((await view(id)).balance, 700000);
    await tapText(tester, '+₹7,000');
    await tapText(tester, 'Delete');
    expect((await view(id)).balance, 0);
    await tapText(tester, 'Undo');
    expect((await view(id)).balance, 700000);
  });

  testWidgets('a paused goal waits until it is resumed', (tester) async {
    final id = await trip();
    await goals.setMonthlyAmount(1000000, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    await choose(tester, 'Pause this goal');
    expect((await view(id)).goal.state, GoalState.paused);
    expect(find.text('No money is planned for it.'), findsOneWidget);
    expect(find.byType(AmountStepper), findsNothing);
    await tapText(tester, 'Resume this goal');
    expect((await view(id)).goal.state, GoalState.active);
    expect(find.byType(AmountStepper), findsOneWidget);
  });

  testWidgets('finished goals are folded away', (tester) async {
    final id = await trip(opening: 3000000);
    await goals.setState(id, GoalState.done);
    await open(tester);
    await tapText(tester, 'Plan');
    expect(find.text('Goa'), findsNothing);
    await tapText(tester, '1 finished goal');
    await tapText(tester, 'Goa');
    expect(find.byType(AmountStepper), findsNothing);
    final button = find.text('Take out the remaining ₹30,000');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect((await view(id)).balance, 0);
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Undo');
    expect((await view(id)).balance, 3000000);
  });

  testWidgets('a goal is given its amount, and gives it back', (tester) async {
    final id = await trip();
    await goals.setMonthlyAmount(2000000, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    await tapText(tester, 'Set aside ₹10,000');
    expect(find.text('Left to spend after this: ₹50,000'), findsOneWidget);
    // The button always says what it will do.
    await type(tester, 'Amount', '2,500');
    await tapText(tester, 'Set aside ₹2,500');
    expect((await view(id)).balance, 250000);

    await tapText(tester, 'Take out');
    await type(tester, 'Amount', '3,000');
    await tapText(tester, 'Take out ₹3,000');
    expect(find.text('There is not that much in the goal.'), findsOneWidget);
    await type(tester, 'Amount', '1,000');
    await tapText(tester, 'Take out ₹1,000');
    expect((await view(id)).balance, 150000);
  });

  testWidgets('without a salary a goal does not ask for another amount', (
    tester,
  ) async {
    await trip();
    await goals.setMonthlyAmount(1500000, period: april);
    await ledger.setSalaryState(SalaryState.late, period: april);
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    expect(find.text('Ready in June 2027'), findsOneWidget);
    expect(find.text('Choose an amount'), findsNothing);
  });

  group('a yearly cost', () {
    setUp(
      () => ledger.addEntry(
        amount: 1420000,
        day: Day(2026, 5, 31),
        calendar: calendar,
        categoryId: 'builtin-transport',
        note: 'Car insurance',
      ),
    );

    testWidgets('becomes a goal only when that is saved', (tester) async {
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Save for it');
      expect(find.text('Car insurance'), findsOneWidget);
      expect(find.text('14,200'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(await goals.all(april), isEmpty);
      expect(find.text('Save for it'), findsOneWidget);

      await tapText(tester, 'Save for it');
      await reachAndTap(tester, find.text('Every year'));
      await tapText(tester, 'Every 6 months');
      // Half a year after it was paid has gone by, so it is a whole one.
      expect(find.text('31 May 2027'), findsOneWidget);
      await tapText(tester, 'Save');
      final goal = (await goals.all(april)).single.goal;
      expect(
        (goal.name, goal.type, goal.target, goal.date),
        ('Car insurance', GoalType.yearly, 1420000, Day(2027, 5, 31)),
      );
      expect((goal.repeatMonths, goal.dueDay), (6, 31));
      expect(find.text('Save for it'), findsNothing);
    });

    testWidgets('is asked about on Month until it is a goal', (tester) async {
      await ledger.addEntry(
        amount: 1420000,
        day: Day(2027, 4, 10),
        calendar: calendar,
        categoryId: 'builtin-transport',
        note: 'Bike insurance',
      );
      await open(tester);
      // A question that has just appeared ignores taps at first.
      await tester.pump(const Duration(milliseconds: 300));
      await tapText(tester, 'Save for it');
      expect(find.text('10 Apr 2028'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Save for it'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 300));
      await tapText(tester, 'Save for it');
      await tapText(tester, 'Save');
      final goal = (await goals.all(april)).single.goal;
      expect((goal.name, goal.target), ('Bike insurance', 1420000));
      expect(find.text('Save for it'), findsNothing);
    });

    testWidgets('moves its date with how often it comes', (tester) async {
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Save for it');
      await reachAndTap(tester, find.text('Every year'));
      await tapText(tester, 'Every 2 years');
      expect(find.text('31 May 2028'), findsOneWidget);
    });

    testWidgets('is not asked about again after a No, or at all', (
      tester,
    ) async {
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Stop these');
      expect(find.text('Save for it'), findsNothing);
      await tapText(tester, 'Undo');
      expect(find.text('Save for it'), findsOneWidget);
      await tapText(tester, 'Not this year');
      expect(find.text('Save for it'), findsNothing);
      expect(await goals.all(april), isEmpty);
    });
  });

  testWidgets('hidden amounts stay hidden on the plan and in a goal', (
    tester,
  ) async {
    final id = await trip(opening: 600000);
    await phone();
    await goals.setMonthlyAmount(1200000, period: april);
    await goals.setAside({id: 123400}, period: april, day: testToday);
    await SettingsStore(db).setHideAmounts(true);
    await open(tester);
    await tapText(tester, 'Plan');
    expect(find.textContaining('₹'), findsNothing);
    await tapText(tester, 'Goa');
    expect(find.textContaining('₹'), findsNothing);
  });

  for (final (name, size) in [
    ('a small phone', const Size(840, 1680)),
    ('landscape', const Size(1890, 945)),
    ('a tablet', const Size(2890, 2100)),
  ]) {
    testWidgets('long names and large amounts fit on $name', (tester) async {
      for (final date in [null, Day(2027, 8, 10)]) {
        await goals.add(
          name: 'A house with a garden for the family',
          type: GoalType.want,
          target: 1234567890,
          opening: 123456789,
          date: date,
          monthly: date == null ? 12345678 : null,
        );
      }
      await goals.setMonthlyAmount(123456789, period: april);
      await pumpApp(tester, DatabaseOpened(db, isNew: false), size: size);
      await tapText(tester, 'Plan');
      await reachAndTap(
        tester,
        find.text('A house with a garden for the family').first,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(AmountStepper, skipOffstage: false), findsOneWidget);
    });
  }

  testWidgets('hidden amounts are not filled in to be set aside', (
    tester,
  ) async {
    await trip();
    await goals.setMonthlyAmount(1000000, period: april);
    await SettingsStore(db).setHideAmounts(true);
    await open(tester);
    await reachAndTap(tester, find.textContaining(' for goals'));
    expect(find.text('Set aside for goals'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('a goal says how to spend it only while it holds money', (
    tester,
  ) async {
    const how = 'Choose "Pay from a goal" when you spend it.';
    final id = await trip();
    final target = (await view(id)).goal.target;
    await goals.setAside({id: target}, period: april, day: testToday);
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Goa');
    expect(find.text(how, skipOffstage: false), findsOneWidget);
    await ledger.addEntry(
      amount: target,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
      goalId: id,
      fromGoal: target,
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved in full', skipOffstage: false), findsWidgets);
    expect(find.text(how, skipOffstage: false), findsNothing);
  });

  testWidgets('hidden amounts give away neither an overspend nor the salary', (
    tester,
  ) async {
    await trip(opening: 2000000);
    await ledger.addEntry(
      amount: 6543200,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
    await goals.setLimits({'need': 3000000}, period: april);
    await SettingsStore(db).setHideAmounts(true);
    await open(tester);
    await tapText(tester, 'Cover this from a goal');
    expect(find.textContaining('5,432'), findsNothing);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      isEmpty,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tapText(tester, 'Plan');
    await reachAndTap(tester, link('Change limits'));
    // What is changed here has to be seen, but not next to its share.
    expect(find.text('30,000'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(find.text('50/30/20'), findsNothing);
  });

  group('on the day of a balance check', () {
    Future<void> check(int inHand) async {
      await ledger.setSalaryState(SalaryState.received, period: april);
      await ledger.checkBalance(period: april, day: testToday, inHand: inHand);
    }

    const question = 'Did you move this money before your balance check?';

    Future<void> putAside(WidgetTester tester) async {
      await reachAndTap(tester, find.textContaining('Set aside').last);
      await type(tester, 'Amount', '5,000');
      await tapText(tester, 'Set aside ₹5,000');
    }

    for (final (answer, expected) in [
      ('Yes, before', 5500000),
      ('No, after', 5000000),
    ]) {
      testWidgets('money for a goal: $answer', (tester) async {
        final id = await trip();
        await goals.setMonthlyAmount(2000000, period: april);
        await check(5500000);
        await open(tester);
        await tapText(tester, 'Plan');
        await tapText(tester, 'Goa');
        await putAside(tester);
        expect(find.text(question), findsOneWidget);
        // Closed without an answer, nothing is saved.
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect((await view(id)).balance, 0);
        await tapText(tester, 'Set aside ₹5,000');
        await tapText(tester, answer);
        expect((await view(id)).balance, 500000);
        expect(await left(), expected);
        await tapText(tester, 'Undo');
        expect((await view(id)).balance, 0);
        expect(await left(), 5500000);
      });
    }

    testWidgets('no question when nothing was missing', (tester) async {
      final id = await trip();
      await goals.setMonthlyAmount(2000000, period: april);
      await check(6000000);
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Goa');
      await putAside(tester);
      expect(find.text(question), findsNothing);
      expect((await view(id)).balance, 500000);
      expect(await left(), 5500000);
    });

    testWidgets('money back from a goal that ends', (tester) async {
      final id = await trip(opening: 700000);
      // It was in hand already.
      await check(6700000);
      await open(tester);
      expect(await left(), 6700000);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Goa');
      await choose(tester, 'End this goal');
      await tapText(tester, 'Back into this month');
      expect(find.text(question), findsOneWidget);
      await tapText(tester, 'Yes, before');
      expect((await view(id)).goal.state, GoalState.done);
      expect(await left(), 6700000);
    });

    testWidgets('a leftover for a goal', (tester) async {
      await ledger.setSalary(6000000, period: march, onlyThisMonth: false);
      await ledger.addEntry(
        amount: 5800000,
        day: march.start,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      final id = await trip();
      // The leftover had gone to the goal before.
      await check(6000000);
      final data = await ledger.month(april, calendar);
      expect(data.undecidedCarry(testToday), 200000);
      await open(tester);
      expect(await left(), 6000000);
      await reachAndTap(tester, find.textContaining('left over'));
      await tapText(tester, 'Put it into Goa');
      expect(find.text(question), findsOneWidget);
      await tapText(tester, 'Yes, before');
      expect((await view(id)).balance, 200000);
      expect(await left(), 6000000);
    });

    testWidgets('money set aside while a month is set up', (tester) async {
      await ledger.setSalary(6000000, period: march, onlyThisMonth: false);
      final rent = await ledger.addFixed(
        period: march,
        calendar: calendar,
        name: 'Rent',
        planned: 4000000,
        categoryId: 'builtin-home',
      );
      await ledger.markPaid(rent);
      // So that nothing is left over to decide about.
      await ledger.addEntry(
        amount: 2000000,
        day: march.start,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      final id = await trip();
      await goals.setMonthlyAmount(1000000, period: april);
      await check(5000000);
      await open(tester);
      await tapText(tester, 'Set up April');
      expect(find.text('Set aside ₹10,000'), findsOneWidget);
      await tapText(tester, 'Start April');
      expect(find.text(question), findsOneWidget);
      // Closed without an answer, the month can still be started.
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect((await view(id)).balance, 0);
      await tapText(tester, 'Start April');
      await tapText(tester, 'Yes, before');
      expect((await view(id)).balance, 1000000);
      expect(await left(), 1000000);
    });
  });
}
