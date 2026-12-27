import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));

void main() {
  late AppDatabase db;
  late MemoryKeyVault vault;

  setUp(() {
    db = memoryDatabase();
    vault = MemoryKeyVault();
  });

  Future<void> open(
    WidgetTester tester, {
    bool isSetUp = false,
    double textScale = 1,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: true),
    vault: vault,
    isSetUp: isSetUp,
    textScale: textScale,
  );

  testWidgets('three steps lead to a real number', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextFormField), '60000');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rent'));
    await tester.tap(find.text('Internet'));
    await tester.pumpAndSettle();
    // A chosen bill without an amount is not skipped silently.
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter an amount'), findsWidgets);

    await tester.enterText(find.widgetWithText(TextFormField, 'Rent'), '18000');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Internet'),
      '1000',
    );
    await tester.pumpAndSettle();
    expect(find.text('₹41,000 left to spend so far'), findsOneWidget);
    // Nothing is saved before the end.
    expect(await db.select(db.budgetMonths).get(), isEmpty);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Left to spend'), findsOneWidget);
    expect(find.text('₹41,000'), findsOneWidget);
    expect(vault.secrets, isEmpty);
  });

  testWidgets('a PIN chosen here locks the app next time', (tester) async {
    await open(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('0'), 100);
    await tester.pumpAndSettle();
    await typePin(tester, '135790');
    await typePin(tester, '135790');
    expect(find.text('Spent this month'), findsOneWidget);
    expect(vault.secrets.keys, contains('lock'));

    await tester.pumpWidget(const SizedBox());
    await open(tester);
    expect(find.text('Spendlight is locked'), findsOneWidget);
  });

  testWidgets('data from before there was a setup is not asked again', (
    tester,
  ) async {
    await LedgerStore(db).setSalary(
      6000000,
      period: calendar.containing(testToday),
      onlyThisMonth: false,
    );
    await open(tester);
    expect(find.text('Left to spend'), findsOneWidget);
  });

  group('categories', () {
    Future<void> openCategories(WidgetTester tester) async {
      await open(tester, isSetUp: true);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
    }

    Future<List<CategoryRow>> rows() => (db.select(
      db.categories,
    )..orderBy([(c) => OrderingTerm.asc(c.sortOrder)])).get();

    testWidgets('can be added, renamed and moved', (tester) async {
      await openCategories(tester);
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Food');
      await tester.tap(find.text('Want').last);
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final food = (await rows()).first;
      expect((food.name, food.bucket), ('Food', Bucket.want));

      await tester.tap(find.byType(PopupMenuButton<int>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move down'));
      await tester.pumpAndSettle();
      expect((await rows())[1].name, 'Food');

      await reachAndTap(tester, find.text('Add category'));
      await tester.enterText(find.byType(TextFormField), 'Pets');
      await tester.tap(find.byTooltip('Icon: Pets'));
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final pets = (await rows()).last;
      expect((pets.name, pets.icon), ('Pets', 'pets'));
    });

    testWidgets('looking at one and saving does not freeze its name', (
      tester,
    ) async {
      await openCategories(tester);
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final first = (await rows()).first;
      expect((first.name, first.icon), (null, null));
    });

    testWidgets('deleting one in use moves its expenses', (tester) async {
      final store = LedgerStore(db);
      final id = await store.addEntry(
        amount: 500,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-groceries',
      );
      await openCategories(tester);
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Delete category'));
      await tester.tap(find.text('Delete category'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 expense uses it'), findsOneWidget);
      await tester.tap(find.text('Delete category'));
      await tester.pumpAndSettle();
      expect((await store.entry(id))!.categoryId, 'builtin-eatingOut');
      expect(find.text('Groceries'), findsNothing);
    });

    testWidgets('the category that takes them over can be chosen', (
      tester,
    ) async {
      final store = LedgerStore(db);
      final id = await store.addEntry(
        amount: 500,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-groceries',
      );
      await openCategories(tester);
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Delete category'));
      await tester.tap(find.text('Delete category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transport').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete category'));
      await tester.pumpAndSettle();
      expect((await store.entry(id))!.categoryId, 'builtin-transport');
    });

    testWidgets('an archived one is not offered but can be used again', (
      tester,
    ) async {
      await openCategories(tester);
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Archive'));
      await tester.tap(find.text('Archive'));
      await tester.pumpAndSettle();
      final offered = await db.select(db.categories).get();
      expect(
        offered.singleWhere((c) => c.id == 'builtin-groceries').archivedAt,
        isNotNull,
      );
      await reachAndTap(tester, find.text('Groceries'));
      await tester.ensureVisible(find.text('Use again'));
      await tester.tap(find.text('Use again'));
      await tester.pumpAndSettle();
      expect(find.text('Archived'), findsNothing);
    });
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('setup and categories are accessible at ${scale}x text', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, textScale: scale);
      await expectAccessible(tester);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rent'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('Rent').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('back returns to the step before, not out of the app', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
  });

  testWidgets('a bill without an amount is noticed when scrolled away', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    final chips = find.byType(FilterChip);
    for (var i = 0; i < chips.evaluate().length; i++) {
      await reachAndTap(tester, chips.at(i));
    }
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(12));
    for (var i = 1; i < 12; i++) {
      await tester.ensureVisible(fields.at(i));
      await tester.enterText(fields.at(i), '10');
    }
    // The last field first scrolls to its cursor.
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(
      find.textContaining('Enter an amount').hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('new bills do not land in a deleted category', (tester) async {
    await open(tester, isSetUp: true);
    await CategoryStore(db).delete('builtin-home', moveTo: 'builtin-utilities');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add fixed expense'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Rent');
    await tester.enterText(find.byType(TextFormField).at(1), '8000');
    await reachAndTap(tester, find.text('Save'));
    final bill = await db.select(db.fixedItems).getSingle();
    expect(bill.categoryId, 'builtin-groceries');
  });
}
