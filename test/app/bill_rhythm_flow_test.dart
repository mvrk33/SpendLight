import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/coming_up.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final may = calendar.after(april);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = memoryDatabase();
    store = LedgerStore(db);
  });

  Future<String> bill(
    String name,
    int amount,
    BillRepeat repeat,
    int every,
    Day first,
  ) => store.addFixed(
    period: april,
    calendar: calendar,
    name: name,
    planned: amount,
    categoryId: 'builtin-home',
    rhythm: BillRhythm(repeat, every, first),
  );

  Future<void> maid() =>
      bill('Maid', 50000, BillRepeat.week, 1, Day(2027, 4, 2));

  Future<void> open(
    WidgetTester tester,
    String path, {
    double textScale = 1,
    Size size = const Size(1080, 2400),
  }) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      textScale: textScale,
      size: size,
    );
    if (path == '/') return;
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).last)).push(path),
    );
    await tester.pumpAndSettle();
  }

  Future<void> undo(WidgetTester tester) async {
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
  }

  testWidgets('a weekly bill is one row that unfolds', (tester) async {
    await maid();
    await open(tester, '/bills');
    expect(find.text('1 bill'), findsOneWidget);
    expect(find.text('₹500 each, 0 of 5 paid, next on 2 Apr'), findsOneWidget);
    expect(find.text('₹2,500'), findsWidgets);
    expect(find.byType(CheckCircle), findsNothing);

    await tester.tap(find.text('Maid').first);
    await tester.pumpAndSettle();
    expect(find.byType(CheckCircle), findsNWidgets(5));
    await tester.tap(find.byType(CheckCircle).at(1));
    await tester.pumpAndSettle();
    expect(find.text('₹500 each, 1 of 5 paid, next on 2 Apr'), findsOneWidget);
    final paid = (await store.month(april, calendar)).fixed[1];
    expect((paid.dueDate, paid.status), (Day(2027, 4, 9), FixedStatus.paid));
  });

  testWidgets('a yearly bill is added for a later month, and changed there', (
    tester,
  ) async {
    await maid();
    await open(tester, '/bills/new');
    await tester.enterText(find.byType(EditableText).at(0), 'Insurance');
    await tester.enterText(find.byType(EditableText).at(1), '12,000');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Every month'));
    await tester.scrollUntilVisible(
      find.text('Every year'),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Every year').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('After that on 12 Apr 2028'), findsOneWidget);
    await reachAndTap(tester, find.text('12 Apr 2027'));
    await tester.tap(find.byTooltip('Next month').hitTestable().last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').hitTestable().last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not due in April.'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).last)).push('/bills'),
    );
    await tester.pumpAndSettle();
    expect(find.text('May'), findsOneWidget);
    expect(find.text('Every year, next on 20 May'), findsOneWidget);
    await reachAndTap(tester, find.text('Insurance'));
    expect(find.text('Edit bill'), findsOneWidget);
    expect(find.text('Skipped'), findsNothing);
    await tester.enterText(find.byType(EditableText).at(1), '13,000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('₹13,000'), findsOneWidget);

    await reachAndTap(tester, find.text('Insurance'));
    await reachAndTap(tester, find.text('End this bill'));
    expect(find.text('Insurance has ended'), findsOneWidget);
    expect(find.text('Insurance'), findsNothing);
    await undo(tester);
    expect(find.text('Insurance'), findsOneWidget);
  });

  testWidgets('something is planned once, from the page for an expense', (
    tester,
  ) async {
    await maid();
    await open(tester, '/entry/new');
    await tester.enterText(
      find.byType(EditableText).first,
      'bike service 1500',
    );
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('To pay'));
    expect(find.text('Plan a payment'), findsOneWidget);
    expect(find.text('Once'), findsOneWidget);
    expect(find.text('Last payment month'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final item = (await store.month(
      april,
      calendar,
    )).fixed.singleWhere((item) => item.name.toLowerCase().startsWith('bike'));
    expect(item.planned, 150000);
    final series = await store.seriesOf(item);
    expect(series.rhythm.isOnce, isTrue);
    expect(series.rhythm.isYearly, isFalse);
    // It is not there again a year later.
    final later = calendar.containing(Day(2028, 4, 15));
    expect(
      (await store.billWithRhythm(item.seriesId))?.nextFrom(later.start),
      isNull,
    );
  });

  testWidgets('a scheme ends after so many payments', (tester) async {
    await maid();
    await open(tester, '/bills/new');
    await tester.enterText(find.byType(EditableText).at(0), 'Gold');
    await tester.enterText(find.byType(EditableText).at(1), '5,000');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('No due day'));
    await tester.tap(find.text('5').hitTestable().last);
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Until I end it'));
    await tester.scrollUntilVisible(
      find.textContaining('11 times, '),
      100,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.textContaining('11 times, ').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final item = (await store.month(
      april,
      calendar,
    )).fixed.singleWhere((item) => item.name == 'Gold');
    final last = (await store.seriesOf(item)).lastDay!;
    // Today is 12 April, so the first is in May.
    expect(last, Day(2028, 3, 5));
  });

  testWidgets('an ordinary bill keeps its sheet, with one row more', (
    tester,
  ) async {
    await open(tester, '/bills/new');
    expect(find.text('Every month'), findsOneWidget);
    expect(find.text('Due day of the month'), findsOneWidget);
    expect(find.text('Next payment'), findsNothing);
    await tester.enterText(find.byType(EditableText).at(0), 'Rent');
    await tester.enterText(find.byType(EditableText).at(1), '18,000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final item = (await store.month(april, calendar)).fixed.single;
    expect((await store.seriesOf(item)).firstDue, isNull);
  });

  testWidgets('one payment is deleted, or all from there on', (tester) async {
    await maid();
    final items = (await store.month(april, calendar)).fixed;
    await open(tester, '/bills/item/${items[2].id}');
    expect(find.text('Payment of 16 Apr'), findsOneWidget);
    // Not what all five would make: some may be paid, skipped or deleted.
    expect(find.textContaining('together'), findsNothing);
    expect(find.text('After that on 23 Apr 2027'), findsOneWidget);
    await reachAndTap(tester, find.text('Delete this payment'));
    expect(find.text('Maid of 16 Apr deleted'), findsOneWidget);
    expect((await store.month(april, calendar)).fixed, hasLength(4));
    await undo(tester);
    expect((await store.month(april, calendar)).fixed, hasLength(5));

    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).last))
          .push('/bills/item/${items[2].id}'),
    );
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('End this bill'));
    expect((await store.month(april, calendar)).fixed, hasLength(2));
    await undo(tester);
    expect((await store.month(april, calendar)).fixed, hasLength(5));
  });

  testWidgets('opening and saving a bill changes nothing about its days', (
    tester,
  ) async {
    await maid();
    final items = (await store.month(april, calendar)).fixed;
    await store.markPaid(items[0].id);
    for (final item in items.take(2)) {
      await open(tester, '/bills/item/${item.id}');
      final before = await store.seriesOf(item);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await store.seriesOf(item), before);
    }
    expect(
      [
        for (final item in (await store.month(april, calendar)).fixed)
          item.dueDate!.day,
      ],
      [2, 9, 16, 23, 30],
    );
  });

  testWidgets('a bill never ends before it began without a word', (
    tester,
  ) async {
    const over = 'The last payment is before this day, so nothing more is due.';
    final series = (await store.fixedItem(
      await bill('Insurance', 900, BillRepeat.month, 12, Day(2027, 5, 20)),
    ))!.seriesId;
    await db.customStatement(
      "UPDATE fixed_series SET last_day = '2027-05-25' WHERE id = ?",
      [series],
    );
    await open(tester, '/bills/series/$series');
    // One payment is left, and then the month of the last one is asked.
    await reachAndTap(tester, find.text('May 2027'));
    await tester.tap(find.text('April 2027').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text(over), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text(over), findsNWidgets(2));
    expect((await store.billWithRhythm(series))!.lastDay, Day(2027, 5, 25));
  });

  testWidgets('a bill that was paid for the last time can be saved', (
    tester,
  ) async {
    await maid();
    final items = (await store.month(april, calendar)).fixed;
    await store.markPaid(items[0].id);
    await store.endBill(items[0].seriesId, from: items[1].dueDate!);
    await open(tester, '/bills/item/${items[0].id}');
    expect(find.textContaining('nothing more is due'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).at(1), 'Cook');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final left = (await store.month(april, calendar)).fixed.single;
    expect((left.name, left.status), ('Cook', FixedStatus.paid));
  });

  testWidgets('the bills do not ask for a first one when one comes later', (
    tester,
  ) async {
    await bill('Insurance', 900, BillRepeat.month, 12, Day(2027, 5, 20));
    await open(tester, '/bills');
    expect(find.text('May'), findsOneWidget);
    expect(find.text('Insurance'), findsOneWidget);
  });

  testWidgets('Month shows the next payment only', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await store.setSalaryState(SalaryState.received, period: april);
    await maid();
    await open(tester, '/');
    expect(find.byType(ComingUpTile), findsOneWidget);
    expect(find.text('2 Apr, 4 more'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Mark Maid as paid'));
    await tester.pumpAndSettle();
    expect(find.text('9 Apr, 3 more'), findsOneWidget);
  });

  testWidgets('setting up a month says what a weekly bill makes', (
    tester,
  ) async {
    await maid();
    await bill('Fees', 900000, BillRepeat.month, 3, Day(2027, 4, 10));
    await open(tester, '/');
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Set up May'));
    expect(find.text('1 bill to copy'), findsOneWidget);
    expect(find.text('4 payments, ₹2,000 together'), findsOneWidget);
    // It is not due, which is neither an end nor something missing.
    expect(find.textContaining('Fees'), findsNothing);
    await tester.tap(find.text('Start May'));
    await tester.pumpAndSettle();
    expect((await store.month(may, calendar)).fixed, hasLength(4));
    await undo(tester);
    expect((await store.month(may, calendar)).fixed, isEmpty);
  });

  for (final (scale, size) in [
    (1.0, const Size(1080, 2400)),
    (2.0, const Size(840, 1680)),
  ]) {
    testWidgets('all of it is accessible at $scale', (tester) async {
      final handle = tester.ensureSemantics();
      await maid();
      final id = await bill(
        'Insurance for the car and the flat',
        1480000,
        BillRepeat.month,
        12,
        Day(2028, 1, 20),
      );
      await open(tester, '/bills', textScale: scale, size: size);
      await expectAccessible(tester);
      await reachAndTap(tester, find.text('Maid'));
      await expectAccessible(tester);
      final series = (await store.fixedItem(id))!.seriesId;
      unawaited(
        GoRouter.of(tester.element(find.byType(Scaffold).last))
            .push('/bills/series/$series'),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
