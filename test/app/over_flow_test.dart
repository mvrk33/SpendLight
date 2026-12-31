/// A month in which more went out than came in, with a card bill in it.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/member_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/pay_plan.dart';
import 'package:spendlight/features/entry/category_grid.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/entry/expense_slip.dart';
import 'package:spendlight/features/entry/open_bills.dart';
import 'package:spendlight/ui/nav_bar.dart';

import '../../tool/preview/stage.dart' show loadFonts;
import 'pump_app.dart';

const _draws = bool.fromEnvironment('DRAW');

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUpAll(loadFonts);

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    await store.setSalary(10000000, period: april, onlyThisMonth: false);
    for (final (name, amount, category) in [
      ('Home loan EMI', 5000000, 'loans'),
      ('Wi-Fi', 120000, 'utilities'),
      ('Groceries', 500000, 'groceries'),
    ]) {
      final id = await store.addFixed(
        period: april,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-$category',
      );
      await store.markPaid(id);
    }
    for (final (amount, category, note) in [
      (4300016, 'other', 'CRED'),
      (1834700, 'cardBill', ''),
    ]) {
      await store.addEntry(
        amount: amount,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-$category',
        note: note,
      );
    }
  });

  Future<void> open(WidgetTester tester) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    size: const Size(1125, 2448),
    brightness: Brightness.dark,
    clock: () => DateTime(2027, 4, 12, 9, 10),
  );

  var pictures = 0;
  Future<void> shoot(WidgetTester tester) async {
    if (!_draws) return;
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await tester.pumpAndSettle();
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final bounds = tester.binding.renderViews.first.paintBounds;
    await tester.runAsync(() async {
      final image = await layer.toImage(bounds, pixelRatio: 0.6);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('build/over/${++pictures}.png');
      await file.create(recursive: true);
      await file.writeAsBytes(png!.buffer.asUint8List());
    });
  }

  testWidgets('Home says what came in, what went out, and what that makes', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Left to spend'), findsOneWidget);
    expect(find.text('More went out than came in'), findsOneWidget);
    expect(find.text('₹1,00,000'), findsWidgets);
    expect(find.text('₹1,17,547.16'), findsOneWidget);
    await shoot(tester);
    for (final tab in ['Plan', 'Spending', 'Coming up']) {
      await tester.tap(
        find.descendant(of: find.byType(NavBar), matching: find.text(tab)),
      );
      await tester.pumpAndSettle();
      await shoot(tester);
      if (tab == 'Plan') {
        expect(find.text('Card bills and cash'), findsOneWidget);
        expect(find.text('₹18,347'), findsOneWidget);
        expect(find.text('₹17,547 more than you have'), findsOneWidget);
      }
    }
    await SettingsStore(db).setInsightTables(true);
    await tester.tap(
      find.descendant(of: find.byType(NavBar), matching: find.text('Spending')),
    );
    await tester.pumpAndSettle();
    await shoot(tester);
  });

  test('the parts of the plan always make up the whole', () async {
    final data = await store.month(april, calendar);
    final plan = PayPlan.of(data.summary(testToday), bills: data.input().fixed);
    expect(plan.unsorted, 1834700);
    expect(
      plan.payments +
          plan.needs +
          plan.wants +
          plan.later +
          plan.unsorted +
          plan.untracked +
          plan.lent +
          plan.rest,
      plan.total,
    );
  });

  testWidgets('a payment that is there under another category is noticed', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    Finder here(Finder what) =>
        find.descendant(of: find.byType(EntrySheet), matching: what);
    await tester.enterText(here(find.byType(TextField)), '43000.16');
    await tester.pumpAndSettle();
    // What there is, and what there is with this one in it.
    expect(here(find.text('Balance')), findsOneWidget);
    expect(here(find.textContaining('17,547.16')), findsOneWidget);
    expect(here(find.textContaining('60,547.32')), findsOneWidget);
    await tester.tap(here(find.text('Groceries')).first);
    await tester.pumpAndSettle();
    if (here(find.text('Save')).evaluate().isNotEmpty) {
      await tester.tap(here(find.text('Save')));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('lready'), findsOneWidget);
  });

  testWidgets('number keys have room for the way back', (tester) async {
    await numberKeys(db);
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    expect(find.text('Type in one line'), findsOneWidget);
    await shoot(tester);
  });

  testWidgets('an expense is a slip, and each change is saved at once', (
    tester,
  ) async {
    await MemberStore(db).add('Papa');
    for (final (months, amount, note) in [
      (-1, 3650000, 'CRED'),
      (-2, 2900000, 'cred'),
      (-3, 3300000, 'CRED'),
      (-3, 90000, 'Bag'),
    ]) {
      await store.addEntry(
        amount: amount,
        day: calendar.step(april, months).start,
        calendar: calendar,
        categoryId: 'builtin-other',
        note: note,
      );
    }
    Future<EntryRow> stored() async => (await db.select(db.entries).get())
        .firstWhere((e) => e.amount == 4300016);
    Finder slip(String text) => find.descendant(
      of: find.byType(ExpenseSlip),
      matching: find.text(text),
    );

    await open(tester);
    await reachAndTap(tester, find.text('CRED').first);
    expect(slip('₹43,000.16'), findsWidgets);
    await shoot(tester);
    // The other list is in the same place.
    final height = tester.getSize(find.byType(PageView).last).height;
    await tester.drag(find.byType(PageView).last, const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(slip('1 Mar'), findsOneWidget);
    expect(tester.getSize(find.byType(PageView).last).height, height);
    await shoot(tester);
    await tester.tap(slip('CRED before'));
    await tester.pumpAndSettle();

    await tester.tap(slip('Category'));
    await tester.pumpAndSettle();
    await shoot(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(CategoryGrid),
        matching: find.text('Loans'),
      ),
    );
    await tester.pumpAndSettle();
    expect((await stored()).categoryId, 'builtin-loans');
    expect(slip('Loans'), findsWidgets);
    await shoot(tester);
    // Still here after Undo, as it was before.
    await tester.tap(find.text('Undo').last);
    await tester.pumpAndSettle();
    expect((await stored()).categoryId, 'builtin-other');
    expect(slip('Other'), findsWidgets);

    await tester.tap(slip('Everyone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papa').last);
    await tester.pumpAndSettle();
    expect((await stored()).memberId, isNotNull);

    await tester.tap(slip('Note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Card');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect((await stored()).note, 'Card');

    await tester.tap(slip('₹43,000.16').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '500');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(slip('₹500'), findsWidgets);

    await tester.tap(slip('Delete'));
    await tester.pumpAndSettle();
    expect(find.byType(ExpenseSlip), findsNothing);
    expect(find.text('Card'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Card'), findsOneWidget);
  });

  testWidgets('a first month is compared with what else is in it', (
    tester,
  ) async {
    await store.addEntry(
      amount: 53900,
      day: april.start,
      calendar: calendar,
      categoryId: 'builtin-other',
      note: 'Courier',
    );
    await open(tester);
    await reachAndTap(tester, find.text('CRED').first);
    expect(find.text('Other, April'), findsOneWidget);
    await shoot(tester);
    // Nothing is like it, so it stands beside the rest of the month.
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Card bill').first);
    expect(find.text('April 2027'), findsOneWidget);
    expect(find.text('Loans'), findsOneWidget);
    await shoot(tester);
  });

  testWidgets('a part of the ring says what it is', (tester) async {
    await open(tester);
    await tester.tap(
      find.descendant(of: find.byType(NavBar), matching: find.text('Plan')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your pay'), findsOneWidget);
    final ring = tester.getRect(
      find.byWidgetPredicate((w) => w is AspectRatio && w.aspectRatio == 2),
    );
    await tester.tapAt(ring.bottomLeft + const Offset(13, -20));
    await tester.pumpAndSettle();
    expect(find.text('Bills, 56%'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
    await shoot(tester);
    await tester.tapAt(ring.bottomRight + const Offset(-13, -20));
    await tester.pumpAndSettle();
    expect(find.text('Card bills and cash, 18%'), findsOneWidget);
    // Anywhere else shows the whole again.
    await tester.tapAt(ring.bottomCenter + const Offset(0, -20));
    await tester.pumpAndSettle();
    expect(find.text('Your pay'), findsOneWidget);
  });

  testWidgets('a card without a bill can get one, which is ticked then', (
    tester,
  ) async {
    await open(tester);
    Finder here(Finder what) =>
        find.descendant(of: find.byType(EntrySheet), matching: what);
    Future<void> add(String line) async {
      await tester.tap(find.byTooltip('Add expense'));
      await tester.pumpAndSettle();
      await tester.enterText(here(find.byType(TextField)), line);
      await tester.pumpAndSettle();
      await tester.tap(here(find.text('All')));
      await tester.pumpAndSettle();
      await reachAndTap(tester, here(find.text('Card bill')).last);
    }

    await add('21500');
    await shoot(tester);
    await reachAndTap(tester, here(find.text('Add a bill')));
    expect(find.text('21,500'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'HDFC card');
    await reachAndTap(tester, find.text('Save'));
    await add('21500');
    await reachAndTap(tester, here(find.text('Tick HDFC card')));
    final data = await store.month(april, calendar);
    final bill = data.fixed.firstWhere((b) => b.name == 'HDFC card');
    expect(
      (bill.status, bill.actual ?? bill.planned),
      (FixedStatus.paid, 2150000),
    );
    // A purchase is not asked.
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await tester.enterText(here(find.byType(TextField)), 'petrol 500');
    await tester.pumpAndSettle();
    expect(find.byType(OpenBills), findsNothing);
  });

  testWidgets('an open EMI is ticked and not added once more', (tester) async {
    final car = await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Car EMI',
      planned: 1450000,
      categoryId: 'builtin-loans',
      dueDay: 20,
    );
    await open(tester);
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    Finder here(Finder what) =>
        find.descendant(of: find.byType(EntrySheet), matching: what);
    await tester.enterText(here(find.byType(TextField)), '14455');
    await tester.pumpAndSettle();
    await tester.tap(here(find.text('All')));
    await tester.pumpAndSettle();
    await reachAndTap(tester, here(find.text('Loans')).last);
    expect(here(find.text('Which bill was this?')), findsOneWidget);
    await shoot(tester);
    final before = (await db.select(db.entries).get()).length;
    await reachAndTap(tester, here(find.text('Tick Car EMI')));
    final bill = (await store.fixedItem(car))!;
    expect((bill.status, bill.actual), (FixedStatus.paid, 1445500));
    expect(await db.select(db.entries).get(), hasLength(before));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the slip is accessible at $scale', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: false),
        size: const Size(945, 2100),
        textScale: scale,
        clock: () => DateTime(2027, 4, 12, 9, 10),
      );
      await reachAndTap(tester, find.text('CRED').first);
      expect(find.byType(ExpenseSlip), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
