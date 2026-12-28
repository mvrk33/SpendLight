import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/loans/loan_sheet.dart';
import 'package:spendlight/ui/big_amount.dart';
import 'package:spendlight/ui/day_field.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late LoanStore loans;

  setUp(() async {
    db = memoryDatabase();
    ledger = LedgerStore(db);
    loans = LoanStore(db);
    await ledger.setSalary(6000000, period: april, onlyThisMonth: false);
  });

  Future<String> bill({String name = 'Car loan', Period? period}) =>
      ledger.addFixed(
        period: period ?? april,
        calendar: calendar,
        name: name,
        planned: 700000,
        categoryId: 'builtin-loans',
        dueDay: 15,
      );

  /// ₹3,00,000 at 12 %, so 1 % a month, with an EMI of ₹7,000.
  Future<String> loan({String? item, int figure = 30000000, int? emi}) async =>
      loans.add(
        name: 'Car loan',
        figure: figure,
        asOf: testToday,
        rate: 1200,
        payment: emi ?? 700000,
        original: 50000000,
        seriesId: item == null
            ? null
            : (await ledger.fixedItem(item))!.seriesId,
      );

  Future<void> go(WidgetTester tester, String path) async {
    unawaited(
      GoRouter.of(
        tester.element(find.byType(Scaffold, skipOffstage: false).first),
      ).push(path),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester,
    String path, {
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
    await go(tester, path);
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);
  Future<void> write(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), text);
    await tester.pumpAndSettle();
  }

  int shown(WidgetTester tester) => tester
      .widget<BigAmount>(find.byType(BigAmount).hitTestable().last)
      .amount!;

  testWidgets('adds a loan with a new bill from what people know', (
    tester,
  ) async {
    await open(tester, '/bills');
    await reachAndTap(tester, find.text('Add a loan'));
    expect(find.text('Make a new bill'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a name'), findsOneWidget);
    await write(tester, 'Name', 'Bike loan');
    expect(find.text('Enter a name'), findsNothing);
    await write(tester, 'EMI', '7000');
    await write(tester, 'Interest rate a year', '12');
    await write(tester, 'Still owed', '300000');
    expect(
      find.textContaining('57 more EMIs, until about January 2032'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final saved = (await loans.all()).single;
    expect(
      (saved.balance, saved.loan.rate, saved.bill!.name),
      (30000000, 1200, 'Bike loan'),
    );
    expect(find.text('Ends about January 2032'), findsOneWidget);
    expect((await ledger.month(april, calendar)).fixed, hasLength(1));
  });

  testWidgets(
    'asks when the first EMI was paid, if it can be what is missing',
    (tester) async {
      await ledger.setSalaryState(SalaryState.received, period: april);
      await ledger.checkBalance(period: april, day: testToday, inHand: 5300000);
      await open(tester, '/loans/new');
      await write(tester, 'Name', 'Bike loan');
      await write(tester, 'EMI', '7000');
      await write(tester, 'Interest rate a year', '12');
      await write(tester, 'Still owed', '300000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('When did you pay Bike loan?'), findsOneWidget);
      expect(await loans.all(), isEmpty);
      await tester.tap(find.text('Before the check'));
      await tester.pumpAndSettle();
      final summary = (await ledger.month(april, calendar)).summary(testToday);
      expect((summary.left, summary.untracked), (5300000, 0));
    },
  );

  testWidgets('asks which bill pays it when it could be one of several', (
    tester,
  ) async {
    await bill();
    final home = await bill(name: 'Home loan');
    await open(tester, '/loans/new');
    expect(find.text('Make a new bill'), findsNothing);
    await write(tester, 'Name', 'Home loan');
    await write(tester, 'EMI', '7000');
    await write(tester, 'Interest rate a year', '12');
    await write(tester, 'Still owed', '300000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Choose which bill pays it.'), findsOneWidget);
    expect(await loans.all(), isEmpty);

    await reachAndTap(tester, find.text('Bill for the EMI'));
    await tester.tap(find.text('Make a new bill'));
    await tester.pumpAndSettle();
    // There is one of that name.
    const twin = 'You already have the bill Home loan.';
    expect(find.textContaining(twin), findsOneWidget);
    await reachAndTap(tester, find.text('Bill for the EMI'));
    await tester.tap(find.textContaining('Home loan: '));
    await tester.pumpAndSettle();
    expect(find.textContaining(twin), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final saved = (await loans.all()).single;
    expect(saved.bill!.itemId, home);
    expect((await ledger.month(april, calendar)).fixed, hasLength(2));
  });

  testWidgets('says when an EMI is too small, and what a rate looks like', (
    tester,
  ) async {
    await open(tester, '/loans/new');
    await write(tester, 'EMI', '3000');
    await write(tester, 'Interest rate a year', '12');
    await write(tester, 'Still owed', '300000');
    expect(
      find.textContaining('The interest is about ₹3,000 a month'),
      findsOneWidget,
    );
    await write(tester, 'Interest rate a year', '120');
    await write(tester, 'Name', 'Loan');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a rate, for example 8.5'), findsOneWidget);
    expect(await loans.all(), isEmpty);
  });

  testWidgets('a bill leads to its loan, and fills in a new one', (
    tester,
  ) async {
    final item = await bill();
    await open(tester, '/bills/item/$item');
    await reachAndTap(tester, find.text('See when this loan ends'));
    expect(find.text('Add a loan'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '7,000'), findsWidgets);
    await write(tester, 'Interest rate a year', '8.5');
    await write(tester, 'Still owed', '300000');
    await tester.tap(find.text('Save').hitTestable());
    await tester.pumpAndSettle();
    final saved = (await loans.all()).single;
    expect(
      (saved.loan.name, saved.loan.rate, saved.loan.payment),
      ('Car loan', 850, 700000),
    );
    expect((await ledger.month(april, calendar)).fixed, hasLength(1));
    await reachAndTap(tester, find.text('Pays Car loan'));
    expect(find.text('Still owed, about'), findsOneWidget);
  });

  testWidgets('the bill of a loan comes every month, and nothing else', (
    tester,
  ) async {
    final item = await bill();
    await loan(item: item);
    await open(tester, '/bills/item/$item');
    const why = 'This bill pays a loan, so it comes every month.';
    expect(find.text(why), findsOneWidget);
    await reachAndTap(tester, find.text('How often'));
    expect(find.text('Every week'), findsNothing);
  });

  testWidgets('a bill that is not monthly is offered no loan', (tester) async {
    final fees = await ledger.addFixed(
      period: april,
      calendar: calendar,
      name: 'Gold loan',
      planned: 700000,
      categoryId: 'builtin-loans',
      rhythm: BillRhythm(BillRepeat.month, 3, Day(2027, 4, 15), dueDay: 15),
    );
    await open(tester, '/bills/item/$fees');
    expect(find.text('See when this loan ends'), findsNothing);
    expect(find.text('Every 3 months'), findsOneWidget);
  });

  testWidgets('keeping an EMI as spending says what it does to the loan', (
    tester,
  ) async {
    final item = await bill();
    await ledger.markPaid(item);
    await open(tester, '/bills/item/$item');
    await reachAndTap(tester, find.text('Delete'));
    expect(find.textContaining('no longer counts for your loan'), findsNothing);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    final id = await loan(item: item);
    await tester.pumpAndSettle();
    expect((await loans.one(id))!.balance, 29600000);
    await reachAndTap(tester, find.text('Delete'));
    expect(
      find.textContaining('no longer counts for your loan'),
      findsOneWidget,
    );
    await tester.tap(find.text('Keep as spending'));
    await tester.pumpAndSettle();
    expect((await loans.one(id))!.balance, 30000000);
    final data = await ledger.month(april, calendar);
    expect(data.fixed, isEmpty);
    expect(data.entries.single.loanId, null);
  });

  testWidgets('does not make a bill in a month that is not set up', (
    tester,
  ) async {
    await bill(period: calendar.before(april));
    await open(tester, '/loans/new');
    // The bill of last month can still be chosen.
    await reachAndTap(tester, find.textContaining('Car loan: '));
    expect(find.text('Make a new bill'), findsNothing);
    await tester.tap(find.text('No bill').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('set up April first'), findsOneWidget);
  });

  testWidgets('something paid extra is one expense and lowers the loan', (
    tester,
  ) async {
    final id = await loan(item: await bill());
    await open(tester, '/loans/item/$id');
    expect(shown(tester), 30000000);
    await tester.tap(find.text('Paid extra'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Amount'), '10000');
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Still owed after this: about ₹2,90,000'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(shown(tester), 29000000);
    final month = await ledger.month(april, calendar);
    expect(month.entries.single.loanId, id);
    expect(month.summary(testToday).left, 4300000);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(shown(tester), 30000000);
    expect((await ledger.month(april, calendar)).entries, isEmpty);
  });

  testWidgets('trying out extra payments saves nothing', (tester) async {
    final id = await loan(item: await bill());
    await open(tester, '/loans/item/$id');
    final before = await db.customSelect('SELECT total_changes() AS n').get();
    await tester.scrollUntilVisible(
      find.text('Same end'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await write(tester, 'Extra amount', '100000');
    expect(
      find.text('Ends 23 months earlier, about January 2030'),
      findsOneWidget,
    );
    await reachAndTap(tester, find.text('Same end'));
    expect(find.textContaining('The EMI goes down to about'), findsOneWidget);
    await reachAndTap(tester, find.text('Every month'));
    expect(find.textContaining('a little each month'), findsOneWidget);
    // What was typed stays.
    expect(find.text('1,00,000'), findsOneWidget);
    final after = await db.customSelect('SELECT total_changes() AS n').get();
    expect(after.single.data, before.single.data);
  });

  testWidgets('says when the bill is not the EMI, and the year of a payment', (
    tester,
  ) async {
    final item = await bill();
    final id = await loan(item: item, emi: 800000);
    await ledger.markPaid(item);
    await open(tester, '/loans/item/$id');
    await tester.scrollUntilVisible(
      find.textContaining('The bill says ₹7,000'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.scrollUntilVisible(
      find.textContaining('15 Apr 2027: '),
      200,
      scrollable: find.byType(Scrollable).first,
    );
  });

  testWidgets('a sheet that a lock closes while it reads does no harm', (
    tester,
  ) async {
    final id = await loan(item: await bill());
    for (final path in ['/loans/new', '/loans/item/$id/edit']) {
      await open(tester, '/bills');
      final router = GoRouter.of(
        tester.element(find.byType(Scaffold, skipOffstage: false).first),
      );
      // Everything the sheet asks for has to wait for this.
      final free = Completer<void>();
      final busy = db.transaction(() => free.future);
      unawaited(router.push(path));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(LoanSheet), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      free.complete();
      await busy;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('nor does a lock while an extra payment is saved', (
    tester,
  ) async {
    final id = await loan(item: await bill());
    await open(tester, '/loans/item/$id/extra');
    await tester.enterText(field('Amount'), '10000');
    final free = Completer<void>();
    final busy = db.transaction(() => free.future);
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    free.complete();
    await busy;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect((await ledger.month(april, calendar)).entries, isEmpty);
  });

  testWidgets('promises no end from a balance that is older than an EMI', (
    tester,
  ) async {
    await open(tester, '/loans/new');
    await write(tester, 'EMI', '7000');
    await write(tester, 'Interest rate a year', '12');
    await write(tester, 'Still owed', '300000');
    expect(find.textContaining('57 more EMIs'), findsOneWidget);
    final field = tester.widget<DayField>(find.byType(DayField));
    field.onChanged(Day(2027, 1, 12));
    await tester.pumpAndSettle();
    expect(find.textContaining('more EMIs'), findsNothing);
    // That an EMI is too small is true from any day.
    await write(tester, 'EMI', '3000');
    expect(find.textContaining('the loan never ends'), findsOneWidget);
  });

  testWidgets('the bill ends with the loan after a tap, not before', (
    tester,
  ) async {
    final item = await bill();
    final id = await loan(item: item);
    Future<Day?> end() async =>
        (await ledger.seriesOf((await ledger.fixedItem(item))!)).lastDay;
    await open(tester, '/loans/item/$id');
    expect(await end(), null);
    await reachAndTap(tester, find.text('Set to December 2031'));
    expect(await end(), Day(2031, 12, 31));
    expect(find.text('End the bill with the loan?'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await end(), null);
  });

  testWidgets('what rounding leaves after the last EMI brings no other', (
    tester,
  ) async {
    final item = await ledger.addFixed(
      period: april,
      calendar: calendar,
      name: 'Car loan',
      planned: 700000,
      categoryId: 'builtin-loans',
      dueDay: 10,
    );
    final id = await loans.add(
      name: 'Car loan',
      figure: 710000,
      asOf: Day(2027, 4, 1),
      rate: 0,
      payment: 700000,
      seriesId: (await ledger.fixedItem(item))!.seriesId,
    );
    await open(tester, '/loans/item/$id');
    expect(find.text('Ends about April 2027'), findsOneWidget);
    expect(find.text('Is Car loan paid off?'), findsNothing);

    await ledger.markPaid(item);
    await tester.pumpAndSettle();
    // The rest stays in sight, and could still be paid.
    expect(shown(tester), 10000);
    expect(find.text('Is Car loan paid off?'), findsOneWidget);
    expect(find.text('Paid extra'), findsOneWidget);
    expect(find.textContaining('more EMI'), findsNothing);
    expect(find.textContaining('May 2027'), findsNothing);
    expect((await loans.all()).single.isClosed, isFalse);

    await reachAndTap(tester, find.text('It is paid off'));
    await tester.tap(find.text('It is paid off').last);
    await tester.pumpAndSettle();
    expect((await loans.all()).single.isClosed, isTrue);
    expect(
      (await ledger.seriesOf((await ledger.fixedItem(item))!)).lastDay,
      april.lastDay,
    );
  });

  testWidgets('takes over the balance of the bank', (tester) async {
    final id = await loan(item: await bill());
    await open(tester, '/loans/item/$id');
    await reachAndTap(tester, find.text('Correct the balance'));
    // Only the balance is asked for.
    expect(field('Name'), findsNothing);
    await tester.enterText(field('Still owed'), '295000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await loans.one(id))!.balance, 29500000);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await loans.one(id))!.balance, 30000000);
  });

  testWidgets('can be paid off, brought back and removed', (tester) async {
    final item = await bill();
    final id = await loan(item: item);
    await open(tester, '/loans/item/$id');
    Future<void> choose(String action) async {
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(action).last);
      await tester.pumpAndSettle();
    }

    await choose('Paid off');
    expect(find.textContaining('is not copied to new months'), findsOneWidget);
    await tester.tap(find.text('It is paid off'));
    await tester.pumpAndSettle();
    expect((await loans.one(id))!.isClosed, isTrue);
    expect(find.text('Paid extra'), findsNothing);
    await choose('Not paid off yet');
    expect((await loans.one(id))!.isClosed, isFalse);
    await choose('Remove loan');
    expect(await loans.all(), isEmpty);
    expect(await ledger.fixedItem(item), isNotNull);
    expect(find.text('Still owed, about'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await loans.all(), hasLength(1));
  });

  testWidgets('says that a loan is gone, that it never ends, or is over', (
    tester,
  ) async {
    await open(tester, '/loans/item/none');
    expect(find.text('This loan is no longer here.'), findsOneWidget);
    await go(tester, '/loans/item/${await loan(emi: 300000)}');
    expect(find.text('This EMI never pays it off'), findsOneWidget);
    expect(find.text('No bill pays this loan'), findsOneWidget);
    expect(find.text('Same end'), findsNothing);
    await go(tester, '/loans/item/${await loan(figure: 0)}');
    expect(find.text('Nothing left to pay'), findsOneWidget);
    expect(find.text('What if I pay extra?'), findsNothing);
  });

  testWidgets('gives no amounts away while they are hidden', (tester) async {
    final item = await bill();
    final id = await loan(item: item);
    await ledger.markPaid(item);
    await SettingsStore(db).setHideAmounts(true);
    for (final path in ['/bills', '/loans/item/$id', '/bills/item/$item']) {
      await open(tester, path);
      // An empty field has the sign, but no amount.
      expect(find.textContaining(RegExp(r'₹\d')), findsNothing, reason: path);
      expect(find.text('What you still owe'), findsNothing);
      expect(
        find.textContaining('7,000'),
        path.contains('bills/item') ? findsWidgets : findsNothing,
      );
    }
  });

  testWidgets('the pages fit and are readable with large text', (tester) async {
    final item = await bill();
    final id = await loan(item: item);
    await ledger.markPaid(item);
    for (final brightness in Brightness.values) {
      for (final path in [
        '/bills',
        '/loans/item/$id',
        '/loans/item/$id/edit',
        '/loans/item/$id/edit?balance',
        '/loans/item/$id/extra',
        '/loans/new',
      ]) {
        await open(
          tester,
          path,
          textScale: 2,
          size: const Size(840, 1800),
          brightness: brightness,
        );
        await expectAccessible(tester);
        await tester.pumpWidget(const SizedBox());
      }
    }
  });

  test('a copied month keeps paying the loan', () async {
    final item = await bill();
    final id = await loan(item: item);
    await ledger.markPaid(item);
    final may = calendar.after(april);
    await ledger.startMonth(
      period: may,
      copy: [
        for (final row in CopyPlan.of(
          from: await ledger.copySources(april),
          to: may,
          calendar: calendar,
          existing: const {},
        ).ready)
          (row: row, planned: row.source.planned),
      ],
    );
    await ledger.markPaid((await ledger.month(may, calendar)).fixed.single.id);
    expect((await loans.one(id))!.steps, hasLength(2));
  });
}
