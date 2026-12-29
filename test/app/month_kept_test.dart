import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/features/new_month/new_month_screen.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/amount_field.dart';
import 'package:spendlight/ui/keypad.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final may = calendar.after(april);
final june = calendar.after(may);

/// What is open stays about its month and day, whatever happens to the app
/// meanwhile: midnight, a lock, or a tap on a reminder.
void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    await store.setSalary(6000000, period: april, onlyThisMonth: true);
    await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 1800000,
      categoryId: 'builtin-home',
      dueDay: 20,
    );
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  final month = find.byType(MonthScreen, skipOffstage: false);
  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(month));

  void setToday(ProviderContainer container, Day day) =>
      (container.read(todayProvider.notifier) as FixedToday).day = day;

  Future<void> push(WidgetTester tester, String path) async {
    unawaited(GoRouter.of(tester.element(month)).push(path));
    await tester.pumpAndSettle();
  }

  Future<void> openLocked(WidgetTester tester) async {
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    await pumpApp(tester, DatabaseOpened(db, isNew: false), vault: vault);
    await typePin(tester, '135790');
  }

  Future<void> lockAndUnlock(WidgetTester tester, {Day? until}) async {
    final before = container(tester);
    leaveApp(tester);
    await tester.pump();
    if (until != null) setToday(before, until);
    returnToApp(tester);
    await tester.pumpAndSettle();
    await typePin(tester, '135790');
  }

  group('after a lock', () {
    testWidgets('a salary for one month stays for that month', (tester) async {
      await openLocked(tester);
      await push(tester, '/salary');
      await lockAndUnlock(tester);
      expect(find.text('April 2027 only'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '60,000'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '65000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect((await store.month(april, calendar)).salary, 6500000);
      expect((await store.month(may, calendar)).salary, isNull);
    });

    testWidgets('the question about the salary is there again', (tester) async {
      await openLocked(tester);
      await push(tester, '/salary/status');
      await lockAndUnlock(tester);
      expect(find.text('Yes, it has arrived'), findsOneWidget);
    });

    testWidgets('and the one about what was left', (tester) async {
      final march = calendar.before(april);
      await store.setSalary(5000000, period: march, onlyThisMonth: true);
      await store.addFixed(
        period: march,
        calendar: calendar,
        name: 'Rent',
        planned: 1800000,
        categoryId: 'builtin-home',
      );
      await openLocked(tester);
      await push(tester, '/carry');
      expect(find.text('Start fresh'), findsOneWidget);
      await lockAndUnlock(tester);
      expect(find.text('Start fresh'), findsOneWidget);
    });

    testWidgets('typed bills are there, also when a question was open', (
      tester,
    ) async {
      db = memoryDatabase();
      store = LedgerStore(db);
      await store.addFixed(
        period: calendar.before(april),
        calendar: calendar,
        name: 'Rent',
        planned: 1800000,
        categoryId: 'builtin-home',
      );
      await store.setSalary(6000000, period: april, onlyThisMonth: true);
      final goals = GoalStore(db);
      await goals.add(
        name: 'Phone',
        type: GoalType.want,
        target: 2000000,
        monthly: 500000,
      );
      await goals.setMonthlyAmount(500000, period: april);
      await store.setSalaryState(SalaryState.received, period: april);
      await store.checkBalance(period: april, day: testToday, inHand: 5000000);
      await openLocked(tester);
      await reachAndTap(tester, find.text('Set up April'));
      await reachAndTap(tester, find.text('Add a bill'));
      await tester.enterText(find.byType(TextFormField).at(0), 'Gym');
      await tester.enterText(find.byType(TextFormField).at(1), '1000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      expect(find.text('Yes, before'), findsOneWidget);
      await lockAndUnlock(tester);
      expect(find.text('Yes, before'), findsNothing);
      expect(find.text('Gym'), findsOneWidget);
    });

    testWidgets('months begin on the same day', (tester) async {
      // On 12 April the month of March is still in progress.
      // Without the months of the others, which would forbid it.
      db = memoryDatabase();
      store = LedgerStore(db);
      await store.changeStartDay(
        const StartDay(25),
        calendar: calendar,
        today: Day(2027, 1, 10),
      );
      await openLocked(tester);
      final period = container(tester).read(shownPeriodProvider);
      expect((period.id, period.start), ('2027-03', Day(2027, 3, 25)));
      await store.setSalary(6000000, period: period, onlyThisMonth: false);
      await tester.pumpAndSettle();
      await push(tester, '/balance');
      await lockAndUnlock(tester);
      await tester.enterText(find.byType(TextFormField), '10000');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final checks = await db.select(db.balanceChecks).get();
      expect(checks.single.monthId, '2027-03');
    });

    testWidgets('the month looked at is the same on the next day', (
      tester,
    ) async {
      await openLocked(tester);
      final providers = container(tester);
      setToday(providers, Day(2027, 4, 30));
      providers.read(monthOffsetProvider.notifier).show(1);
      await tester.pumpAndSettle();
      await lockAndUnlock(tester, until: Day(2027, 5, 1));
      expect(providers.read(shownPeriodProvider), may);
    });
  });

  group('when a new month begins', () {
    testWidgets('the month looked at stays, and the current one moves on', (
      tester,
    ) async {
      await pumpApp(tester, DatabaseOpened(db, isNew: false));
      final providers = container(tester);
      Period shown() => providers.read(shownPeriodProvider);
      setToday(providers, Day(2027, 4, 30));
      await tester.pumpAndSettle();
      expect(shown(), april);
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      setToday(providers, Day(2027, 5, 1));
      await tester.pumpAndSettle();
      expect(shown(), may);
      expect(find.text('Set up May'), findsOneWidget);
      // It is the current one now, so it goes on with the days.
      setToday(providers, Day(2027, 6, 1));
      await tester.pumpAndSettle();
      expect(shown(), june);
      providers.read(insightsOffsetProvider.notifier).show(-1);
      providers.read(monthOffsetProvider.notifier).show(-1);
      setToday(providers, Day(2027, 7, 1));
      await tester.pumpAndSettle();
      expect(shown(), may);
      expect(providers.read(insightsOffsetProvider), -2);
    });

    for (final offset in [0, 1]) {
      testWidgets(
        'a page that sets up a month, $offset ahead, goes on with it',
        (tester) async {
          await pumpApp(tester, DatabaseOpened(db, isNew: false));
          final providers = container(tester);
          final last = offset == 0 ? Day(2027, 5, 31) : Day(2027, 4, 30);
          setToday(providers, last);
          providers.read(monthOffsetProvider.notifier).show(offset);
          await tester.pumpAndSettle();
          await reachAndTap(tester, find.text('Set up May'));
          setToday(providers, last.addDays(1));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Add salary'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextFormField), '70000');
          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();
          await reachAndTap(tester, find.text('Add a bill'));
          await tester.enterText(find.byType(TextFormField).at(0), 'Gym');
          await tester.enterText(find.byType(TextFormField).at(1), '1000');
          await reachAndTap(tester, find.text('No due day'));
          await tester.tap(find.text('5').hitTestable().last);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Start May'));
          await tester.pumpAndSettle();

          final data = await store.month(may, calendar);
          expect(data.salary, 7000000);
          final gym = data.fixed.singleWhere((item) => item.name == 'Gym');
          expect(gym.dueDate, Day(2027, 5, 5));
        },
      );
    }
  });

  testWidgets('a reminder of another month leaves typed bills where they are', (
    tester,
  ) async {
    final phone = FakeReminders();
    await pumpApp(tester, DatabaseOpened(db, isNew: false), reminders: phone);
    container(tester).read(monthOffsetProvider.notifier).show(1);
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Set up May'));
    await reachAndTap(tester, find.text('Add a bill'));
    await tester.enterText(find.byType(TextFormField).at(0), 'Gym');
    await tester.enterText(find.byType(TextFormField).at(1), '1000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // The same month is there already.
    phone.tapNow('bills/2027-05');
    await tester.pumpAndSettle();
    expect(find.byType(NewMonthScreen, skipOffstage: false), findsOneWidget);
    phone.tapNow('bills/2027-06');
    await tester.pumpAndSettle();
    expect(find.text('Set up June'), findsWidgets);
    expect(find.text('Gym'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Set up May'), findsWidgets);
    expect(find.text('Gym'), findsOneWidget);
    await tester.tap(find.text('Start May'));
    await tester.pumpAndSettle();
    expect(
      (await store.month(may, calendar)).fixed.map((item) => item.name),
      contains('Gym'),
    );
  });

  group('a page for an expense that is open for a day', () {
    Future<void> pass(WidgetTester tester, {required bool isTyped}) async {
      final home = FakeHomeWidget()..isUsed = true;
      await pumpApp(tester, DatabaseOpened(db, isNew: false), homeWidget: home);
      final key = find.descendant(
        of: find.byType(Keypad),
        matching: find.text('5'),
      );
      home.askNow();
      await tester.pumpAndSettle();
      if (isTyped) await tester.tap(key);
      leaveApp(tester);
      setToday(container(tester), testToday.addDays(1));
      returnToApp(tester);
      home.askNow();
      await tester.pumpAndSettle();
      expect(find.byType(EntrySheet), findsOneWidget);
      if (!isTyped) await tester.tap(key);
      await tester.pumpAndSettle();
      await saveAs(tester, 'Groceries');
    }

    testWidgets('is for the new day', (tester) async {
      await pass(tester, isTyped: false);
      final entry = await db.select(db.entries).getSingle();
      expect(entry.day, testToday.addDays(1));
    });

    testWidgets('but keeps the day of what was typed', (tester) async {
      await pass(tester, isTyped: true);
      final entry = await db.select(db.entries).getSingle();
      expect(entry.day, testToday);
    });
  });

  group('a sheet that is open for a day', () {
    Future<void> pass(
      WidgetTester tester,
      String path, {
      required bool isTyped,
    }) async {
      await pumpApp(tester, DatabaseOpened(db, isNew: false));
      await push(tester, path);
      final amount = find.byType(AmountField);
      if (isTyped) await tester.enterText(amount, '300');
      setToday(container(tester), testToday.addDays(1));
      await tester.pumpAndSettle();
      await tester.enterText(amount, '300');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    for (final isTyped in [false, true]) {
      final day = isTyped ? testToday : testToday.addDays(1);
      final whose = isTyped
          ? 'keeps the day of what was typed'
          : 'is for the new day';

      testWidgets('for income $whose', (tester) async {
        await pass(tester, '/income/new', isTyped: isTyped);
        expect((await db.select(db.entries).getSingle()).day, day);
      });

      testWidgets('for money back $whose', (tester) async {
        final id = await store.addEntry(
          kind: EntryKind.expense,
          amount: 50000,
          day: testToday,
          calendar: calendar,
          categoryId: 'builtin-home',
        );
        await pass(tester, '/entry/$id/back', isTyped: isTyped);
        final rows = await db.select(db.entries).get();
        expect(rows.singleWhere((e) => e.refersTo == id).day, day);
      });

      testWidgets('for money lent $whose', (tester) async {
        final first = await DebtStore(db).add(
          name: 'Asha',
          kind: DebtMoveKind.lent,
          amount: 10000,
          day: testToday,
          calendar: calendar,
        );
        final person = (await db.select(db.people).getSingle()).id;
        await pass(
          tester,
          '/people/move/new?kind=lent&person=$person',
          isTyped: isTyped,
        );
        final moves = await db.select(db.debtMoves).get();
        expect(moves.singleWhere((move) => move.id != first).day, day);
      });
    }
  });
}
