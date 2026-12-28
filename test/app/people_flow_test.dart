import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/debts.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/entry/category_grid.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/ui/amount_field.dart';
import 'package:spendlight/ui/beam.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/person_field.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// Lending, borrowing, and splitting a bill with friends.
void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late DebtStore debts;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = memoryDatabase();
    ledger = LedgerStore(db);
    debts = DebtStore(db);
    await ledger.setSalary(6000000, period: april, onlyThisMonth: false);
  });

  Future<Map<String, int>> balances() async => {
    for (final view in await debts.all()) view.person.name: view.balance,
  };
  Future<int> left() async =>
      (await ledger.month(april, calendar)).summary(testToday).left;

  Future<String> lend(
    String name,
    int amount, {
    DebtMoveKind kind = DebtMoveKind.lent,
    String note = '',
    bool counts = true,
  }) => debts.add(
    name: name,
    kind: kind,
    amount: amount,
    day: testToday,
    calendar: calendar,
    note: note,
    countsInMonth: counts,
  );

  Future<String> dinner(int typed, BillSplit split) {
    final parts = split.of(typed)!;
    return ledger.addEntry(
      amount: parts.own,
      day: testToday,
      calendar: calendar,
      categoryId: 'builtin-eatingOut',
      note: 'Dinner',
      owed: parts.owed,
    );
  }

  Future<void> open(WidgetTester tester, {double textScale = 1}) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    textScale: textScale,
    clock: () => DateTime(2027, 4, 12, 9, 10),
  );

  Future<void> go(WidgetTester tester, String path) async {
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push(path).ignore();
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String keys) async {
    for (final key in keys.split('')) {
      await tester.tap(
        find.descendant(of: find.byType(Keypad), matching: find.text(key)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder category(String name) =>
      find.descendant(of: find.byType(CategoryGrid), matching: find.text(name));
  Finder here(String text) =>
      find.descendant(of: find.byType(EntrySheet), matching: find.text(text));

  Future<void> name(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(PersonField), text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  group('lending', () {
    testWidgets('is written down with a typed name, and can be undone', (
      tester,
    ) async {
      await open(tester);
      expect(find.textContaining('You get back'), findsNothing);
      await go(tester, '/people');
      expect(find.text('Nothing lent, nothing borrowed'), findsOneWidget);
      await expectAccessible(tester);
      await tester.tap(find.text('Lent'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a name'), findsOneWidget);
      await tester.enterText(find.byType(PersonField), 'Ravi');
      await tester.enterText(find.byType(AmountField), '500');
      await tester.pumpAndSettle();
      expect(
        find.text(
          '₹500 less is left to spend until you get it back. '
          'It is not spending.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.text('Ravi then owes you ₹500.', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('₹500 lent to Ravi'), findsOneWidget);
      expect(await balances(), {'Ravi': 50000});
      expect(await left(), 5950000);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await balances(), isEmpty);
      expect(find.text('Nothing lent, nothing borrowed'), findsOneWidget);
    });

    testWidgets('from before leaves the month as it is', (tester) async {
      await open(tester);
      await go(tester, '/people/move/new?kind=lent');
      await tester.enterText(find.byType(PersonField), 'Ravi');
      await tester.enterText(find.byType(AmountField), '500');
      await tap(tester, find.text('From before'));
      expect(find.textContaining('It is not spending'), findsNothing);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await left(), 6000000);
      expect(findLeft('₹60,000'), findsOneWidget);
      expect(find.text('You get back ₹500'), findsOneWidget);
    });

    testWidgets('has one quiet row on the month while it is open', (
      tester,
    ) async {
      await lend('Ravi', 50000);
      await open(tester);
      expect(findLeft('₹59,500'), findsOneWidget);
      expect(find.text('Ravi'), findsOneWidget);
      await lend('Anu', 20000, kind: DebtMoveKind.borrowed);
      await tester.pumpAndSettle();
      expect(find.text('You get back ₹500'), findsOneWidget);
      expect(find.text('You owe ₹200'), findsOneWidget);
      await tester.tap(find.text('You get back ₹500'));
      await tester.pumpAndSettle();
      expect(find.text('Lent and borrowed'), findsOneWidget);
      await expectAccessible(tester);
    });

    testWidgets('is settled at once, and undone', (tester) async {
      await lend('Ravi', 50000);
      await lend('Ravi', 7000);
      await open(tester);
      await tester.tap(find.text('You get back ₹570'));
      await tester.pumpAndSettle();
      expect(find.text('Ravi owes you'), findsOneWidget);
      await expectAccessible(tester);
      await tester.tap(find.text('Got back all ₹570'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Ravi': 0});
      expect(await left(), 6000000);
      expect(find.text('Nothing is open'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Ravi': 57000});
    });

    testWidgets('a part comes back, and can be changed and deleted', (
      tester,
    ) async {
      await lend('Ravi', 50000);
      await open(tester);
      await tester.tap(find.text('You get back ₹500'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Got back'));
      await tester.pumpAndSettle();
      // All of it is filled in.
      expect(find.text('Nothing is open with Ravi then.'), findsOneWidget);
      await tester.enterText(find.byType(AmountField), '200');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Ravi': 30000});

      await tester.tap(find.text('+₹200'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(AmountField), '600');
      await tester.pumpAndSettle();
      expect(
        find.text('You then owe Ravi ₹100.', findRichText: true),
        findsOneWidget,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Ravi': -10000});
      expect(find.text('Paid back all ₹100'), findsOneWidget);

      await tester.tap(find.text('+₹600'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Delete'));
      expect(await balances(), {'Ravi': 50000});
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Ravi': -10000});
    });

    testWidgets('a message is copied on a tap only, with its amount', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await SettingsStore(db).setHideAmounts(true);
      await lend('Ravi', 30000, note: 'Dinner');
      final person = (await debts.all()).single.person.id;
      await open(tester);
      await go(tester, '/people/$person');
      expect(find.textContaining('300'), findsNothing);
      expect(copied, isNull);
      await tester.tap(find.text('Copy a message'));
      await tester.pumpAndSettle();
      expect(copied, 'You owe me ₹300 for Dinner');
      expect(find.text('Copied. Paste it in any chat.'), findsOneWidget);
      await lend('Ravi', 10000, note: 'Taxi');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy a message'));
      await tester.pumpAndSettle();
      expect(copied, 'You owe me ₹400');
    });

    testWidgets('names can change, and go once nothing is open', (
      tester,
    ) async {
      await lend('Ravi', 100);
      await lend('Anu', 100);
      final ravi = (await debts.all())
          .firstWhere((p) => p.person.name == 'Ravi')
          .person
          .id;
      await open(tester);
      await go(tester, '/people');
      await tester.tap(find.text('Ravi'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      expect(find.text('Take out of the list'), findsNothing);
      await tester.tap(find.text('Change the name'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'anu');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Somebody else has this name already'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'Ravi Kumar');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Ravi Kumar'), findsWidgets);

      await debts.settle(ravi, day: testToday, calendar: calendar);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take out of the list'));
      await tester.pumpAndSettle();
      expect((await balances()).keys, ['Anu']);
      expect(find.text('Ravi Kumar is no longer in the list'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await balances()).keys, containsAll(['Anu', 'Ravi Kumar']));
    });

    testWidgets('a person who is gone has a page that says so', (tester) async {
      await open(tester);
      await go(tester, '/people/nobody');
      expect(
        find.text('This person is no longer in your list.'),
        findsOneWidget,
      );
    });
  });

  group('splitting', () {
    testWidgets('takes one button, names, and a category', (tester) async {
      await lend('Anu', 100, counts: false);
      await open(tester);
      await go(tester, '/entry/new');
      await type(tester, '1200');
      await tester.tap(find.byTooltip('Split a bill'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Add who shares the bill with you.'), findsOneWidget);
      await tester.tap(find.text('Anu'));
      await tester.pumpAndSettle();
      await name(tester, 'Ravi');
      // The same one twice is still one.
      await name(tester, 'ravi');
      // This one is typed and not added.
      await tester.enterText(find.byType(PersonField), 'Sam');
      await tester.pumpAndSettle();
      expect(find.text('₹400'), findsNWidgets(3));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(here('You paid for Anu, Ravi, Sam'), findsOneWidget);
      expect(here('Your share ₹300, lent ₹900'), findsOneWidget);
      expect(find.text('Leaves ₹58,800', findRichText: true), findsOneWidget);
      final beam = tester.widget<Beam>(find.byType(Beam).last);
      expect((beam.typed, beam.summary.lent), (30000, 90000));
      expect(await db.select(db.entries).get(), isEmpty);

      await tester.tap(category('Eating out'));
      await tester.pumpAndSettle();
      expect(
        find.text('₹300 for Eating out saved. ₹900 lent.'),
        findsOneWidget,
      );
      expect(await balances(), {'Anu': 30100, 'Ravi': 30000, 'Sam': 30000});
      expect(await left(), 5880000);
      expect((await db.select(db.entries).get()).single.amount, 30000);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Anu': 100});
      expect(await left(), 6000000);
    });

    testWidgets('own amounts leave the rest, and never too little', (
      tester,
    ) async {
      await open(tester);
      await go(tester, '/entry/new');
      await type(tester, '1000');
      await tester.tap(find.byTooltip('Split a bill'));
      await tester.pumpAndSettle();
      await name(tester, 'Ravi');
      await tap(tester, find.text('Own amounts'));
      final part = find.widgetWithText(AmountField, 'Ravi');
      await tester.enterText(part, '1000');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Nothing of the bill is left'),
        findsOneWidget,
      );
      await tester.enterText(part, '700');
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(here('Your share ₹300, lent ₹700'), findsOneWidget);

      // A smaller bill does not fit any more. It asks again and saves nothing.
      await tester.tap(find.bySemanticsLabel('Delete last digit'));
      await tester.pumpAndSettle();
      expect(here('Your share ₹300, lent ₹700'), findsNothing);
      await tester.tap(category('Eating out'));
      await tester.pumpAndSettle();
      expect(find.text('Own amounts'), findsOneWidget);
      expect(await db.select(db.entries).get(), isEmpty);
    });

    testWidgets('a friend who paid is owed the own share', (tester) async {
      await open(tester);
      await go(tester, '/entry/new');
      await tester.tap(find.byTooltip('Split a bill'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('A friend paid'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(AmountField), '1200');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Enter who paid.'), findsOneWidget);
      await tester.enterText(find.byType(PersonField), 'Ravi');
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tap(tester, find.byTooltip('One person more'));
      }
      expect(find.text('4 people'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(here('₹300'), findsOneWidget);
      expect(here('Ravi paid'), findsOneWidget);
      expect(here('You owe ₹300'), findsOneWidget);
      await tester.tap(category('Eating out'));
      await tester.pumpAndSettle();
      expect(
        find.text('₹300 for Eating out saved. You owe Ravi ₹300.'),
        findsOneWidget,
      );
      expect(await balances(), {'Ravi': -30000});
      expect(await left(), 6000000);
      final s = (await ledger.month(april, calendar)).summary(testToday);
      expect(s.spent, 30000);
    });

    testWidgets('the page of the expense shows it, changes it and removes it', (
      tester,
    ) async {
      final id = await dinner(120000, const IPaid(['Anu', 'Ravi', 'Sam']));
      await open(tester);
      await go(tester, '/entry/$id');
      expect(here('₹1,200'), findsOneWidget);
      expect(here('You paid for Anu, Ravi, Sam'), findsOneWidget);
      // Not the contrast: the categories fade out above the keypad.
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // Ten times as much is shared like before.
      await type(tester, '0');
      expect(here('Your share ₹3,000, lent ₹9,000'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Anu': 300000, 'Ravi': 300000, 'Sam': 300000});

      await go(tester, '/entry/$id');
      await tester.tap(here('You paid for Anu, Ravi, Sam'));
      await tester.pumpAndSettle();
      await tap(tester, find.byTooltip('Take out Sam'));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Anu': 400000, 'Ravi': 400000});

      await go(tester, '/entry/$id');
      await tester.tap(here('Delete'));
      await tester.pumpAndSettle();
      expect(
        find.text('Expense deleted, and what was owed for it'),
        findsOneWidget,
      );
      expect(await left(), 6000000);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Anu': 400000, 'Ravi': 400000});

      await go(tester, '/entry/$id');
      await tester.tap(find.byTooltip('Split a bill'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Do not split'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await balances(), isEmpty);
      expect((await ledger.entry(id))!.amount, 1200000);
    });

    testWidgets('survives a lock while it is typed', (tester) async {
      await open(tester);
      await go(tester, '/entry/new');
      await type(tester, '900');
      await tester.tap(find.byTooltip('Split a bill'));
      await tester.pumpAndSettle();
      await name(tester, 'Ravi');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      leaveApp(tester);
      await tester.pumpAndSettle();
      final settings = SettingsStore(db);
      final kept = await settings.takeEntryDraft();
      returnToApp(tester);
      await tester.pumpAndSettle();
      // The page is gone, as after a lock, and only the draft is there.
      await tester.pumpWidget(const SizedBox());
      await settings.setEntryDraft(kept);
      await open(tester);
      await go(tester, '/entry/new');
      expect(here('You paid for Ravi'), findsOneWidget);
      expect(here('Your share ₹450, lent ₹450'), findsOneWidget);
    });

    testWidgets('says so when a deleted one was paid back already', (
      tester,
    ) async {
      final id = await dinner(120000, const IPaid(['Anu', 'Ravi']));
      final anu = (await debts.all())
          .firstWhere((p) => p.person.name == 'Anu')
          .person
          .id;
      await debts.settle(anu, day: testToday, calendar: calendar);
      await open(tester);
      await go(tester, '/entry/$id');
      await tester.tap(here('Delete'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Expense deleted. What was paid back for it is still under '
          '“Lent and borrowed”.',
        ),
        findsOneWidget,
      );
      expect(await balances(), {'Anu': -40000});
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Anu': 0, 'Ravi': 40000});
    });

    testWidgets('leads to lending without a bill', (tester) async {
      await open(tester);
      await go(tester, '/entry/new');
      await tester.tap(find.byTooltip('Split a bill'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Only lend or borrow'));
      expect(find.byType(EntrySheet), findsNothing);
      expect(find.text('From before'), findsOneWidget);
      // Borrowing is offered as well, as the button said.
      await tester.tap(find.text('What happened'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Borrowed').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(PersonField), 'Ravi');
      await tester.enterText(find.byType(AmountField), '500');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Ravi': -50000});
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      expect(findLeft('₹60,000'), findsOneWidget);
    });

    testWidgets('money back is about the own share', (tester) async {
      final id = await dinner(120000, const IPaid(['Anu', 'Ravi', 'Sam']));
      await open(tester);
      await go(tester, '/entry/$id/back');
      expect(find.textContaining('a refund of your own share'), findsOneWidget);
      await tester.enterText(find.byType(AmountField), '301');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('No more than 300 can come back for this expense.'),
        findsOneWidget,
      );
    });
  });

  group('after a check that found money missing', () {
    setUp(() async {
      await ledger.setSalaryState(
        SalaryState.received,
        period: april,
        receivedAt: DateTime(2027, 4).millisecondsSinceEpoch,
      );
      await ledger.checkBalance(period: april, day: testToday, inHand: 5000000);
      await db
          .update(db.balanceChecks)
          .write(
            BalanceChecksCompanion(
              checkedAt: Value(DateTime(2027, 4, 12, 8).millisecondsSinceEpoch),
            ),
          );
    });
    const question = 'Did you give this money before your balance check?';

    testWidgets('lending asks once, also for two quick taps', (tester) async {
      await open(tester);
      await go(tester, '/people/move/new?kind=lent');
      await tester.enterText(find.byType(PersonField), 'Ravi');
      await tester.enterText(find.byType(AmountField), '500');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text(question), findsOneWidget);
      await tester.tap(find.text('Yes, before'));
      await tester.pumpAndSettle();
      expect(find.text(question), findsNothing);
      expect(await balances(), {'Ravi': 50000});
      // It was missing, and is explained now.
      expect(await left(), 5000000);
    });

    testWidgets('what a friend paid cannot have been missing', (tester) async {
      await open(tester);
      await go(tester, '/entry/new');
      await type(tester, '300');
      await tester.tap(find.byTooltip('Split a bill'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('A friend paid'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(PersonField), 'Ravi');
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      await tester.tap(category('Eating out'));
      await tester.pumpAndSettle();
      expect(find.textContaining('before your balance check'), findsNothing);
      expect(await balances(), {'Ravi': -15000});
      expect(await left(), 5000000);
    });
  });

  group('after a check that found more than expected', () {
    const question = 'Did this money come before your balance check?';

    /// ₹2,000 are lent, but all ₹60,000 are in hand again.
    setUp(() async {
      await ledger.setSalaryState(
        SalaryState.received,
        period: april,
        // Before the check, which is made now.
        receivedAt: 1,
      );
      await debts.add(
        name: 'Ravi',
        kind: DebtMoveKind.lent,
        amount: 200000,
        day: Day(2027, 4, 2),
        calendar: calendar,
      );
      await ledger.checkBalance(period: april, day: testToday, inHand: 6000000);
    });

    testWidgets('settling asks, so that it does not count twice', (
      tester,
    ) async {
      expect(await left(), 6000000);
      await open(tester);
      await tester.tap(find.text('You get back ₹2,000'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Got back all ₹2,000'));
      await tester.pumpAndSettle();
      expect(find.text(question), findsOneWidget);
      await tester.tap(find.text('Yes, before'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Ravi': 0});
      expect(await left(), 6000000);
    });

    testWidgets('so does a part of it, and money that came later counts', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('You get back ₹2,000'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Got back'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(AmountField), '500');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text(question), findsOneWidget);
      await tester.tap(find.text('No, after'));
      await tester.pumpAndSettle();
      expect(await balances(), {'Ravi': 150000});
      expect(await left(), 6050000);
    });

    testWidgets('and so does extra income', (tester) async {
      await open(tester);
      await go(tester, '/income/new');
      await tester.enterText(find.byType(AmountField), '2000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text(question), findsOneWidget);
      await tester.tap(find.text('Yes, before'));
      await tester.pumpAndSettle();
      expect(await left(), 6000000);
    });
  });

  testWidgets('what comes back is never from before', (tester) async {
    await lend('Ravi', 50000, counts: false);
    await open(tester);
    await go(tester, '/people/move/new?kind=lent');
    expect(find.text('From before'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('You get back ₹500'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Got back'));
    await tester.pumpAndSettle();
    expect(find.text('From before'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(await balances(), {'Ravi': 0});
    expect(await left(), 6050000);
  });

  testWidgets('another month is named before something is lent in it', (
    tester,
  ) async {
    final id = await debts.add(
      name: 'Ravi',
      kind: DebtMoveKind.lent,
      amount: 50000,
      day: calendar.before(april).lastDay,
      calendar: calendar,
    );
    await open(tester);
    await go(tester, '/people/move/$id');
    expect(find.text('This will be saved in March 2027'), findsOneWidget);
    expect(find.textContaining('is left to spend until'), findsNothing);
    expect(
      find.text('Ravi then owes you ₹500.', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('Activity shows and finds both, and opens the right page', (
    tester,
  ) async {
    await dinner(120000, const IPaid(['Anu', 'Ravi', 'Sam']));
    await lend('Zoe', 5000, note: 'Bus', counts: false);
    await open(tester);
    await go(tester, '/activity');
    expect(find.text('Eating out, your share'), findsWidgets);
    expect(find.text('Lent, Dinner'), findsNWidgets(3));
    expect(find.text('Lent, Bus, from before'), findsOneWidget);
    await tester.tap(find.text('Ravi'));
    await tester.pumpAndSettle();
    expect(find.text('Edit expense'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zoe'));
    await tester.pumpAndSettle();
    expect(find.text('What happened'), findsOneWidget);
  });

  testWidgets('a search finds what the rows say happened', (tester) async {
    await dinner(120000, const IPaid(['Anu', 'Ravi', 'Sam']));
    await lend('Zoe', 5000, kind: DebtMoveKind.borrowed);
    await open(tester);
    await go(tester, '/activity');
    Future<void> search(String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    await search('lent');
    expect(find.textContaining('lent, Dinner'), findsNWidgets(3));
    expect(find.text('Zoe'), findsNothing);
    await search('borrowed');
    expect(find.text('Zoe'), findsOneWidget);
    expect(find.text('Ravi'), findsNothing);
    await search('lent ravi');
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.text('Anu'), findsNothing);
  });
}
