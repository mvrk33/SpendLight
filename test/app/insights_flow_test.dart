import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/insights/category_month_sheet.dart';
import 'package:spendlight/features/insights/insights_screen.dart';
import 'package:spendlight/features/month/months_sheet.dart';
import 'package:spendlight/ui/charts/chart_parts.dart';
import 'package:spendlight/ui/charts/day_by_day.dart';
import 'package:spendlight/ui/charts/money_ring.dart';
import 'package:spendlight/ui/charts/six_months.dart';
import 'package:spendlight/ui/list_row.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);

final _page = find.descendant(
  of: find.byType(InsightsScreen),
  matching: find.byType(CustomScrollView),
);

bool isOff(WidgetTester tester, String tip) =>
    tester
        .widget<IconButton>(
          find.ancestor(
            of: find.byTooltip(tip),
            matching: find.byType(IconButton),
          ),
        )
        .onPressed ==
    null;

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
    await openInsights(tester);
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  Future<void> scroll(WidgetTester tester, [double by = -700]) async {
    await tester.drag(_page, Offset(0, by));
    await tester.pumpAndSettle();
  }

  /// Not the name of a tab.
  Finder category(String name) =>
      find.widgetWithText(ChartRow, name, skipOffstage: false);

  Future<void> rent(Period period) async {
    await store.addFixed(
      period: period,
      calendar: calendar,
      name: 'Rent',
      planned: 1000000,
      categoryId: 'builtin-home',
    );
    await store.startMonth(period: period, copy: const []);
  }

  Future<void> spend(int amount, Day day, [String category = 'groceries']) =>
      store.addEntry(
        amount: amount,
        day: day,
        calendar: calendar,
        categoryId: 'builtin-$category',
        note: 'On $day',
      );

  Future<void> fill() async {
    await rent(march);
    await rent(april);
    for (final day in [1, 8, 15, 22]) {
      await spend(50000, Day(2027, 3, day));
      await spend(20000, Day(2027, 3, day), 'fun');
    }
    await spend(90000, Day(2027, 4, 2));
    await spend(10000, Day(2027, 4, 12), 'fun');
  }

  testWidgets('with nothing saved there is nothing to show', (tester) async {
    await open(tester);
    expect(find.text('Nothing to compare yet'), findsOneWidget);
    expect(find.byTooltip('Previous month'), findsNothing);
  });

  testWidgets('categories, pace and months, in plain numbers', (tester) async {
    await fill();
    await open(tester);
    expect(find.text('Bills and spending, April so far'), findsOneWidget);
    expect(find.text('₹11,000'), findsOneWidget);
    for (final (name, amount) in [
      ('Home', '₹10,000'),
      ('Groceries', '₹900'),
      ('Fun', '₹100'),
    ]) {
      expect(
        find.descendant(of: category(name), matching: find.text(amount)),
        findsOneWidget,
      );
    }
    expect(find.text('Bills not paid yet, ₹10,000'), findsOneWidget);
    await scroll(tester, -400);
    // Eleven finished days of both months. Today does not count yet.
    expect(find.text('First 11 days: ₹900. March had ₹1,400.'), findsOneWidget);
    await scroll(tester, 3000);

    // Choosing a column chooses the month of the whole screen.
    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(RegExp('^April 2027, so far')),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel(RegExp('^March 2027')));
    await tester.pumpAndSettle();
    semantics.dispose();
    await scroll(tester, 2000);
    expect(find.text('Bills and spending, March 2027'), findsOneWidget);
    expect(find.text('₹12,800'), findsOneWidget);
    // Home stays where it was.
    await openMonth(tester);
    expect(find.text('April'), findsOneWidget);
  });

  testWidgets('a category opens what it is made of', (tester) async {
    await fill();
    await open(tester);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Groceries');
    expect(find.text('March 2027'), findsOneWidget);
    expect(find.text('₹2,000'), findsWidgets);
    expect(find.text('On 2027-03-08'), findsOneWidget);
    await tapText(tester, 'Open March');
    expect(find.text('Left at the end'), findsNothing);
    expect(find.text('March'), findsOneWidget);
    expect(find.text('Still open'), findsOneWidget);
  });

  testWidgets('a month with nothing in it says so', (tester) async {
    await rent(calendar.before(march));
    await rent(april);
    await open(tester);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing entered for March 2027.'), findsOneWidget);
    expect(find.byType(MoneyRing), findsNothing);
    expect(find.byType(SixMonths), findsOneWidget);
  });

  testWidgets('a category with very many expenses shows the first ones', (
    tester,
  ) async {
    for (var i = 0; i < 40; i++) {
      await spend(100 + i, april.start.addDays(i % 12), 'other');
    }
    await open(tester);
    unawaited(
      GoRouter.of(tester.element(find.byType(InsightsScreen)))
          .push('/insights/category/builtin-other'),
    );
    await tester.pumpAndSettle();
    final rows = find.descendant(
      of: find.byType(CategoryMonthSheet),
      matching: find.byType(ListRow),
    );
    expect(rows, findsNWidgets(20));
    await reachAndTap(tester, find.text('Show all 40'));
    expect(rows, findsNWidgets(40));
    expect(find.text('Show all 40'), findsNothing);
  });

  testWidgets('a category says when its bills are due', (tester) async {
    for (final day in [10, 15]) {
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Bill $day',
        planned: 100000,
        categoryId: 'builtin-utilities',
        dueDay: day,
      );
    }
    // Without a note there is only the day to tell it by.
    await store.addEntry(
      amount: 5000,
      day: Day(2027, 4, 9),
      calendar: calendar,
      categoryId: 'builtin-utilities',
    );
    await open(tester);
    await tapText(tester, 'Utilities');
    expect(find.text('Was due 10 Apr'), findsOneWidget);
    expect(find.text('Due 15 Apr'), findsOneWidget);
    expect(find.text('9 Apr'), findsOneWidget);
  });

  testWidgets('one month alone is no trend and no comparison', (tester) async {
    await rent(april);
    await spend(90000, Day(2027, 4, 2));
    await open(tester);
    await scroll(tester, -400);
    expect(find.text('So far: ₹900'), findsOneWidget);
    await scroll(tester);
    expect(
      find.text(
        'This becomes a chart once a second month has something in it.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('hidden amounts hide shapes and order as well', (tester) async {
    await fill();
    await SettingsStore(db).setHideAmounts(true);
    await open(tester);
    expect(find.byType(MoneyRing), findsNothing);
    expect(find.byType(DayByDay), findsNothing);
    expect(find.byType(SixMonths), findsNothing);
    expect(category('Home'), findsNothing);
    expect(find.textContaining('₹'), findsNothing);
    await tapText(tester, 'Show amounts');
    expect(find.byType(MoneyRing), findsOneWidget);
    expect(category('Home'), findsOneWidget);
  });

  testWidgets('tables say the same, and are remembered', (tester) async {
    await fill();
    await open(tester);
    expect(find.textContaining('91%'), findsOneWidget);
    await tapText(tester, 'Show tables instead of charts');
    await scroll(tester, 3000);
    expect(find.textContaining('91%'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('March: ₹700'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(InsightsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await scroll(tester);
    expect(find.text('March 2027'), findsWidgets);

    expect(
      await whilePumping(tester, SettingsStore(db).watchInsightTables().first),
      isTrue,
    );
  });

  testWidgets('with room beside the title, one button shows the tables', (
    tester,
  ) async {
    await fill();
    await open(tester, size: const Size(1400, 2400));
    await tester.tap(find.byTooltip('Show as tables'));
    await tester.pumpAndSettle();
    expect(find.textContaining('91%'), findsNothing);
    await tester.tap(find.byTooltip('Show as charts'));
    await tester.pumpAndSettle();
    expect(find.textContaining('91%'), findsOneWidget);
    await scroll(tester, -2000);
    expect(find.text('Show tables instead of charts'), findsNothing);
  });

  testWidgets('many small categories fold into one block', (tester) async {
    for (final (index, category)
        in (await db.select(db.categories).get()).indexed) {
      await store.addEntry(
        amount: 1000 * (index + 1),
        day: testToday,
        calendar: calendar,
        categoryId: category.id,
      );
    }
    await open(tester);
    expect(find.text('Groceries'), findsNothing);
    await reachAndTap(tester, find.textContaining(' more'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Groceries'));
    expect(find.text('Groceries'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('Insights is accessible at text size $scale', (tester) async {
      final handle = tester.ensureSemantics();
      await fill();
      // All of it at once. What is half behind the title counts as too small.
      await open(tester, textScale: scale, size: const Size(1080, 9000));
      await expectAccessible(tester);
      await SettingsStore(db).setInsightTables(true);
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('far back, the chart stays and nothing before it is chosen', (
    tester,
  ) async {
    for (var back = 0; back < 8; back++) {
      await rent(calendar.step(april, -back));
    }
    await open(tester);
    for (var i = 0; i < 7; i++) {
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Bills and spending, September 2026'), findsOneWidget);
    expect(isOff(tester, 'Previous month'), isTrue);
    await scroll(tester);
    expect(find.text('Sept'), findsOneWidget);
    expect(find.textContaining('This becomes a chart'), findsNothing);
  });

  testWidgets('a month before the first one cannot be chosen', (tester) async {
    await fill();
    await open(tester);
    final semantics = tester.ensureSemantics();
    await scroll(tester, -900);
    await tester.tap(find.bySemanticsLabel(RegExp('^December 2026')));
    await tester.pumpAndSettle();
    await scroll(tester, 2000);
    expect(find.text('Bills and spending, April so far'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the sentence above the number opens all months', (tester) async {
    await fill();
    await open(tester);
    final sheet = find.byType(MonthsSheet);
    Finder cell(String month) => find.descendant(
      of: sheet,
      matching: find.ancestor(
        of: find.text(month),
        matching: find.byType(InkWell),
      ),
    );
    bool canChoose(String month) =>
        tester.widget<InkWell>(cell(month)).onTap != null;

    await tester.tap(find.text('Bills and spending, April so far'));
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);
    expect((canChoose('Mar'), canChoose('Apr')), (true, true));
    // Nothing was entered before March, and May is still to come.
    expect((canChoose('Feb'), canChoose('May')), (false, false));
    expect((isOff(tester, '2026'), isOff(tester, '2028')), (true, true));
    await tester.tap(cell('Feb'));
    await tester.pumpAndSettle();
    expect(sheet, findsOneWidget);

    await tester.tap(cell('Mar'));
    await tester.pumpAndSettle();
    expect(sheet, findsNothing);
    expect(find.text('Bills and spending, March 2027'), findsOneWidget);
    expect(find.text('₹12,800'), findsOneWidget);
  });

  testWidgets('a deleted expense can be brought back', (tester) async {
    await fill();
    await open(tester);
    await tapText(tester, 'Fun');
    await tapText(tester, 'On 2027-04-12');
    await tapText(tester, 'Delete');
    await tapText(tester, 'Undo');
    expect(find.text('Fun'), findsOneWidget);
  });

  testWidgets('a month with goal money alone says that it has no spending', (
    tester,
  ) async {
    final goals = GoalStore(db);
    final id = await goals.add(
      name: 'Goa',
      type: GoalType.trip,
      target: 100000,
    );
    await goals.setAside({id: 5000}, period: april, day: testToday);
    await open(tester);
    expect(find.text('No bills or spending in April.'), findsOneWidget);
  });
}
