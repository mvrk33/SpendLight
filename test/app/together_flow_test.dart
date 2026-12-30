import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/entry/category_grid.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/features/month/bills_section.dart';
import 'package:spendlight/features/month/debts_row.dart';
import 'package:spendlight/features/month/decisions.dart';
import 'package:spendlight/features/month/start_card.dart';
import 'package:spendlight/features/month/shortcuts.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/person_field.dart';

import '../../tool/preview/stage.dart' show loadFonts;
import '../data/memory_key_vault.dart';
import 'pump_app.dart';

/// What was built apart: a goal, an event, friends, loans and bills of every
/// rhythm on the same pages.
void main() {
  final calendar = MonthCalendar(const StartDay(1));
  final april = calendar.containing(testToday);
  late AppDatabase db;
  late LedgerStore ledger;
  late GoalStore goals;
  late OccasionStore occasions;
  late DebtStore debts;

  setUp(() async {
    db = memoryDatabase();
    ledger = LedgerStore(db);
    goals = GoalStore(db);
    occasions = OccasionStore(db);
    debts = DebtStore(db);
    await ledger.setSalary(6000000, period: april, onlyThisMonth: false);
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  /// Diwali in a week, and a goal with ₹5,000 that saves for it.
  Future<(String occasion, String goal)> plan() async {
    final goal = await goals.add(
      name: 'Lamp money',
      type: GoalType.want,
      target: 2000000,
      opening: 500000,
    );
    final id = await occasions.add(
      name: 'Diwali',
      kind: OccasionKind.festival,
      start: testToday.addDays(7),
      budget: 2000000,
      costs: [
        (name: 'Food', categoryId: 'builtin-eatingOut', planned: 500000),
        (name: 'Gifts', categoryId: 'builtin-gifts', planned: 500000),
      ],
    );
    await occasions.setGoal(id, goal);
    return (id, goal);
  }

  Future<OccasionView> view(String id) async => (await occasions.one(id))!;
  Future<int> inGoal(String id) async => (await goals.one(id, april))!.balance;
  Future<int> left() async =>
      (await ledger.month(april, calendar)).summary(testToday).left;

  Future<void> go(WidgetTester tester, String path) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push(path).ignore();
    await tester.pumpAndSettle();
  }

  Finder here(String text) =>
      find.descendant(of: find.byType(EntrySheet), matching: find.text(text));
  Finder category(String name) =>
      find.descendant(of: find.byType(CategoryGrid), matching: find.text(name));

  /// Wherever it has to be scrolled to, also to the side.
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Types ₹900 for the food of Diwali and shares it with Anu and Ravi.
  Future<void> typeAll(WidgetTester tester, String occasion) async {
    final food = (await view(occasion)).costs.first.id;
    await go(tester, '/entry/new?occasion=$occasion&cost=$food');
    for (final key in ['9', '0', '0']) {
      final button = find.descendant(
        of: find.byType(Keypad),
        matching: find.text(key),
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Split a bill'));
    await tester.pumpAndSettle();
    for (final name in ['Anu', 'Ravi']) {
      await tester.enterText(find.byType(PersonField), name);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }
    await tap(tester, find.text('Done'));
  }

  // What has room depends on the real letters.
  setUpAll(loadFonts);

  group('an expense with everything', () {
    testWidgets('counts only the own share, wherever it is counted', (
      tester,
    ) async {
      final (id, goal) = await plan();
      await pumpApp(tester, DatabaseOpened(db, isNew: false));
      final before = await left();
      await typeAll(tester, id);
      await tap(tester, category('Eating out'));
      await tap(tester, here('Save'));

      final entry = (await ledger.month(april, calendar)).entries.single;
      expect(
        (entry.amount, entry.goalId, entry.fromGoal, entry.occasionId),
        (30000, goal, 30000, id),
      );
      // The goal and the event know nothing of what friends pay back.
      expect(await inGoal(goal), 470000);
      expect((await view(id)).costs.first.sum.spent, 30000);
      expect([for (final p in await debts.all()) p.balance], [30000, 30000]);
      // Their parts are out of the month until they are back.
      expect(await left(), before - 60000);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await inGoal(goal), 500000);
      expect((await view(id)).sum.spent, 0);
      expect(await debts.all(), isEmpty);
      expect(await left(), before);
    });

    testWidgets('changed later, every part follows', (tester) async {
      final (id, goal) = await plan();
      await pumpApp(tester, DatabaseOpened(db, isNew: false));
      final before = await left();
      await typeAll(tester, id);
      await tap(tester, category('Eating out'));
      await tap(tester, here('Save'));
      final entry = (await ledger.month(april, calendar)).entries.single;
      await go(tester, '/entry/${entry.id}');
      expect(here('Your share ₹300, lent ₹600'), findsOneWidget);
      // ₹9,000, of which the goal cannot pay all of the own share of ₹3,000.
      await goals.addMove(
        goal,
        kind: GoalMoveKind.takeOut,
        amount: 400000,
        period: april,
        day: testToday,
      );
      await tester.pumpAndSettle();
      await showKeys(tester);
      for (final key in ['9', '0', '0', '0']) {
        await tester.tap(
          find.descendant(of: find.byType(Keypad), matching: find.text(key)),
        );
      }
      await tester.pumpAndSettle();
      expect(here('Your share ₹3,000, lent ₹6,000'), findsOneWidget);
      expect(here('Paid from Lamp money: ₹1,000'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await inGoal(goal), 0);
      expect((await view(id)).sum.spent, 300000);
      expect([for (final p in await debts.all()) p.balance], [300000, 300000]);
      // Taken out of the goal, the own part it does not pay, and what is lent.
      expect(await left(), before + 400000 - 200000 - 600000);
    });

    testWidgets('comes back whole after a lock', (tester) async {
      const pin = '135790';
      final vault = MemoryKeyVault();
      await quickLock(vault).setPin(
        pin,
        const LockSettings(useBiometrics: false, delay: Duration.zero),
      );
      final (id, goal) = await plan();
      await pumpApp(tester, DatabaseOpened(db, isNew: false), vault: vault);
      await typePin(tester, pin);
      await typeAll(tester, id);
      await tester.tap(find.text('Yesterday'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(EntrySheet),
          matching: find.byType(EditableText),
        ),
        'Sweets',
      );
      await tester.pumpAndSettle();
      leaveApp(tester);
      await tester.pump();
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.textContaining('Anu'), findsNothing);
      await typePin(tester, pin);

      expect(here('For Diwali: Food'), findsOneWidget);
      expect(here('Paid from Lamp money'), findsOneWidget);
      expect(here('Your share ₹300, lent ₹600'), findsOneWidget);
      await tap(tester, category('Eating out'));
      await tap(tester, here('Save'));
      final entry = (await ledger.month(april, calendar)).entries.single;
      expect(
        (entry.amount, entry.note, entry.day, entry.fromGoal, entry.occasionId),
        (30000, 'Sweets', testToday.addDays(-1), 30000, id),
      );
      expect(await inGoal(goal), 470000);
      expect([for (final p in await debts.all()) p.balance], [30000, 30000]);
    });

    for (final size in const [Size(390, 844), Size(320, 640)]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'leaves the categories in reach at ${size.width} and text $scale',
          (tester) async {
            final handle = tester.ensureSemantics();
            final (id, _) = await plan();
            await pumpApp(
              tester,
              DatabaseOpened(db, isNew: false),
              textScale: scale,
              size: size * 2.625,
            );
            await typeAll(tester, id);
            // Each of them once.
            for (final text in ['For Diwali: Food', 'Paid from Lamp money']) {
              expect(here(text), findsOneWidget);
            }
            expect(here('Your share ₹300, lent ₹600'), findsOneWidget);
            for (final guideline in [
              androidTapTargetGuideline,
              labeledTapTargetGuideline,
            ]) {
              await expectLater(tester, meetsGuideline(guideline));
            }
            // The keys make room as soon as somebody scrolls. The categories are
            // then there, unless not even the day and the note leave any room.
            await tester.drag(here('For Diwali: Food'), const Offset(0, -60));
            await tester.pumpAndSettle();
            if (scale == 1 || size.width > 320) {
              expect(find.byType(Keypad).hitTestable(), findsNothing);
              final save = find.widgetWithText(MainButton, 'Save');
              final grid = tester.getTopLeft(find.byType(CategoryGrid)).dy;
              expect(grid, lessThan(tester.getTopLeft(save).dy));
            }
            // What does not fit is reached to the side, and still opens.
            await tap(tester, here('Paid from Lamp money'));
            expect(find.text("This month's money"), findsOneWidget);
            await tester.tap(find.text("This month's money"));
            await tester.pumpAndSettle();
            await tap(tester, category('Card bill'));
            await tap(tester, here('Save'));
            expect(
              (await ledger.month(april, calendar)).entries.single.categoryId,
              'builtin-cardBill',
            );
            handle.dispose();
          },
        );
      }
    }
  });

  group('the Month screen', () {
    testWidgets('has an order, and asks one thing at a time', (tester) async {
      final march = calendar.before(april);
      await ledger.setSalary(6000000, period: march, onlyThisMonth: false);
      await ledger.addEntry(
        amount: 100000,
        day: Day(2027, 3, 3),
        calendar: calendar,
        categoryId: 'builtin-fun',
      );
      final (id, goal) = await plan();
      final emi = await ledger.addFixed(
        period: april,
        calendar: calendar,
        name: 'Car loan',
        planned: 700000,
        categoryId: 'builtin-loans',
        dueDay: 15,
      );
      await LoanStore(db).add(
        name: 'Car loan',
        figure: 30000000,
        asOf: testToday,
        rate: 1200,
        payment: 700000,
        seriesId: (await ledger.fixedItem(emi))!.seriesId,
      );
      await ledger.addFixed(
        period: april,
        calendar: calendar,
        name: 'Maid',
        planned: 50000,
        categoryId: 'builtin-home',
        rhythm: BillRhythm(BillRepeat.week, 1, Day(2027, 4, 2)),
      );
      await debts.add(
        name: 'Ravi',
        kind: DebtMoveKind.lent,
        amount: 500000,
        day: testToday,
        calendar: calendar,
      );
      // More than there is, for the event.
      await ledger.addEntry(
        amount: 9000000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-gifts',
        note: 'Gifts',
        occasion: (id: id, costId: null),
      );
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: false),
        size: const Size(1080, 6000),
      );
      // What March left may cover it already.
      expect(find.byType(StartCard), findsOneWidget);
      expect(find.byType(CoverDecision), findsNothing);
      double at(Finder finder) => tester.getTopLeft(finder.first).dy;
      final order = [
        at(find.byType(StartCard)),
        at(find.byType(BillsSection)),
        at(find.text('Maid')),
        at(find.byType(FriendsSection)),
        at(find.byType(MonthShortcuts)),
        at(find.text('Spending').first),
        at(find.text('Gifts')),
      ];
      expect(order, [...order]..sort());
      expect(find.text('Car loan'), findsOneWidget);

      await ledger.decideCarry(april, decidedOn: 5900000, carryIn: 0);
      await tester.pumpAndSettle();
      expect(find.byType(StartCard), findsNothing);
      expect(find.byType(CoverDecision), findsOneWidget);
      expect(await inGoal(goal), 500000);
    });
  });
}
