import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/ui/coming_up.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/lamp.dart';
import 'package:spendlight/ui/suggestion_card.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// What only the Month page itself decides: its suggestions, the outlook, the
/// tiles of what is coming up, and its order.
void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
  });

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(1080, 2400),
  }) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      textScale: textScale,
      size: size,
    );
    // A question that has just appeared ignores taps at first.
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<String> bill(String name, int amount, {int? day, Period? month}) =>
      store.addFixed(
        period: month ?? april,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-utilities',
        dueDay: day,
      );

  Future<String> spend(int amount, Day day, {String note = ''}) =>
      store.addEntry(
        amount: amount,
        day: day,
        calendar: calendar,
        categoryId: 'builtin-groceries',
        note: note,
      );

  /// Four months with a salary and spending all through them. Nothing is left to
  /// decide about March.
  Future<void> fillPast({bool hasGroceries = false}) async {
    for (var back = 4; back >= 1; back--) {
      final month = calendar.step(april, -back);
      if (back == 4) {
        await store.setSalary(6000000, period: month, onlyThisMonth: false);
      }
      await bill('Rent', 3000000, month: month);
      for (var day = 1; day <= 28; day += 3) {
        await spend(80000 + back * 9000, month.start.addDays(day - 1));
      }
      if (hasGroceries) {
        await spend(245000, month.start.addDays(2), note: 'Monthly shop');
      }
    }
    final data = await store.month(april, calendar);
    await store.decideCarry(
      april,
      decidedOn: data.undecidedCarry(testToday)!,
      carryIn: 0,
      today: testToday,
    );
    await bill('Rent', 3000000);
    if (hasGroceries) {
      await spend(245000, Day(2027, 4, 3), note: 'Monthly shop');
    }
    await spend(9000, testToday, note: 'Coffee');
  }

  Future<List<FixedItemRow>> bills() async =>
      (await store.month(april, calendar)).fixed;

  group('the outlook', () {
    testWidgets('stands below the cards, explains itself and can be stopped', (
      tester,
    ) async {
      await fillPast();
      await open(tester);
      expect(find.byType(SuggestionCard), findsNothing);
      await reach(tester, find.text('If it goes like your last 4 months'));
      await tester.tap(find.textContaining('left at the end'));
      await tester.pumpAndSettle();
      expect(find.text('How the month may end'), findsOneWidget);
      expect(find.textContaining('In the last 19 days'), findsOneWidget);
      await expectAccessible(tester);

      await tester.tap(find.text('Stop showing this'));
      await tester.pumpAndSettle();
      expect(find.textContaining('If it goes like'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      await reach(tester, find.textContaining('If it goes like'));
    });

    testWidgets('waits while there is a question', (tester) async {
      await fillPast(hasGroceries: true);
      await open(tester);
      expect(find.byType(SuggestionCard), findsOneWidget);
      expect(find.textContaining('If it goes like'), findsNothing);
    });
  });

  group('the question', () {
    testWidgets('makes a bill, with Undo', (tester) async {
      await fillPast(hasGroceries: true);
      await open(tester);
      expect(find.textContaining('Monthly shop, about ₹2,450'), findsOneWidget);
      await tester.tap(find.text('Make it a bill'));
      await tester.pumpAndSettle();
      expect(find.byType(SuggestionCard), findsNothing);
      expect((await bills()).map((b) => b.name), contains('Monthly shop'));

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(
        (await bills()).map((b) => b.name),
        isNot(contains('Monthly shop')),
      );
    });

    testWidgets('goes after No, and nothing is changed', (tester) async {
      await fillPast(hasGroceries: true);
      await open(tester);
      final before = await db.select(db.entries).get();
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(find.byType(SuggestionCard), findsNothing);
      expect(await db.select(db.entries).get(), before);
      final choices = await SettingsStore(db).suggestions();
      expect(choices.answeredOn, testToday);
    });

    testWidgets('comes back when "Stop these" is undone', (tester) async {
      await fillPast(hasGroceries: true);
      await open(tester);
      await tester.tap(find.text('Stop these'));
      await tester.pumpAndSettle();
      expect(find.byType(SuggestionCard), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.byType(SuggestionCard), findsOneWidget);
    });

    testWidgets('counts a bill once', (tester) async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      await bill('Internet', 100000, day: 12);
      await spend(100000, testToday, note: 'Internet');
      await open(tester);
      expect(findLeft('₹58,000'), findsOneWidget);
      await tester.tap(find.text('Yes, same payment'));
      await tester.pumpAndSettle();
      expect(findLeft('₹59,000'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(findLeft('₹58,000'), findsOneWidget);
    });

    testWidgets('says so when the answer could not be saved', (tester) async {
      await fillPast(hasGroceries: true);
      await open(tester);
      await db.customStatement(
        'CREATE TRIGGER full BEFORE INSERT ON settings '
        "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
      );
      await db.customStatement(
        'CREATE TRIGGER full2 BEFORE UPDATE ON settings '
        "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
      );
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(find.textContaining('could not be saved'), findsOneWidget);
    });

    testWidgets('never appears under a finger', (tester) async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      await bill('Internet', 100000, day: 12);
      await open(tester);
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Coming up').first),
      );
      await spend(100000, testToday, note: 'Internet');
      // Time enough for past expenses to be read again.
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(SuggestionCard), findsNothing);
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(SuggestionCard), findsOneWidget);
      // What is tapped right then was meant for something else.
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(find.byType(SuggestionCard), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      expect(find.byType(SuggestionCard), findsNothing);
    });
  });

  group('what is coming up', () {
    testWidgets('the salary is in with one tap, and can be undone', (
      tester,
    ) async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      await bill('Internet', 100000, day: 15);
      await open(tester);
      Future<SalaryState> state() async =>
          (await store.month(april, calendar)).salaryState;
      await tester.tap(find.bySemanticsLabel('My salary has arrived'));
      await tester.pumpAndSettle();
      expect(await state(), SalaryState.received);
      expect(find.text('Not in yet'), findsNothing);
      expect(find.text('Internet'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await state(), SalaryState.expected);
      expect(find.text('Not in yet'), findsOneWidget);
    });

    testWidgets('a paid bill folds away, and the rest moves up', (
      tester,
    ) async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      await store.setSalaryState(SalaryState.received, period: april);
      await bill('Internet', 100000, day: 15);
      await bill('Power', 200000, day: 18);
      await open(tester);
      final first = tester.getTopLeft(find.text('Internet'));
      await tester.tap(find.bySemanticsLabel('Mark Internet as paid'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Internet'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Internet'), findsNothing);
      expect(tester.getTopLeft(find.text('Power')), first);
      expect(find.text('₹2,000 to pay'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 600));
      await reachAndTap(tester, find.bySemanticsLabel('Mark Power as paid'));
      expect(find.byType(ComingUpTile), findsNothing);
      expect(find.text('Everything is paid.'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('Power'), findsOneWidget);
    });

    testWidgets('a bill has the icon of its name, as on Bills', (tester) async {
      await fillPast();
      await bill('Internet', 100000, day: 15);
      await open(tester);
      expect(
        find.descendant(
          of: find.widgetWithText(ComingUpTile, 'Internet'),
          matching: find.byWidgetPredicate(
            (w) => w is IconTile && w.icon == AppIcon.wifi,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a bill that could not be saved stays', (tester) async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      await bill('Internet', 100000, day: 15);
      await open(tester);
      await db.customStatement(
        'CREATE TRIGGER full BEFORE UPDATE ON fixed_items '
        "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
      );
      await tapTile(tester, find.bySemanticsLabel('Mark Internet as paid'));
      await tester.pumpAndSettle();
      expect(find.textContaining('could not be saved'), findsOneWidget);
      expect(find.bySemanticsLabel('Mark Internet as paid'), findsOneWidget);
    });

    testWidgets('large text shows three bills and how many more there are', (
      tester,
    ) async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      for (var day = 1; day <= 5; day++) {
        await bill('Bill $day', 100000, day: day);
      }
      await open(tester, textScale: 2, size: const Size(1080, 9000));
      expect(find.text('Bill 3'), findsOneWidget);
      expect(find.text('Bill 4'), findsNothing);
      expect(find.text('2 more to pay'), findsOneWidget);
    });
  });

  testWidgets('how it goes is said in a few words, but not in the first week', (
    tester,
  ) async {
    await store.setSalary(3000000, period: april, onlyThisMonth: false);
    await spend(100000, Day(2027, 4, 8));
    await open(tester);
    expect(find.textContaining(' plan'), findsNothing);
    await spend(100000, Day(2027, 4, 1));
    await tester.pumpAndSettle();
    // Twelve of thirty days are 12,000.
    expect(find.text('₹10,000 under plan'), findsOneWidget);
    await spend(1500000, Day(2027, 4, 2));
    await tester.pumpAndSettle();
    expect(find.text('₹5,000 over plan'), findsOneWidget);
  });

  testWidgets('what is below stays where it is from month to month', (
    tester,
  ) async {
    await fillPast();
    await spend(100000, Day(2027, 4, 1));
    await open(tester);
    expect(find.textContaining(' plan'), findsOneWidget);
    double bottom() => tester.getBottomLeft(find.byType(Lamp)).dy;
    final before = bottom();
    for (final way in ['Previous month', 'Previous month']) {
      await tester.tap(find.byTooltip(way));
      await tester.pumpAndSettle();
      expect(bottom(), before);
    }
  });

  testWidgets('nothing is said to be left before a month is set up', (
    tester,
  ) async {
    final march = calendar.before(april);
    await store.setSalary(6000000, period: march, onlyThisMonth: false);
    await bill('Rent', 3000000, month: march);
    await spend(12300, testToday);
    await open(tester);
    expect(find.byType(Lamp), findsOneWidget);
    expect(find.byType(FoldedLamp), findsNothing);
    expect(find.text('Set up April'), findsOneWidget);
    expect(find.text('₹123 spent so far'), findsOneWidget);
    expect(find.textContaining('a day for'), findsNothing);
  });

  testWidgets('a row leads to setting aside until the goals are hidden', (
    tester,
  ) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    final goals = GoalStore(db);
    final trip = await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 3000000,
      date: Day(2027, 6, 20),
    );
    await goals.setMonthlyAmount(1000000, period: april);
    await open(tester);
    await reachAndTap(tester, find.text('Set aside ₹10,000 for goals'));
    expect(find.text('Set aside for goals'), findsWidgets);
    Navigator.of(tester.element(find.text('Set aside for goals').last)).pop();
    await tester.pumpAndSettle();
    // Once a part is set aside, it is about the rest.
    await goals.setAside({trip: 400000}, period: april, day: testToday);
    await tester.pumpAndSettle();
    expect(find.text('Set aside ₹6,000 for goals'), findsOneWidget);

    await SettingsStore(db).changeMonthLayout(
      (layout) => layout.showing(MonthSection.goals, isShown: false),
    );
    await tester.pumpAndSettle();
    expect(find.text('Set aside ₹6,000 for goals'), findsNothing);
  });

  /// Something to decide, a long name and an amount of ten lakh and more.
  Future<void> fillFull() async {
    await fillPast();
    await store.decideCarry(april, decidedOn: null, carryIn: 0);
    await bill('Internet and television for the whole house', 123456789);
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('all of it can be read and pressed at text size $scale', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await fillFull();
      await open(tester, textScale: scale, size: const Size(840, 9000));
      expect(tester.takeException(), isNull);
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('a month without a lamp can follow while scrolled down', (
    tester,
  ) async {
    await fillPast();
    await open(tester);
    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
    page.position.jumpTo(300);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Set up May'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(FoldedLamp, skipOffstage: false), findsOneWidget);
  });

  testWidgets('a long month keeps its name on one line', (tester) async {
    final handle = tester.ensureSemantics();
    await fillPast();
    await open(tester, size: const Size(840, 1680));
    final top = tester.getTopLeft(find.byType(Lamp)).dy;
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Sept 2026'), findsOneWidget);
    // It is still read out in full.
    expect(find.bySemanticsLabel('September 2026'), findsOneWidget);
    expect(tester.getTopLeft(find.byType(Lamp)).dy, top);
    handle.dispose();
  });

  testWidgets('somewhat larger text leaves a tile readable', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await bill('Internet', 100000, day: 15);
    await open(tester, textScale: 1.3);
    Rect place(String text) => tester.getRect(find.text(text).last);
    expect(place('₹1,000').height, greaterThan(17));
    for (final (above, button) in [
      ('Not in yet', 'My salary has arrived'),
      ('15 Apr', 'Mark Internet as paid'),
    ]) {
      expect(
        place(above).right,
        lessThan(tester.getRect(find.bySemanticsLabel(button)).left),
      );
    }
  });

  testWidgets('a phone on its side shows what is left', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await bill('Internet', 100000, day: 15);
    await open(tester, size: const Size(1680, 945));
    // The camera is at one side.
    tester.view.padding = const FakeViewPadding(left: 105);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final amount = tester.getRect(findLeft('₹59,000'));
    expect(
      amount.bottom,
      lessThan(tester.getTopLeft(find.byTooltip('Add expense')).dy),
    );
    final left = tester.getTopLeft(findLeft('₹59,000')).dx;
    expect(left, greaterThan(40));
    expect(
      tester.getTopLeft(find.byTooltip('Previous month')).dx,
      greaterThanOrEqualTo(40),
    );
  });

  testWidgets('a row added further down is simply there', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    for (var i = 0; i < 40; i++) {
      await spend(1000, testToday, note: 'Tea $i');
    }
    await open(tester);
    await spend(5000, Day(2027, 4, 1), note: 'First');
    await tester.pumpAndSettle();
    expect(find.text('First'), findsNothing);
    final page = tester.state<ScrollableState>(find.byType(Scrollable).first);
    page.position.jumpTo(page.position.maxScrollExtent);
    await tester.pump();
    page.position.jumpTo(page.position.maxScrollExtent);
    await tester.pump();
    final row = find.ancestor(
      of: find.text('First'),
      matching: find.byType(SizeTransition),
    );
    expect(tester.getSize(row).height, greaterThan(50));
  });

  testWidgets('says so when "Not now" could not be saved', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    expect(find.text('Missed a few entries?'), findsOneWidget);
    await db.customStatement(
      'CREATE TRIGGER full BEFORE INSERT ON settings '
      "BEGIN SELECT RAISE(ABORT, 'disk full'); END",
    );
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(find.text('Missed a few entries?'), findsOneWidget);
  });

  for (final (scale, size) in [
    (1.0, const Size(840, 1680)),
    (2.0, const Size(840, 1680)),
    (1.0, const Size(1680, 945)),
  ]) {
    testWidgets('the bar covers nothing at the end: $scale on $size', (
      tester,
    ) async {
      await fillFull();
      await open(tester, textScale: scale, size: size);
      await tester.fling(
        find.byType(CustomScrollView).first,
        const Offset(0, -900),
        9000,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        tester.getBottomLeft(find.text('Arrange this page')).dy,
        lessThan(tester.getTopLeft(find.byTooltip('Add expense')).dy),
      );
    });
  }

  testWidgets('the shortcuts lead to people, loans and events', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    for (final (name, there) in [
      ('Split', 'Nothing lent, nothing borrowed'),
      ('Loans', 'Add a loan'),
      ('Events', 'Festivals and events'),
    ]) {
      await reachAndTap(tester, find.text(name));
      expect(tester.takeException(), isNull);
      expect(find.text(there), findsWidgets);
      Navigator.of(tester.element(find.byType(Text).last)).pop();
      await tester.pumpAndSettle();
    }
  });
}
