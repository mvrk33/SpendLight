import 'dart:async';

import 'package:drift/drift.dart' show TableUpdate;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/bills/bills_screen.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/list_row.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);

class ClockToday extends TodayNotifier {
  static DateTime now = DateTime(2027, 4, 30, 22);

  @override
  DateTime clock() => now;
}

/// Double taps, slips and failures that must not cost anyone money or data.
void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> open(WidgetTester tester, {Locale? locale}) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    locale: locale ?? const Locale('en', 'IN'),
  );

  Future<String> bill(String name, int amount, {int? actual, bool? paid}) =>
      store
          .addFixed(
            period: april,
            calendar: calendar,
            name: name,
            planned: amount,
            categoryId: 'builtin-home',
            dueDay: 5,
          )
          .then((id) async {
            if (paid ?? false) await store.markPaid(id, actual: actual);
            return id;
          });

  Future<void> doubleTap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.tap(finder, warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(finder, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  testWidgets('tapping Save repeatedly saves once and stays in the app', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Add salary'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '60000');
    await doubleTap(tester, find.text('Save'));
    expect(find.text('Left to spend'), findsOneWidget);

    await tester.tap(find.text('Add a bill'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Rent');
    await tester.enterText(find.byType(TextFormField).at(1), '8000');
    await tester.ensureVisible(find.text('Save'));
    await doubleTap(tester, find.text('Save'));
    expect(await db.select(db.fixedItems).get(), hasLength(1));
    expect(findLeft('₹52,000'), findsOneWidget);
  });

  testWidgets('a failed save says so, keeps the text, and can be repeated', (
    tester,
  ) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    await tester.tap(find.text('Left to spend'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add extra income'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '5000');
    await db.customStatement(
      "CREATE TRIGGER full BEFORE INSERT ON entries BEGIN SELECT RAISE(ABORT, 'disk full'); END",
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be saved'), findsOneWidget);
    expect(find.text('5,000'), findsOneWidget);

    await db.customStatement('DROP TRIGGER full');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(findLeft('₹65,000'), findsOneWidget);
  });

  testWidgets('a full stop is a decimal sign where the region uses a comma', (
    tester,
  ) async {
    await open(tester, locale: const Locale('de', 'DE'));
    await tester.tap(find.text('Add salary'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '12.50');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await db.select(db.salaryRates).getSingle()).amount, 1250);
  });

  testWidgets('the salary is marked again for another currency', (
    tester,
  ) async {
    await open(tester, locale: const Locale('en', 'US'));
    await tester.tap(find.text('Add salary'));
    await tester.pumpAndSettle();
    Future<void> choose(String from, String to) async {
      await tester.tap(find.text(from));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(to));
      await tester.pumpAndSettle();
      await tester.tap(find.text(to));
      await tester.pumpAndSettle();
    }

    await choose('USD', 'INR');
    await tester.enterText(find.byType(TextFormField), '100000');
    expect(find.text('1,00,000'), findsOneWidget);
    await choose('INR', 'JPY');
    expect(find.text('100,000'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await db.select(db.salaryRates).getSingle()).amount, 100000);
  });

  testWidgets('correcting a one-month salary keeps it to that month', (
    tester,
  ) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await store.setSalary(7000000, period: april, onlyThisMonth: true);
    await open(tester);
    await tester.tap(find.text('Left to spend'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Change: Salary, not received yet'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '71000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(findLeft('₹71,000'), findsOneWidget);
    expect((await db.select(db.salaryRates).getSingle()).amount, 6000000);
  });

  testWidgets('the paid amount follows a corrected bill', (tester) async {
    await bill('Electricity', 50000);
    await open(tester);
    await tester.tap(find.text('All bills'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electricity').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), '620');
    await tester.tap(find.text('Paid'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final item = await db.select(db.fixedItems).getSingle();
    expect((item.planned, item.actual), (62000, null));
    expect(find.text('Paid'), findsOneWidget);
  });

  testWidgets('unticking a bill by accident does not lose what was paid', (
    tester,
  ) async {
    await bill('Internet', 100000, paid: true, actual: 120000);
    await open(tester);
    await tester.tap(find.text('All bills'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckCircle));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Paid, planned ₹1,000'), findsOneWidget);
    expect(find.widgetWithText(ListRow, '₹1,200'), findsOneWidget);
  });

  testWidgets('a double tap on a bill does not pay the next one', (
    tester,
  ) async {
    await bill('Rent', 800000);
    await bill('Loan', 700000);
    await open(tester);
    final place = tester.getCenter(find.byType(TickButton).first);
    await tester.tapAt(place);
    await tester.pumpAndSettle(const Duration(milliseconds: 10));
    await tester.tapAt(place);
    await tester.pumpAndSettle();
    final items = await db.select(db.fixedItems).get();
    expect(items.where((i) => i.status == FixedStatus.paid), hasLength(1));
  });

  testWidgets('undo still works after moving to another month', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await bill('Rent', 800000);
    await open(tester);
    await tapTile(tester, find.byType(TickButton).last);
    // First the check, then the message.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byTooltip('Next month'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final item = await db.select(db.fixedItems).getSingle();
    expect(item.status, FixedStatus.open);
  });

  testWidgets('starting empty, a leftover choice and a status can be undone', (
    tester,
  ) async {
    await store.setSalary(6000000, period: march, onlyThisMonth: false);
    await store.addFixed(
      period: march,
      calendar: calendar,
      name: 'Rent',
      planned: 2000000,
      categoryId: 'builtin-home',
    );
    await open(tester);
    await tester.tap(find.text('Start empty'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Set up April'), findsOneWidget);

    await tester.tap(find.text('Start empty'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('left over'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start fresh'));
    await tester.pumpAndSettle();
    expect(find.textContaining('left over'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('left over'), findsOneWidget);

    await tester.tap(find.text('Not in yet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, it has arrived'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Not in yet'), findsOneWidget);
  });

  testWidgets('the day is right after the phone slept past midnight', (
    tester,
  ) async {
    ClockToday.now = DateTime(2027, 4, 30, 22);
    final container = ProviderContainer(
      overrides: [todayProvider.overrideWith(ClockToday.new)],
    );
    addTearDown(container.dispose);
    container.listen(todayProvider, (_, _) {});
    expect(container.read(todayProvider), Day(2027, 4, 30));

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    ClockToday.now = DateTime(2027, 5, 1, 8);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(container.read(todayProvider), Day(2027, 5, 1));
    container.dispose();
  });

  group('what is wrong is said in sight', () {
    Future<void> openOn(WidgetTester tester, Size size) =>
        pumpApp(tester, DatabaseOpened(db, isNew: false), size: size * 2.625);
    Finder isOnTop(Finder finder) => finder.hitTestable();

    testWidgets('in a balance check with many open bills', (tester) async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      for (var i = 0; i < 8; i++) {
        await bill('Bill $i', 10000);
      }
      await openOn(tester, const Size(360, 800));
      unawaited(
        GoRouter.of(tester.element(find.byType(MonthScreen))).push('/balance'),
      );
      await tester.pumpAndSettle();
      final wrong = find.textContaining('Enter an amount');
      expect(isOnTop(find.text('Save')), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(isOnTop(wrong), findsOneWidget);
    });

    testWidgets('and by a sheet above a keyboard', (tester) async {
      final id = await store.addEntry(
        amount: 10000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-fun',
        note: 'Tickets',
      );
      await openOn(tester, const Size(360, 640));
      unawaited(
        GoRouter.of(tester.element(find.byType(MonthScreen)))
            .push('/entry/$id/back'),
      );
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 270 * 2.625);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '500');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final problem = find.textContaining('can come back');
      expect(isOnTop(problem), findsOneWidget);
      expect(
        tester.getBottomLeft(problem).dy,
        lessThan(tester.getTopLeft(find.text('Save')).dy),
      );
    });
  });

  group('a month that cannot be read', () {
    /// Lets every load fail until the table has its name back.
    Future<void> hide(WidgetTester tester, {required bool isHidden}) async {
      await db.customStatement(
        isHidden
            ? 'ALTER TABLE entries RENAME TO gone'
            : 'ALTER TABLE gone RENAME TO entries',
      );
    }

    Future<void> touch(WidgetTester tester) async {
      db.notifyUpdates({TableUpdate.onTable(db.entries)});
      await tester.pumpAndSettle();
    }

    setUp(() async {
      await store.setSalary(6000000, period: april, onlyThisMonth: false);
      await bill('Rent', 1000000);
    });

    testWidgets('stays as it was, and another one says so', (tester) async {
      await open(tester);
      expect(findLeft('₹50,000'), findsOneWidget);
      await hide(tester, isHidden: true);
      await touch(tester);
      expect(findLeft('₹50,000'), findsOneWidget);

      // The one before was read already, for its bills.
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Previous month'));
        await tester.pumpAndSettle();
      }
      expect(find.text('That could not be opened'), findsOneWidget);
      await hide(tester, isHidden: false);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('That could not be opened'), findsNothing);
    });

    testWidgets('leaves the bills where they are', (tester) async {
      await open(tester);
      unawaited(
        GoRouter.of(tester.element(find.byType(MonthScreen))).push('/bills'),
      );
      await tester.pumpAndSettle();
      Finder here(String text) => find.descendant(
        of: find.byType(BillsScreen),
        matching: find.text(text),
      );
      expect(here('Rent'), findsWidgets);
      await hide(tester, isHidden: true);
      await touch(tester);
      expect(here('Rent'), findsWidgets);
      for (var i = 0; i < 2; i++) {
        await tester.tap(
          find.descendant(
            of: find.byType(BillsScreen),
            matching: find.byTooltip('Previous month'),
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(here('That could not be opened'), findsOneWidget);
    });

    testWidgets('closes an expense that did not open', (tester) async {
      final id = await store.addEntry(
        amount: 10000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      await open(tester);
      await hide(tester, isHidden: true);
      unawaited(
        GoRouter.of(tester.element(find.byType(MonthScreen)))
            .push('/entry/$id'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EntrySheet), findsNothing);
      expect(find.text('That could not be opened'), findsOneWidget);
    });
  });

  testWidgets('nothing behind the page for an expense is drawn', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    expect(find.byType(EntrySheet), findsOneWidget);
    expect(find.byType(MonthScreen), findsNothing);
    await tester.tap(find.byTooltip('Close'));
    // It is back as soon as the page begins to close.
    await tester.pump();
    expect(find.byType(MonthScreen), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(EntrySheet), findsNothing);
  });
}
