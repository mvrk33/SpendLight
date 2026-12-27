import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/insights/charts.dart';
import 'package:spendlight/features/insights/insights_screen.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      textScale: textScale,
    );
    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  Future<void> scroll(WidgetTester tester, [double by = -700]) async {
    await tester.drag(find.byType(ListView).last, Offset(0, by));
    await tester.pumpAndSettle();
  }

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
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.chevron_left),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets('categories, pace and months, in plain numbers', (tester) async {
    await fill();
    await open(tester);
    expect(
      find.text('₹11,000 in bills and spending, the most in Home: ₹10,000.'),
      findsOneWidget,
    );
    expect(
      find.text('This includes ₹10,000 of bills that are not paid yet.'),
      findsOneWidget,
    );
    expect(find.byType(ShareBar), findsNWidgets(3));
    await scroll(tester, -400);
    // Eleven finished days of both months. Today does not count yet.
    expect(find.text('First 11 days of April: ₹900'), findsOneWidget);
    expect(find.text('First 11 days of March: ₹1,400'), findsOneWidget);
    await scroll(tester);
    expect(find.text('April 2027, so far'), findsOneWidget);

    // Choosing a column chooses the month of the whole screen.
    final semantics = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp('^March 2027')));
    await tester.pumpAndSettle();
    semantics.dispose();
    await scroll(tester, 2000);
    expect(
      find.text('₹12,800 in bills and spending, the most in Home: ₹10,000.'),
      findsOneWidget,
    );
    // The Month screen stays where it was.
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(find.text('April 2027'), findsOneWidget);
  });

  testWidgets('a category opens what it is made of', (tester) async {
    await fill();
    await open(tester);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Groceries');
    expect(find.text('March 2027: ₹2,000'), findsOneWidget);
    expect(find.text('On 2027-03-08'), findsOneWidget);
    await tapText(tester, 'Open March');
    expect(find.text('Left at the end'), findsNothing);
    expect(find.text('March 2027'), findsOneWidget);
    expect(find.text('Fixed expenses'), findsOneWidget);
  });

  testWidgets('one month alone is no trend and no comparison', (tester) async {
    await rent(april);
    await spend(90000, Day(2027, 4, 2));
    await open(tester);
    await scroll(tester, -400);
    expect(find.text('So far: ₹900'), findsOneWidget);
    expect(find.byType(MonthColumns), findsNothing);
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
    expect(find.byType(ShareBar), findsNothing);
    expect(find.byType(PaceChart), findsNothing);
    expect(find.text('Home'), findsNothing);
    expect(find.textContaining('₹'), findsNothing);
    await tapText(tester, 'Show amounts');
    expect(find.byType(ShareBar), findsNWidgets(3));
  });

  testWidgets('tables say the same, and are remembered', (tester) async {
    await fill();
    await open(tester);
    await tapText(tester, 'Show tables instead of charts');
    await scroll(tester, 3000);
    expect(find.byType(ShareBar), findsNothing);
    await tester.scrollUntilVisible(
      find.text('₹900, March: ₹700'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(InsightsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.byType(PaceChart), findsNothing);
    await scroll(tester);
    expect(find.text('March 2027'), findsWidgets);
    expect(
      await whilePumping(tester, SettingsStore(db).watchInsightTables().first),
      isTrue,
    );
  });

  testWidgets('many small categories fold into one row', (tester) async {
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
    await tapText(tester, '3 smaller categories');
    expect(find.text('3 smaller categories'), findsNothing);
    expect(find.text('Groceries'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('Insights is accessible at text size $scale', (tester) async {
      final handle = tester.ensureSemantics();
      await fill();
      await open(tester, textScale: scale);
      await expectAccessible(tester);
      for (var i = 0; i < 5; i++) {
        await scroll(tester, -500);
        await expectAccessible(tester);
      }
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
    expect(find.text('September 2026'), findsWidgets);
    expect(
      tester
          .widget<IconButton>(
            find.widgetWithIcon(IconButton, Icons.chevron_left),
          )
          .onPressed,
      isNull,
    );
    await scroll(tester);
    expect(find.byType(MonthColumns), findsNWidgets(3));
    expect(find.textContaining('This becomes a chart'), findsNothing);
  });

  testWidgets('a month before the first one cannot be chosen', (tester) async {
    await fill();
    await open(tester);
    final semantics = tester.ensureSemantics();
    await scroll(tester, -900);
    await tester.tap(find.bySemanticsLabel(RegExp('^December 2026')));
    await tester.pumpAndSettle();
    expect(find.text('April 2027, so far'), findsOneWidget);
    semantics.dispose();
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
