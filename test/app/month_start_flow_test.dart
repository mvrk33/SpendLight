/// Months that start by themselves, money that comes every month, and what a
/// card asks for.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/card_due.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/monthly_income.dart';
import 'package:spendlight/domain/quick_entry.dart';
import 'package:spendlight/features/bills/card_due_sheet.dart';
import 'package:spendlight/ui/amount_field.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);

void main() {
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;
  late FakeQuickAdd quick;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    quick = FakeQuickAdd();
    await store.setSalary(6000000, period: march, onlyThisMonth: false);
  });

  Future<String> bill(
    String name,
    int planned, {
    String category = 'builtin-home',
    int? dueDay,
  }) => store.addFixed(
    period: march,
    calendar: calendar,
    name: name,
    planned: planned,
    categoryId: category,
    dueDay: dueDay,
  );

  Future<void> open(
    WidgetTester tester, {
    bool starts = true,
    double textScale = 1,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    startsMonths: starts,
    quick: quick,
    textScale: textScale,
    clock: () => DateTime(2027, 4, 12, 9, 10),
  );

  Future<MonthData> now() => store.month(april, calendar);
  Future<int> left() async => (await now()).summary(testToday).left;

  group('a new month', () {
    testWidgets('starts like the one before, once, with Undo', (tester) async {
      final rent = await bill('Rent', 1000000);
      await store.markPaid(rent);
      await settings.setMonthlyIncome(
        const MonthlyIncome(
          name: 'Wife salary',
          amount: 4500000,
          dayOfMonth: 3,
        ),
      );
      await open(tester);
      expect((await now()).isSetUp, isTrue);
      expect(await left(), 6000000 + 4500000 - 1000000);
      final came = (await now()).entries.single;
      expect(
        (came.note, came.day, came.kind),
        ('Wife salary', Day(2027, 4, 3), EntryKind.income),
      );
      expect(find.textContaining('1 bill this month'), findsOneWidget);
      leaveApp(tester);
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect((await now()).entries, hasLength(1));

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await now()).entries, isEmpty);
      expect((await now()).needsSetup, isTrue);
      // It does not insist.
      leaveApp(tester);
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect((await now()).needsSetup, isTrue);
      expect(find.text('Set up April'), findsOneWidget);
    });

    testWidgets('waits for the user where that is wanted', (tester) async {
      await bill('Rent', 1000000);
      await open(tester, starts: false);
      expect((await now()).needsSetup, isTrue);
      await settings.setMonthlyIncome(
        const MonthlyIncome(
          name: 'Wife salary',
          amount: 4500000,
          dayOfMonth: 3,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Set up April'));
      await tester.pumpAndSettle();
      expect(find.text('Wife salary'), findsOneWidget);
      expect(find.text('₹95,000'), findsWidgets);
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      expect(await left(), 9500000);
    });

    testWidgets('asks about bills that were never ticked', (tester) async {
      final car = await bill('Car', 1450000, dueDay: 5);
      await bill('Rent', 1000000);
      await open(tester);
      expect(find.text('Not ticked in March'), findsOneWidget);
      expect(find.text('Car, Rent'), findsOneWidget);
      final before = await left();
      await reachAndTap(tester, find.text('It is paid'));
      final item = (await store.fixedItem(car))!;
      expect(item.status, FixedStatus.paid);
      expect(
        Day.of(DateTime.fromMillisecondsSinceEpoch(item.paidAt!)),
        Day(2027, 3, 5),
      );
      expect(await left(), before);
      expect(find.textContaining('Not ticked in March'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await store.fixedItem(car))!.status, FixedStatus.open);
      await reachAndTap(tester, find.text('Not now').first);
      expect(find.textContaining('Not ticked in March'), findsNothing);
    });
  });

  testWidgets('months in which nobody opened the app are filled in', (
    tester,
  ) async {
    // Only January is there.
    final january = calendar.step(april, -3);
    await store.setSalary(6000000, period: january, onlyThisMonth: false);
    final car = await store.addFixed(
      period: january,
      calendar: calendar,
      name: 'Car',
      planned: 1000000,
      categoryId: 'builtin-loans',
      dueDay: 5,
    );
    await store.markPaid(car);
    await open(tester);
    for (final (back, carry) in [(-2, 5000000), (-1, 10000000)]) {
      final month = await store.month(calendar.step(april, back), calendar);
      expect(month.fixed.single.name, 'Car');
      expect(month.carryIn, carry);
    }
    // The question about what is left is asked once, about all of it.
    expect(await left(), 5000000);
    expect(find.textContaining('₹1,50,000'), findsOneWidget);
    // The oldest first.
    expect(find.text('Not ticked in February'), findsOneWidget);
    await reachAndTap(tester, find.text('It is paid'));
    expect(find.text('Not ticked in March'), findsOneWidget);
    await reachAndTap(tester, find.text('Not now').first);
    expect(find.textContaining('Not ticked'), findsNothing);
  });

  testWidgets('what came last month too is offered for every month', (
    tester,
  ) async {
    await store.addEntry(
      kind: EntryKind.income,
      amount: 4500000,
      day: Day(2027, 3, 3),
      calendar: calendar,
      note: 'Wife salary',
    );
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Received'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '45000');
    await tester.enterText(find.byType(TextField).last, 'wife salary');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('wife salary came last month too.'), findsOneWidget);
    await tester.tap(find.text('Add it every month'));
    await tester.pumpAndSettle();
    expect((await settings.monthlyIncomes()).single.amount, 4500000);
  });

  testWidgets('extra income can come every month, and stop again', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Received'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '45000');
    await tester.enterText(find.byType(TextField).last, 'Wife salary');
    await tester.tap(find.text('Every month'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final all = await settings.monthlyIncomes();
    expect(
      (all.single.name, all.single.amount, all.single.dayOfMonth),
      ('Wife salary', 4500000, 12),
    );
    await reachAndTap(tester, find.text('Wife salary'));
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await settings.monthlyIncomes(), isEmpty);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await settings.monthlyIncomes()).single.amount, 4500000);
  });

  testWidgets('a form keeps what was typed when a thumb slips', (tester) async {
    await open(tester);
    await reachAndTap(tester, find.text('Add a bill').first);
    await tester.enterText(find.byType(TextFormField).first, 'LIC premium');
    await tester.pumpAndSettle();
    await tester.fling(
      find.text('Add a bill').last,
      const Offset(0, 600),
      2000,
    );
    await tester.pumpAndSettle();
    expect(find.text('LIC premium'), findsOneWidget);
    // Nor by a tap beside it.
    await tester.tapAt(const Offset(200, 30));
    await tester.pumpAndSettle();
    expect(find.text('LIC premium'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('LIC premium'), findsNothing);
  });

  testWidgets('Home says that a bill is late', (tester) async {
    await bill('Car', 1450000, dueDay: 5);
    await bill('Gym', 100000, dueDay: 20);
    await open(tester);
    expect(find.text('Was due 5 Apr'), findsOneWidget);
    expect(find.text('20 Apr'), findsOneWidget);
  });

  group('a card', () {
    late String phone;

    Future<FixedItemRow> item(String name) async =>
        (await now()).fixed.firstWhere((one) => one.name == name);

    setUp(() async {
      await bill('HDFC card', 1200000, category: 'builtin-cardBill');
      phone = await bill('Phone on HDFC', 250000, category: 'builtin-loans');
      await store.addEntry(
        amount: 600000,
        day: Day(2027, 3, 28),
        calendar: calendar,
        categoryId: 'builtin-groceries',
        note: 'Kirana',
      );
    });

    testWidgets('asks for its due, and counts nothing twice', (tester) async {
      expect(phone, isNotEmpty);
      await open(tester);
      // 60,000 less the card of last month and the EMI.
      expect(await left(), 6000000 - 1200000 - 250000);
      await reachAndTap(tester, find.text("Enter this month's due").first);
      expect(find.text('Last month: ₹12,000'), findsOneWidget);
      await tester.enterText(find.byType(AmountField), '15000');
      await tester.pumpAndSettle();
      // The EMI has the name of the card, so it is ticked.
      expect(find.text('₹12,500 counts as this bill'), findsOneWidget);
      await tester.tap(find.text('Kirana'));
      await tester.pumpAndSettle();
      expect(find.text('₹6,500 counts as this bill'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.byType(CardDueSheet), findsNothing);
      expect((await item('HDFC card')).planned, 650000);
      expect(await left(), 6000000 - 650000 - 250000);
      expect(find.text("Enter this month's due"), findsNothing);

      // The bank gets all of it, and the receipt says so.
      quick.inbox['a'] = SharedReceipt(
        id: 'a',
        amount: 1500000,
        note: 'Card bill HDFC Bank',
        isCardBill: true,
        day: testToday,
        at: 1,
      );
      quick.tell();
      await tester.pumpAndSettle();
      final paid = await item('HDFC card');
      expect((paid.status, paid.actual), (FixedStatus.paid, 650000));
      expect(await left(), 6000000 - 650000 - 250000);
    });

    testWidgets('remembers what is bought with it', (tester) async {
      final last = (await store.month(march, calendar)).fixed.first;
      final kirana = (await store.month(march, calendar)).entries.single;
      await settings.setCardDue(
        last.id,
        CardDue(due: 1200000, counted: 600000, parts: {kirana.id}),
      );
      for (final (note, amount) in [('kirana', 300000), ('Milk', 5000)]) {
        await store.addEntry(
          amount: amount,
          day: Day(2027, 4, 10),
          calendar: calendar,
          categoryId: 'builtin-groceries',
          note: note,
        );
      }
      await open(tester);
      await reachAndTap(tester, find.text("Enter this month's due").first);
      await tester.enterText(find.byType(AmountField), '15000');
      await tester.pumpAndSettle();
      // The EMI and the new groceries. Those of last time were on that bill.
      expect(find.text('₹9,500 counts as this bill'), findsOneWidget);
      expect(find.text('Kirana'), findsNothing);
      expect(find.text('Milk'), findsOneWidget);
    });

    testWidgets('does not take more off than there is', (tester) async {
      await open(tester);
      await reachAndTap(tester, find.text("Enter this month's due").first);
      await tester.enterText(find.byType(AmountField), '2000');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('What is ticked is more than the due.'), findsOneWidget);
      expect((await item('HDFC card')).planned, 1200000);
      expect(await settings.cardDues(), isEmpty);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('its page is accessible at $scale', (tester) async {
        await open(tester, textScale: scale);
        await reachAndTap(tester, find.text("Enter this month's due").first);
        await expectAccessible(tester);
      });
    }
  });

  test('what is stored and damaged is left out', () {
    expect(
      MonthlyIncome.listFrom([
        1,
        {'name': 'a'},
        null,
      ]),
      isEmpty,
    );
    expect(CardDue.allFrom({'a': 1, 'b': <String, Object?>{}}), isEmpty);
    final due = CardDue(due: 5, counted: 7, parts: {'x'});
    expect((due.rest, due.restOf(10)), (0, 3));
    expect(CardDue.allFrom({'a': due.toStored()})['a']!.parts, {'x'});
    // The 31st in a short month.
    const income = MonthlyIncome(name: '', amount: 1, dayOfMonth: 31);
    expect(income.dayIn(april), Day(2027, 4, 30));
  });
}
