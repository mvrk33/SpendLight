import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/entry/occasion_choice.dart';
import 'package:spendlight/ui/big_amount.dart';
import 'package:spendlight/ui/day_field.dart';
import 'package:spendlight/ui/keypad.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late GoalStore goals;
  late OccasionStore store;

  setUp(() async {
    db = memoryDatabase();
    ledger = LedgerStore(db);
    goals = GoalStore(db);
    store = OccasionStore(db);
    await ledger.setSalary(6000000, period: april, onlyThisMonth: false);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) =>
      pumpApp(tester, DatabaseOpened(db, isNew: false), textScale: textScale);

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

  Future<void> choose(WidgetTester tester, String text) async {
    await tester.tap(find.byTooltip('More').hitTestable().last);
    await tester.pumpAndSettle();
    await tapText(tester, text);
  }

  Future<void> typeAmount(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      await tester.tap(
        find.descendant(of: find.byType(Keypad), matching: find.text(key)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<String> diwali({Day? start, int planned = 500000}) => store.add(
    name: 'Diwali',
    kind: OccasionKind.festival,
    start: start ?? Day(2027, 4, 20),
    budget: 2000000,
    costs: [
      (name: 'Clothes', categoryId: 'builtin-shopping', planned: planned),
      (name: 'Sweets', categoryId: null, planned: 0),
    ],
  );

  /// From the Plan page, as somebody would.
  Future<void> openOccasion(WidgetTester tester, String name) async {
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, name);
  }

  Future<OccasionView> view(String id) async => (await store.one(id))!;
  Future<int> left() async =>
      (await ledger.month(april, calendar)).summary(testToday).left;

  testWidgets('a festival is planned from a list without any amounts', (
    tester,
  ) async {
    await open(tester);
    await tapText(tester, 'Plan');
    await tapText(tester, 'Plan a festival or a wedding');
    await tapText(tester, 'Diwali');
    await type(tester, 'Budget', '20,000');
    await tapText(tester, 'Crackers');
    await tapText(tester, 'Save');
    expect(find.text('Choose the day it begins.'), findsOneWidget);
    expect(await store.all(), isEmpty);
    await reachAndTap(tester, find.byType(DayField));
    await tapText(tester, '20');
    await tapText(tester, 'OK');
    await tapText(tester, 'Save');

    final made = (await store.all()).single;
    expect(made.row.startDay, Day(2027, 4, 20));
    expect(made.row.endDay, null);
    expect(made.name, 'Diwali');
    expect(made.row.budget, 2000000);
    expect(made.costs.map((c) => c.name), isNot(contains('Crackers')));
    expect(made.costs.map((c) => c.name), contains('Clothes'));
    expect(made.costs.every((c) => c.sum.planned == 0), isTrue);
    // Its page is open.
    expect(find.text('Spent so far'), findsOneWidget);
    expect(find.text('No amount yet'), findsWidgets);
    expect(await left(), 6000000);
  });

  testWidgets('an expense for one of the costs is added from the page', (
    tester,
  ) async {
    final id = await diwali();
    await openOccasion(tester, 'Diwali');
    await tester.tap(find.byTooltip('Add an expense for Clothes'));
    await tester.pumpAndSettle();
    expect(find.text('For Diwali: Clothes'), findsOneWidget);
    await typeAmount(tester, '3000');
    await tapText(tester, 'Shopping');

    expect(find.widgetWithText(BigAmount, '₹3,000'), findsOneWidget);
    expect(find.text('₹2,000 still open'), findsOneWidget);
    expect((await view(id)).costs.first.sum.spent, 300000);
    expect(await left(), 5700000);

    await tester.tap(find.bySemanticsLabel('Clothes: nothing more to pay'));
    await tester.pumpAndSettle();
    expect(find.text('₹2,000 less than planned'), findsOneWidget);
    await tapText(tester, 'Undo');
    expect(find.text('₹2,000 still open'), findsOneWidget);
    expect(await left(), 5700000);
  });

  testWidgets('the page for an expense only asks while one is near', (
    tester,
  ) async {
    final id = await diwali(start: Day(2027, 10, 29));
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    expect(find.byType(OccasionChoice), findsOneWidget);
    expect(find.text('For Diwali?'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await store.update(
      id,
      name: 'Diwali',
      kind: OccasionKind.festival,
      start: Day(2027, 4, 14),
      end: null,
      budget: null,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await typeAmount(tester, '250');
    await tapText(tester, 'For Diwali?');
    await tapText(tester, 'Sweets');
    expect(find.text('For Diwali: Sweets'), findsOneWidget);
    await tapText(tester, 'Groceries');
    expect((await view(id)).costs.last.sum.spent, 25000);
  });

  testWidgets('an expense joins later, and leaves again', (tester) async {
    final id = await diwali(start: Day(2027, 10, 29));
    final expense = await ledger.addEntry(
      amount: 40000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-shopping',
      note: 'Kurta',
    );
    await open(tester);
    await reachAndTap(tester, find.text('Kurta'));
    await tapText(tester, 'For Diwali?');
    await tapText(tester, 'Clothes');
    await tapText(tester, 'Save');
    expect((await view(id)).costs.first.sum.spent, 40000);

    await reachAndTap(tester, find.text('Kurta'));
    await tapText(tester, 'For Diwali: Clothes');
    await tapText(tester, 'Not for an event');
    await tapText(tester, 'Save');
    expect((await view(id)).sum.spent, 0);
    expect((await ledger.entry(expense))!.amount, 40000);
  });

  testWidgets('earlier expenses are picked, and Undo lets them go', (
    tester,
  ) async {
    final id = await diwali();
    for (final (amount, note, day) in [
      (90000, 'Lamps', Day(2027, 2, 3)),
      (70000, 'Rangoli', Day(2027, 3, 9)),
      (5000, 'Chai', testToday),
    ]) {
      await ledger.addEntry(
        amount: amount,
        day: day,
        calendar: calendar,
        categoryId: 'builtin-home',
        note: note,
      );
    }
    await openOccasion(tester, 'Diwali');
    await tapText(tester, 'Choose earlier ones');
    await tapText(tester, 'Lamps');
    await tapText(tester, 'Rangoli');
    await tapText(tester, 'Add 2 expenses');
    expect((await view(id)).sum.other, 160000);
    await tapText(tester, 'Undo');
    expect((await view(id)).sum.other, 0);
  });

  testWidgets('a goal is made for it and then pays', (tester) async {
    final id = await diwali();
    await openOccasion(tester, 'Diwali');
    await tapText(tester, 'Save up for it');
    await tapText(tester, 'Make a new goal');
    expect(find.text('20,000'), findsOneWidget);
    await tapText(tester, 'Save');
    final goalId = (await view(id)).goalId!;
    final goal = (await goals.one(goalId, april))!.goal;
    expect(
      (goal.name, goal.target, goal.date),
      ('Diwali', 2000000, Day(2027, 4, 20)),
    );

    // Nothing in it yet, so it is not offered as the one that pays.
    await tapText(tester, 'Add expense');
    expect(find.text('Paid from Diwali'), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await goals.setAside({goalId: 100000}, period: april, day: testToday);
    await tester.pumpAndSettle();
    final before = await left();
    await tapText(tester, 'Add expense');
    await typeAmount(tester, '1500');
    expect(find.text('Paid from Diwali'), findsOneWidget);
    await tapText(tester, 'Shopping');
    expect((await view(id)).sum.spent, 150000);
    expect(await left(), before - 50000);
  });

  testWidgets('it is finished with a summary, and the next one begins as '
      'a copy', (tester) async {
    final id = await diwali();
    await ledger.addEntry(
      amount: 620000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-shopping',
      occasion: (id: id, costId: (await view(id)).costs.first.id),
    );
    await openOccasion(tester, 'Diwali');
    await choose(tester, 'Finish this event');
    expect(find.text('₹13,800 under the budget'), findsOneWidget);
    expect(find.text('₹1,200 more than planned'), findsWidgets);
    await tapText(tester, 'Finish');
    expect((await view(id)).isDone, isTrue);
    expect(find.text('Finished'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
        .clearSnackBars();
    await tester.pumpAndSettle();
    await tapText(tester, 'Plan the next one');
    await tapText(tester, 'Save');
    final next = (await store.all()).first;
    expect(next.id, isNot(id));
    expect(next.row.startDay, Day(2028, 4, 20));
    expect(next.costs.first.lastTime, 620000);
    expect(find.text('Planned, ₹6,200 last time'), findsOneWidget);
  });

  testWidgets('removing it keeps the expenses, and Undo brings it back', (
    tester,
  ) async {
    final id = await diwali();
    final expense = await ledger.addEntry(
      amount: 1000,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-shopping',
      occasion: (id: id, costId: null),
    );
    await openOccasion(tester, 'Diwali');
    await choose(tester, 'Remove this event');
    expect(await store.one(id), null);
    expect(await ledger.entry(expense), isNotNull);
    await tapText(tester, 'Undo');
    expect((await view(id)).sum.spent, 1000);
  });

  testWidgets('hidden amounts stay hidden', (tester) async {
    final id = await diwali();
    await ledger.addEntry(
      amount: 123400,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-shopping',
      occasion: (id: id, costId: null),
    );
    await SettingsStore(db).setHideAmounts(true);
    await openOccasion(tester, 'Diwali');
    expect(find.textContaining('1,234'), findsNothing);
    expect(find.textContaining('20,000'), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('everything can be read and pressed at $scale', (tester) async {
      final id = await diwali();
      await ledger.addEntry(
        amount: 620000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-shopping',
        note: 'Saree',
        occasion: (id: id, costId: (await view(id)).costs.first.id),
      );
      await open(tester, textScale: scale);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Diwali');
      await expectAccessible(tester);
      await choose(tester, 'Finish this event');
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Clothes');
      await expectAccessible(tester);
    });
  }
}
