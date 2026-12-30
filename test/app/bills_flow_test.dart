import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/ui/buttons.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = memoryDatabase();
    store = LedgerStore(db);
  });

  Future<String> bill(String name, int amount, {int? day, Period? period}) =>
      store.addFixed(
        period: period ?? april,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-home',
        dueDay: day,
      );

  Future<void> openBills(
    WidgetTester tester, {
    double textScale = 1,
    Brightness brightness = Brightness.light,
    Size size = const Size(1080, 2400),
  }) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      textScale: textScale,
      brightness: brightness,
      size: size,
    );
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).last)).push('/bills'),
    );
    await tester.pumpAndSettle();
  }

  /// The sentence at the top.
  Finder toPay(int count, String amount) => find.text(
    '${count == 1 ? '1 payment' : '$count payments'} for $amount '
    'before your next pay',
  );

  testWidgets('a tick that cannot be saved says so', (tester) async {
    await bill('Rent', 1800000, day: 5);
    await openBills(tester);
    await db.customStatement(
      'CREATE TRIGGER full BEFORE UPDATE ON fixed_items '
      "BEGIN SELECT RAISE(ABORT, 'full'); END",
    );
    await tester.tap(find.byType(CheckCircle));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(toPay(1, '₹18,000'), findsOneWidget);
  });

  testWidgets('ticking a bill changes what is still to pay', (tester) async {
    await bill('Rent', 1800000, day: 5);
    await bill('Internet', 100000, day: 15);
    await openBills(tester);
    expect(toPay(2, '₹19,000'), findsOneWidget);
    expect(find.text('Was due 5 Apr'), findsOneWidget);
    expect(find.text('Due 15 Apr'), findsOneWidget);

    await tester.tap(find.byType(CheckCircle).first);
    await tester.pumpAndSettle();
    expect(toPay(1, '₹1,000'), findsOneWidget);
    // It stays in its place, so that the next one is not ticked by mistake.
    expect(
      tester.getTopLeft(find.text('Rent').first).dy,
      lessThan(tester.getTopLeft(find.text('Internet').first).dy),
    );

    await tester.tap(find.byType(CheckCircle).last);
    await tester.pumpAndSettle();
    expect(
      find.text('Nothing more to pay before your next pay'),
      findsOneWidget,
    );
  });

  testWidgets('a skipped bill cannot be ticked and is not to pay', (
    tester,
  ) async {
    await bill('Rent', 1800000);
    final id = await bill('Internet', 100000);
    final row = (await store.fixedItem(id))!;
    await store.updateFixed(
      row,
      calendar: calendar,
      today: testToday,
      name: row.name,
      planned: row.planned,
      categoryId: row.categoryId,
      dueDay: null,
      lastDay: null,
      reminder: BillReminder.toPay,
      goalId: null,
      fromGoal: 0,
      status: FixedStatus.skipped,
      actual: null,
      paidAt: null,
    );
    await openBills(tester);
    expect(toPay(1, '₹18,000'), findsOneWidget);
    expect(find.text('Skipped this month'), findsOneWidget);
    final checks = tester.widgetList<CheckCircle>(find.byType(CheckCircle));
    expect(checks.where((check) => check.onChanged == null), hasLength(1));

    // With no other bill there is nothing to pay, and nothing was paid.
    await store.deleteFixed(
      (await store.month(
        april,
        calendar,
      )).fixed.firstWhere((item) => item.name == 'Rent').id,
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Nothing more to pay before your next pay'),
      findsOneWidget,
    );
    expect(find.textContaining(' of '), findsNothing);
  });

  testWidgets('what is chosen in the sheet shows, and is saved', (
    tester,
  ) async {
    final id = await bill('Car loan', 700000, day: 10);
    await openBills(tester);
    await tester.tap(find.text('Car loan').first);
    await tester.pumpAndSettle();
    // Only one question about its end.
    expect(find.text('Last payment month'), findsNothing);
    await reachAndTap(tester, find.text('Until I end it'));
    await tester.tap(find.text('3 times, June 2027').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('3 times, June 2027'), findsOneWidget);
    expect(find.text('Until I end it'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final series = await store.seriesOf((await store.fixedItem(id))!);
    expect(series.lastDay, Day(2027, 6, 10));
  });

  testWidgets('without a due day the end is a month', (tester) async {
    final id = await bill('Tuition', 700000);
    await openBills(tester);
    await tester.tap(find.text('Tuition').first);
    await tester.pumpAndSettle();
    expect(find.text('How many times'), findsNothing);
    await reachAndTap(tester, find.text('No end date'));
    await tester.tap(find.text('June 2027').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final series = await store.seriesOf((await store.fixedItem(id))!);
    expect(series.lastDay, Day(2027, 6, 30));
  });

  testWidgets('a list that goes on below its edge says so', (tester) async {
    await openBills(tester);
    await reachAndTap(tester, find.text('Add a bill'));
    await reachAndTap(tester, find.text('How often'));
    // The one for insurance is there at once.
    expect(find.text('Every year').hitTestable(), findsOneWidget);
    final list = find.ancestor(
      of: find.text('Every year'),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(list.first).position;
    expect(position.extentAfter, greaterThan(0));
    final bar = tester.widget<RawScrollbar>(
      find.ancestor(of: list.first, matching: find.byType(RawScrollbar)).first,
    );
    expect(bar.thumbVisibility, isTrue);
    await reachAndTap(tester, find.text('Every 4 weeks'));
    expect(find.text('Every 4 weeks'), findsOneWidget);
    // Opened again, it begins at what was chosen.
    await reachAndTap(tester, find.text('How often'));
    expect(find.text('Every 4 weeks').hitTestable(), findsWidgets);
  });

  testWidgets('a list opens without the keyboard, which stays away', (
    tester,
  ) async {
    await openBills(tester);
    await tester.tap(find.text('Add a bill'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 800);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.ensureVisible(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pump();
    // It slides away while the list opens.
    for (final height in [600.0, 300.0, 50.0, 5.0, 0.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: height);
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.pumpAndSettle();
    // The field has moved down, and the list with it.
    expect(
      tester
          .getRect(find.byType(SingleChildScrollView).last)
          .contains(tester.getCenter(find.text('Home').first)),
      isTrue,
    );
    await tester.tap(find.text('Utilities').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Utilities'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('two quick taps on Save ask once when it was paid', (
    tester,
  ) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: april);
    final id = await bill('Rent', 1800000, day: 5);
    await store.checkBalance(period: april, day: testToday, inHand: 1000000);
    await openBills(tester);
    await tester.tap(find.text('Rent').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paid'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.tap(find.text('Save'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(find.text('When did you pay Rent?'), findsOneWidget);
    await tester.tap(find.text('Before the check'));
    await tester.pumpAndSettle();
    expect(find.text('When did you pay Rent?'), findsNothing);
    expect(find.text('Edit bill'), findsNothing);
    expect((await store.fixedItem(id))!.status, FixedStatus.paid);
  });

  testWidgets('a month without bills offers to add or copy some', (
    tester,
  ) async {
    await openBills(tester);
    expect(find.text('No bills in April 2027'), findsOneWidget);
    expect(find.text('Set up April'), findsNothing);
    await bill('Rent', 1800000);
    await tester.pumpAndSettle();
    expect(find.text('1 bill'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('No bills in May 2027'), findsOneWidget);
    expect(find.text('Set up May'), findsOneWidget);
    // It would end the question about the others.
    expect(find.text('Add a bill'), findsNothing);
  });

  testWidgets('a bill is edited, paid and deleted in its sheet', (
    tester,
  ) async {
    await bill('Rent', 1800000);
    await openBills(tester);
    await tester.tap(find.text('Rent').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit bill'), findsOneWidget);
    expect(find.text('Amount you paid'), findsNothing);
    await tester.tap(find.text('Paid'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Amount you paid'),
      '18,500',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Paid, planned ₹18,000'), findsOneWidget);
    expect(find.text('₹18,500'), findsWidgets);

    await tester.tap(find.text('Rent').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete'));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Rent is already paid'), findsOneWidget);
    await tester.tap(find.text('Remove payment too'));
    await tester.pumpAndSettle();
    expect(find.text('No bills in April 2027'), findsOneWidget);
  });

  testWidgets('hidden amounts stay hidden', (tester) async {
    await SettingsStore(db).setHideAmounts(true);
    final rent = await bill('Rent', 1800000);
    await store.markPaid(rent, actual: 1850000);
    await bill('Internet', 100000);
    await openBills(tester);
    expect(find.text('Rent'), findsOneWidget);
    expect(find.textContaining('₹'), findsNothing);
  });

  for (final (scale, brightness, size) in [
    (1.0, Brightness.light, const Size(1080, 2400)),
    (2.0, Brightness.dark, const Size(840, 1680)),
    (1.0, Brightness.dark, const Size(840, 1680)),
  ]) {
    testWidgets('bills are accessible at $scale in ${size.width}', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final rent = await bill('Rent for the flat in Bengaluru', 180000000);
      await store.markPaid(rent, actual: 185000000);
      await bill('Internet', 100000, day: 15);
      await openBills(
        tester,
        textScale: scale,
        brightness: brightness,
        size: size,
      );
      expect(tester.takeException(), isNull);
      await expectAccessible(tester);
      await reachAndTap(tester, find.text('Rent for the flat in Bengaluru'));
      expect(find.text('Edit bill'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
