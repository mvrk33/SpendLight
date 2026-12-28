import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/year/year_screen.dart';
import 'package:spendlight/ui/charts/year_categories.dart';
import 'package:spendlight/ui/charts/year_months.dart';

import '../data/files/read_pdf.dart';
import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));

Period month(int number, [int year = 2027]) =>
    calendar.containing(Day(year, number, 1));

void main() {
  late AppDatabase db;
  late LedgerStore store;
  late FakeFiles files;

  setUp(() {
    db = memoryDatabase();
    store = LedgerStore(db);
    files = FakeFiles();
  });

  Future<void> live(
    Period period, {
    int rent = 1000000,
    int spent = 200000,
  }) async {
    final id = await store.addFixed(
      period: period,
      calendar: calendar,
      name: 'Rent',
      planned: rent,
      categoryId: 'builtin-home',
    );
    await store.markPaid(id);
    await store.addEntry(
      amount: spent,
      day: period.start,
      calendar: calendar,
      categoryId: 'builtin-groceries',
      note: 'Shop in ${period.id}',
    );
    await store.startMonth(period: period, copy: const []);
  }

  /// January to April of two years, April not over yet in the second.
  Future<void> fill() async {
    await store.setSalary(
      2000000,
      period: month(1, 2026),
      onlyThisMonth: false,
    );
    for (final number in [1, 2, 3, 4]) {
      await live(month(number, 2026));
      await live(month(number), spent: 250000);
    }
  }

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(1080, 2400),
    MemoryKeyVault? vault,
  }) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      files: files,
      textScale: textScale,
      size: size,
      vault: vault,
    );
    if (vault != null) return;
    await openInsights(tester);
    await reachAndTap(tester, find.text('Year in review'));
  }

  testWidgets('a year adds up, and another one can be chosen', (tester) async {
    await fill();
    await open(tester, size: const Size(1080, 9000));
    expect(find.text('Bills and spending so far'), findsWidgets);
    // Four months of 10,000 and 2,500.
    expect(find.text('₹50,000'), findsWidgets);
    expect(find.text('₹80,000'), findsOneWidget);
    expect(find.text('Left so far'), findsOneWidget);
    expect(find.text('₹30,000'), findsOneWidget);
    expect(find.text('Compared with 2026'), findsOneWidget);
    // April is not over yet, so it is not compared.
    expect(
      find.text('Only the months that are complete in both years: Jan–Mar.'),
      findsOneWidget,
    );
    expect(find.text('₹37,500, was ₹36,000'), findsOneWidget);
    expect(find.text('+₹1,500'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Previous year'));
    await tester.pumpAndSettle();
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('₹48,000'), findsWidgets);
    expect(find.text('Left over'), findsOneWidget);
    expect(find.textContaining('Compared with'), findsNothing);
    final back = find.ancestor(
      of: find.byTooltip('Previous year'),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(back).onPressed, isNull);
  });

  testWidgets('what was lent has its own line, on the page and in the PDF', (
    tester,
  ) async {
    await fill();
    await DebtStore(db).add(
      name: 'Ravi',
      kind: DebtMoveKind.lent,
      amount: 450000,
      day: Day(2027, 2, 6),
      calendar: calendar,
    );
    await open(tester, size: const Size(1080, 9000));
    // 80,000 less 40,000 of rent, 10,000 of spending and 4,500 lent.
    expect(find.text('−₹4,500'), findsOneWidget);
    expect(find.text('₹25,500'), findsOneWidget);
    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(
      find.bySemanticsLabel(
        RegExp(
          r'^February 2027\. .*Lent and borrowed ₹4,500\. Left over ₹3,000$',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();

    await tester.tap(find.text('Save as PDF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save as PDF').last);
    await tester.pump();
    await settleForReal(tester, () => files.saved.isNotEmpty);
    final pdf = ReadPdf(files.saved.values.single);
    final words = [for (final page in pdf.pages) pdf.words(page)].join('\n');
    // The sum, the head of the table, and nothing of who it was.
    expect('Lent and borrowed'.allMatches(words), hasLength(2));
    expect(words, contains('₹25,500'));
    expect(words, isNot(contains('Ravi')));

    await tester.tap(find.byTooltip('Previous year'));
    await tester.pumpAndSettle();
    expect(find.text('Lent and borrowed'), findsNothing);
  });

  testWidgets('says what came from the year before', (tester) async {
    await fill();
    await store.decideCarry(month(1), decidedOn: 300000, carryIn: 300000);
    await store.decideCarry(month(2), decidedOn: -100000, carryIn: -100000);
    await open(tester);
    expect(
      find.text('₹3,000 of the money in was left over from before.'),
      findsOneWidget,
    );
    expect(find.text('₹83,000'), findsOneWidget);
    await store.decideCarry(month(1), decidedOn: -50000, carryIn: -50000);
    await tester.pumpAndSettle();
    expect(
      find.text(
        'The money in is ₹500 lower, because that was overspent before.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('spending that nobody logged is compared as well', (
    tester,
  ) async {
    await fill();
    await store.setSalaryState(SalaryState.received, period: month(2, 2026));
    // 20,000 less the rent and the shop is 8,000, and 7,000 is there.
    await store.checkBalance(
      period: month(2, 2026),
      inHand: 700000,
      day: Day(2026, 2, 27),
    );
    // All rents were marked just now, and the check must not know those of 2027.
    final check = (await store.month(month(2, 2026), calendar)).check!;
    for (final number in [1, 2, 3, 4]) {
      final rent = (await store.month(month(number), calendar)).fixed.single;
      await store.markPaid(rent.id, paidAt: check.checkedAt + 1);
    }
    await open(tester, size: const Size(1080, 9000));
    expect(find.text('Spending you did not log'), findsOneWidget);
    expect(find.text('₹0, was ₹1,000'), findsOneWidget);
  });

  testWidgets('nothing of the old year is pressed while another is read', (
    tester,
  ) async {
    await fill();
    await open(tester);
    await tester.scrollUntilVisible(find.text('Save as PDF'), 300);
    await tester.pumpAndSettle();
    final read = Completer<void>();
    final holding = db.transaction(() => read.future);
    await tester.tap(find.byTooltip('Previous year'));
    await tester.pump();
    await tester.pump();
    expect(find.text('2026'), findsOneWidget);
    await tester.tap(find.text('Save as PDF'), warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('not encrypted'), findsNothing);
    read.complete();
    await holding;
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Save as PDF'));
    expect(find.textContaining('not encrypted'), findsOneWidget);
  });

  testWidgets('one of the biggest expenses can be opened', (tester) async {
    await fill();
    await open(tester);
    await reachAndTap(tester, find.text('Shop in 2027-02'));
    expect(find.byType(YearScreen), findsNothing);
    // In its field, and once more to be drawn while nobody types.
    expect(find.text('Shop in 2027-02'), findsWidgets);
    expect(find.byType(EditableText), findsWidgets);
  });

  testWidgets('with nothing saved it says so', (tester) async {
    await pumpApp(tester, DatabaseOpened(db, isNew: false));
    await openInsights(tester);
    expect(find.text('Year in review'), findsNothing);
  });

  testWidgets('hidden amounts hide everything, and nothing can be saved', (
    tester,
  ) async {
    await fill();
    await SettingsStore(db).setHideAmounts(true);
    await open(tester);
    expect(find.textContaining('₹'), findsNothing);
    expect(find.byType(YearMonths), findsNothing);
    expect(find.byType(YearCategories), findsNothing);
    expect(find.text('Save as PDF'), findsNothing);
    await reachAndTap(tester, find.text('Show amounts'));
    expect(find.byType(YearMonths), findsOneWidget);
  });

  testWidgets('the PDF says what the page says', (tester) async {
    await fill();
    await open(tester);
    await reachAndTap(tester, find.text('Save as PDF'));
    expect(find.textContaining('not encrypted'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(files.saved, isEmpty);

    await reachAndTap(tester, find.text('Save as PDF'));
    await tester.tap(find.text('Save as PDF').last);
    await tester.pump();
    await settleForReal(tester, () => files.saved.isNotEmpty);
    expect(find.text('File saved'), findsOneWidget);
    expect(files.saved.keys.single, 'spendlight-2027.pdf');
    final pdf = ReadPdf(files.saved.values.single);
    expect(pdf.title, 'Year in review 2027');
    expect(pdf.catalog, contains('/Lang (en-IN)'));
    final words = [for (final page in pdf.pages) pdf.words(page)].join('\n');
    for (final part in [
      'Year in review',
      '₹80,000',
      'January 2027',
      'April 2027, so far',
      'Shop in 2027-02',
      'Compared with 2026',
      'Page 1 of ${pdf.pages.length}',
    ]) {
      expect(words, contains(part));
    }
    final (:width, :height, :rgb) = pdf.picture(pdf.pages.first);
    // No line along the edges of the paper.
    expect(rgb.skip(rgb.length - width * 3), everyElement(255));
    expect([
      for (var y = 1; y <= height; y++) rgb[y * width * 3 - 1],
    ], everyElement(255));
    // 200 points to an inch, on paper of 210 by 297 millimetres.
    expect(width, closeTo(210 / 25.4 * 200, 3));
    expect(height, closeTo(297 / 25.4 * 200, 3));
  });

  testWidgets('a lock while the PDF is drawn stops it', (tester) async {
    await fill();
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    await open(tester, vault: vault);
    await typePin(tester, '135790');
    await openInsights(tester);
    await reachAndTap(tester, find.text('Year in review'));
    await reachAndTap(tester, find.text('Save as PDF'));
    await tester.tap(find.text('Save as PDF').last);
    await tester.pump();
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await settleForReal(tester, () => false);
    expect(files.saved, isEmpty);
    expect(find.byType(YearScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('it is accessible at text size $scale', (tester) async {
      final handle = tester.ensureSemantics();
      await fill();
      await open(tester, textScale: scale, size: const Size(1080, 12000));
      expect(find.byType(YearScreen), findsOneWidget);
      await expectAccessible(tester);
      await SettingsStore(db).setInsightTables(true);
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('a month without its bills is named and not counted', (
    tester,
  ) async {
    await live(month(1));
    await live(month(2));
    await store.addEntry(
      amount: 700000,
      day: Day(2027, 3, 4),
      calendar: calendar,
      categoryId: 'builtin-fun',
      kind: EntryKind.expense,
    );
    await open(tester);
    expect(
      find.text('Mar is not counted, because its bills were not added.'),
      findsOneWidget,
    );
    expect(find.text('₹24,000'), findsWidgets);
    expect(find.textContaining('₹7,000'), findsNothing);
  });
}
