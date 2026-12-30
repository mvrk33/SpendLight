import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/features/entry/category_grid.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/entry/hint_row.dart';
import 'package:spendlight/ui/beam.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/nav_bar.dart';

import '../../tool/preview_test.dart' show loadFonts;
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// Adding and changing an expense, with everything the app offers meanwhile.
void main() {
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;

  // What fits beside what depends on the letters.
  setUpAll(loadFonts);
  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<List<EntryRow>> entries() async => [
    for (final entry in await db.select(db.entries).get())
      if (entry.deletedAt == null) entry,
  ];

  Future<String> spend(
    int amount, {
    String note = '',
    String category = 'eatingOut',
    Day? day,
    int hour = 9,
  }) {
    final on = day ?? testToday;
    return store.addEntry(
      amount: amount,
      day: on,
      calendar: calendar,
      categoryId: 'builtin-$category',
      note: note,
      recordedAt: DateTime(
        on.year,
        on.month,
        on.day,
        hour,
      ).millisecondsSinceEpoch,
    );
  }

  /// Chai on six days, always for 20.
  Future<void> chai() async {
    for (var i = 1; i <= 6; i++) {
      await spend(2000, note: 'Chai', day: testToday.addDays(-i));
    }
  }

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(1080, 2400),
  }) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      textScale: textScale,
      size: size,
      clock: () => DateTime(2027, 4, 12, 9, 10),
    );
  }

  /// Longer than any time in which taps on a suggestion are ignored.
  Future<void> rest(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 310));
    await tester.pump(const Duration(milliseconds: 410));
    await tester.pumpAndSettle();
  }

  Future<void> add(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String keys) async {
    await showKeys(tester);
    for (final key in keys.split('')) {
      await tester.tap(
        key == '<'
            ? find.bySemanticsLabel('Delete last digit')
            : find.descendant(
                of: find.byType(Keypad),
                matching: find.text(key),
              ),
      );
      await tester.pump();
    }
  }

  /// On this page, and not on the one behind it.
  Finder here(String text) =>
      find.descendant(of: find.byType(EntrySheet), matching: find.text(text));

  Finder chip(String text) =>
      find.descendant(of: find.byType(HintRow), matching: find.text(text));

  Finder category(String name) =>
      find.descendant(of: find.byType(CategoryGrid), matching: find.text(name));

  /// In place of Save, as long as an amount has no category.
  final chooseButton = find.widgetWithText(MainButton, 'Choose a category');

  group('the amount', () {
    testWidgets('says at once what it leaves, and saves nothing', (
      tester,
    ) async {
      await open(tester);
      await add(tester);
      expect(here('₹60,000 left'), findsOneWidget);
      expect(here('₹3,157 a day for 19 days'), findsOneWidget);
      await type(tester, '180');
      // No waiting: one frame after the key.
      expect(here('₹180'), findsOneWidget);
      expect(find.text('Leaves ₹59,820'), findsOneWidget);
      expect(find.text('about ₹3,323 a day from tomorrow'), findsOneWidget);
      expect(tester.widget<Beam>(find.byType(Beam).last).typed, 18000);
      await type(tester, '00000');
      // 1,80,00,000 is typed, and 60,000 is there.
      expect(here('₹1,79,40,000 more than is left'), findsOne);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(await entries(), isEmpty);
    });

    testWidgets('keeps everything below it in place while typing', (
      tester,
    ) async {
      for (final scale in [1.0, 1.3, 2.0]) {
        await open(tester, textScale: scale);
        await add(tester);
        double top() => tester.getTopLeft(find.byType(HintRow)).dy;
        final before = top();
        await type(tester, '1');
        await rest(tester);
        expect(top(), before);
        await type(tester, '80');
        await rest(tester);
        expect(top(), before);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('stays hidden in every sentence when amounts are', (
      tester,
    ) async {
      await settings.setHideAmounts(true);
      await chai();
      await open(tester);
      await add(tester);
      await rest(tester);
      expect(find.textContaining('59,'), findsNothing);
      // The chip fills in the note only.
      expect(chip('Chai ₹20'), findsNothing);
      await tester.tap(chip('Chai'));
      await rest(tester);
      expect(await entries(), hasLength(6));
      expect(here('₹20'), findsNothing);
      expect(here('₹0'), findsOneWidget);
    });

    testWidgets('of another month says where it goes', (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      await add(tester);
      await type(tester, '5');
      // It is about the month that is running, and says so.
      expect(find.text('Leaves ₹59,995'), findsOneWidget);
      expect(find.text('This will be saved in April 2027'), findsOneWidget);
    });

    testWidgets('of an expense that exists is not counted twice', (
      tester,
    ) async {
      await spend(100000, note: 'Dinner');
      await open(tester);
      await reachAndTap(tester, find.text('Dinner'));
      expect(find.text('Edit expense'), findsOneWidget);
      expect(here('₹59,000 left'), findsOneWidget);
      // The first digit begins a new amount. Added to the old one, 350 that
      // should be 530 would be saved as 350,530.
      await type(tester, '10000');
      expect(here('₹50,000 left'), findsOneWidget);
      // The eraser changes the one that is there.
      await type(tester, '<');
      expect(here('₹59,000 left'), findsOneWidget);
    });

    testWidgets('a change can be taken back', (tester) async {
      await spend(100000, note: 'Dinner');
      await open(tester);
      await reachAndTap(tester, find.text('Dinner'));
      await type(tester, '700');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect((await db.select(db.entries).get()).single.amount, 70000);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      final entry = (await db.select(db.entries).get()).single;
      expect((entry.amount, entry.note), (100000, 'Dinner'));
    });

    testWidgets('the eraser changes a saved amount digit by digit', (
      tester,
    ) async {
      await spend(100000, note: 'Dinner');
      await open(tester);
      await reachAndTap(tester, find.text('Dinner'));
      await type(tester, '<5');
      expect(here('₹58,995 left'), findsOneWidget);
    });

    testWidgets('is not taken off twice when it explains missing money', (
      tester,
    ) async {
      final day = testToday.addDays(-4);
      await spend(50000, note: 'Dinner', day: day);
      await store.setSalaryState(
        SalaryState.received,
        period: april,
        receivedAt: DateTime(2027, 4).millisecondsSinceEpoch,
      );
      // Of 59,500 there are only 8,000 in hand.
      await store.checkBalance(period: april, day: testToday, inHand: 800000);
      await db
          .update(db.balanceChecks)
          .write(
            BalanceChecksCompanion(
              checkedAt: Value(DateTime(2027, 4, 12, 8).millisecondsSinceEpoch),
            ),
          );
      await open(tester);

      void expectBar({required int typed}) {
        final beam = tester.widget<Beam>(find.byType(Beam).last);
        expect((beam.typed, beam.summary.left), (typed, 800000));
        final gold = MoneyParts.of(
          beam.summary,
          typed: beam.typed,
        ).sizes(6000000, smallest: 0).last;
        expect(gold, closeTo(800000, 1));
      }

      await reachAndTap(tester, find.text('Dinner'));
      expect(here('₹8,000 left'), findsOneWidget);
      expectBar(typed: 50000);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();

      // A new one for a day before the check only explains more of it.
      await add(tester);
      await type(tester, '300');
      await tester.tap(here('Yesterday'));
      await tester.pumpAndSettle();
      expectBar(typed: 30000);
    });

    testWidgets('works in a currency without decimals', (tester) async {
      await settings.setCurrency('JPY');
      await open(tester);
      await add(tester);
      expect(
        find.descendant(of: find.byType(Keypad), matching: find.text('.')),
        findsNothing,
      );
      await type(tester, '180');
      await saveAs(tester, 'Transport');
      expect((await entries()).single.amount, 180);
    });
  });

  group('usual expenses', () {
    testWidgets('are saved with one tap, once', (tester) async {
      await saveWithOneTap(db);
      await chai();
      await open(tester);
      await add(tester);
      await rest(tester);
      await tester.tap(chip('Chai ₹20'));
      await tester.tap(chip('Chai ₹20'), warnIfMissed: false);
      await tester.pumpAndSettle();
      final all = await entries();
      expect(all, hasLength(7));
      final today = all.where((e) => e.day == testToday).single;
      expect(
        (today.amount, today.note, today.categoryId),
        (2000, 'Chai', 'builtin-eatingOut'),
      );
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await entries(), hasLength(6));
    });

    testWidgets('ignore a tap right after opening', (tester) async {
      await saveWithOneTap(db);
      await chai();
      await open(tester);
      await tester.tap(find.byTooltip('Add expense'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(chip('Chai ₹20'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(Keypad), findsOneWidget);
      expect(await entries(), hasLength(6));
    });

    testWidgets('only fill in where a button saves', (tester) async {
      await chai();
      await open(tester);
      await add(tester);
      await rest(tester);
      await tester.tap(chip('Chai ₹20'));
      await rest(tester);
      expect(await entries(), hasLength(6));
      expect(here('₹20'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(await entries(), hasLength(7));
    });

    testWidgets('one is hidden after a long press', (tester) async {
      await chai();
      await open(tester);
      await add(tester);
      await rest(tester);
      await tester.longPress(chip('Chai ₹20'));
      await tester.pumpAndSettle();
      expect(
        find.text('Because you added this on 6 days in the last 60 days.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Hide this one'));
      await rest(tester);
      expect(chip('Chai ₹20'), findsNothing);
      expect(chip('Choose a category'), findsOneWidget);
    });

    testWidgets('are turned off in the row, which has the Undo', (
      tester,
    ) async {
      await chai();
      await open(tester);
      await add(tester);
      await rest(tester);
      final height = tester.getSize(find.byType(HintRow)).height;
      await tester.tap(find.byTooltip('Stop showing usual expenses'));
      await rest(tester);
      expect(chip('You will not see these any more.'), findsOneWidget);
      expect(tester.getSize(find.byType(HintRow)).height, height);
      expect(
        (await settings.suggestions()).wants(SuggestionKind.usual),
        isFalse,
      );
      await tester.tap(chip('Undo'));
      await rest(tester);
      expect(chip('Chai ₹20'), findsOneWidget);
    });
  });

  group('a note', () {
    Future<void> petrol() async {
      for (final day in [3, 6]) {
        await spend(
          50000,
          note: 'Petrol',
          category: 'transport',
          day: Day(2027, 4, day),
        );
      }
    }

    testWidgets('is completed, and closes the keyboard', (tester) async {
      await petrol();
      await open(tester);
      await add(tester);
      await type(tester, '180');
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      // The whole row is there for the note.
      expect(find.text('Yesterday'), findsNothing);
      await tester.enterText(find.byType(TextField), 'pet');
      await rest(tester);
      await tester.tap(chip('Petrol'));
      await rest(tester);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(await entries(), hasLength(2));
      // And the category for it is one tap away.
      expect(find.text('Petrol was Transport the last 2 times'), findsOne);
      await tester.tap(chip('Transport'));
      await tester.pumpAndSettle();
      await tester.tap(here('Save'));
      await tester.pumpAndSettle();
      final added = (await entries()).where((e) => e.day == testToday).single;
      expect((added.amount, added.note), (18000, 'Petrol'));
      expect(added.categoryId, 'builtin-transport');
    });

    testWidgets('a suggestion that has just come ignores the tap', (
      tester,
    ) async {
      // Where such a tap would save.
      await saveWithOneTap(db);
      await petrol();
      await open(tester);
      await add(tester);
      await rest(tester);
      await tester.enterText(find.byType(TextField), 'Petrol');
      tester.testTextInput.hide();
      FocusManager.instance.primaryFocus?.unfocus();
      await rest(tester);
      await type(tester, '9');
      await tester.pump(const Duration(milliseconds: 310));
      await tester.pump(const Duration(milliseconds: 200));
      expect(chip('Transport'), findsOneWidget);
      await tester.tap(chip('Transport'));
      await tester.pump();
      await rest(tester);
      expect(find.byType(Keypad), findsOneWidget);
      expect(await entries(), hasLength(2));
      await tester.tap(chip('Transport'));
      await tester.pumpAndSettle();
      expect(await entries(), hasLength(3));
    });

    testWidgets('is done when the phone closes its keyboard', (tester) async {
      await open(tester);
      await add(tester);
      await tester.tap(find.byType(TextField));
      tester.view.viewInsets = const FakeViewPadding(bottom: 800);
      await tester.pumpAndSettle();
      expect(find.byType(Keypad).hitTestable(), findsNothing);
      expect(find.text('Yesterday'), findsNothing);
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.byType(Keypad).hitTestable(), findsOneWidget);
    });
  });

  testWidgets('an open bill is ticked instead of counted twice', (
    tester,
  ) async {
    final internet = await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Internet',
      planned: 100000,
      categoryId: 'builtin-utilities',
      dueDay: 15,
    );
    await open(tester);
    await add(tester);
    // 100 on the way to 1,000 asks nothing.
    await type(tester, '1000');
    await rest(tester);
    await tester.tap(chip('Tick Internet'));
    await tester.pumpAndSettle();
    expect(find.text('Internet: Paid'), findsOneWidget);
    expect(await entries(), isEmpty);
    Future<FixedItemRow> bill() => (db.select(
      db.fixedItems,
    )..where((row) => row.id.equals(internet))).getSingle();
    expect((await bill()).status, FixedStatus.paid);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await bill()).status, FixedStatus.open);
  });

  testWidgets('the same once more is saved, and said', (tester) async {
    await spend(45000, category: 'groceries', hour: 8);
    await open(tester);
    await add(tester);
    await type(tester, '450');
    await saveAs(tester, 'Groceries');
    expect(await entries(), hasLength(2));
    expect(find.textContaining('₹450 for Groceries saved. '), findsOneWidget);
    // Both answers can be reached.
    expect(find.text('Undo').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Stop these'));
    await tester.pumpAndSettle();
    expect(find.text('You will not see these any more.'), findsOneWidget);
    expect((await settings.suggestions()).wants(SuggestionKind.twice), isFalse);
  });

  testWidgets('others with the same note move along', (tester) async {
    for (final day in [2, 5, 9]) {
      await spend(
        day * 10000,
        note: 'Blinkit',
        category: 'shopping',
        day: Day(2027, 4, day),
      );
    }
    await open(tester);
    await reachAndTap(tester, find.text('Blinkit').first);
    await tester.tap(category('Groceries'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Moved to Groceries. 2 more'), findsOneWidget);
    await tester.tap(find.text('Move them too'));
    await tester.pumpAndSettle();
    expect(find.text('2 moved to Groceries'), findsOneWidget);
    expect(
      {for (final entry in await entries()) entry.categoryId},
      {'builtin-groceries'},
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      (await entries()).where((e) => e.categoryId == 'builtin-shopping'),
      hasLength(2),
    );
  });

  testWidgets('add again today fills in, keeps a draft, and saves once', (
    tester,
  ) async {
    await spend(9050, note: 'Coffee', day: Day(2027, 4, 9));
    await open(tester);
    await settings.setEntryDraft({
      'typed': '77',
      'day': '$testToday',
      'note': '',
      'goal': null,
      'category': null,
    });
    await reachAndTap(tester, find.text('Coffee'));
    await tester.tap(find.text('Add again today'));
    await tester.pumpAndSettle();
    expect(find.text('Add expense'), findsOneWidget);
    expect(here('₹90.50'), findsOneWidget);
    expect(await entries(), hasLength(1));
    // Leaving the app for a moment touches neither.
    leaveApp(tester);
    returnToApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final added = (await entries()).where((e) => e.day == testToday).single;
    expect((added.amount, added.note), (9050, 'Coffee'));
    await add(tester);
    expect(here('₹77'), findsOneWidget);
  });

  testWidgets('a new category can be made on the way', (tester) async {
    await open(tester);
    await add(tester);
    await type(tester, '50');
    await tester.tap(category('New'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Tuition');
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Save'));
    expect(here('₹50'), findsOneWidget);
    await saveAs(tester, 'Tuition');
    expect((await entries()).single.amount, 5000);
  });

  testWidgets('a card bill shows what it will add', (tester) async {
    await open(tester);
    await add(tester);
    await type(tester, '9000');
    await saveAs(tester, 'Card bill');
    expect(find.text('Adds ₹9,000'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '7,500');
    await tester.pumpAndSettle();
    expect(find.text('Adds ₹1,500'), findsOneWidget);
    // Closing the question saves nothing and keeps what was typed.
    await tester.tap(find.byTooltip('Close').hitTestable().last);
    await tester.pumpAndSettle();
    expect(await entries(), isEmpty);
    expect(here('₹9,000'), findsOneWidget);
  });

  group('fits', () {
    /// Contrast is checked with the plain letters of other tests. On thin real
    /// ones Flutter measures their soft edges.
    Future<void> expectUsable(WidgetTester tester) async {
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    for (final (name, size, scale) in [
      ('a small phone', const Size(360, 640), 1.0),
      ('a narrow phone', const Size(320, 640), 1.0),
      ('a narrow phone with large text', const Size(320, 640), 2.0),
      ('a phone with large text', const Size(411, 914), 2.0),
      ('a phone on its side', const Size(844, 390), 1.0),
      ('a small phone on its side', const Size(640, 360), 1.3),
      ('half a screen', const Size(411, 420), 1.0),
      ('a tablet', const Size(800, 1280), 1.0),
      ('a tablet on its side', const Size(1280, 800), 1.0),
    ]) {
      testWidgets(name, (tester) async {
        final handle = tester.ensureSemantics();
        await chai();
        await GoalStore(db).add(
          name: 'A goal with quite a long name for its row',
          type: GoalType.trip,
          target: 3000000,
          opening: 30000,
          date: Day(2027, 6, 20),
        );
        await open(tester, size: size * 2.625, textScale: scale);
        await add(tester);
        await rest(tester);
        await expectUsable(tester);
        final isInReach = find
            .byType(Keypad)
            .hitTestable()
            .evaluate()
            .isNotEmpty;
        if (!isInReach) {
          await tester.ensureVisible(find.byType(Keypad));
          await tester.pumpAndSettle();
        }
        await type(tester, '1234567.89');
        await rest(tester);
        // Where all of it scrolls, something is cut off at the edge now.
        if (isInReach) await expectUsable(tester);
        await tester.tap(find.byTooltip('Pay from a goal'));
        await tester.pumpAndSettle();
        await expectUsable(tester);
        await reachAndTap(tester, find.textContaining('A goal with'));
        expect(tester.takeException(), isNull);
        expect(find.textContaining('Paid from A goal'), findsOneWidget);
        await tester.showKeyboard(find.byType(TextField));
        tester.view.viewInsets = FakeViewPadding(
          bottom: size.height * 0.45 * 2.625,
        );
        await tester.pumpAndSettle();
        tester.testTextInput.updateEditingValue(
          const TextEditingValue(text: 'A long note about what this was for'),
        );
        await rest(tester);
        expect(tester.takeException(), isNull);
        final note = tester.getRect(find.byType(EditableText));
        expect(note.top, greaterThanOrEqualTo(0));
        expect(note.bottom, lessThanOrEqualTo(size.height * 0.55));
        handle.dispose();
      });
    }
  });

  group('all categories show at once', () {
    /// With room for the clock and the buttons of the phone.
    Future<void> openOn(
      WidgetTester tester,
      Size size, {
      double textScale = 1,
    }) async {
      const edges = FakeViewPadding(top: 28 * 2.625, bottom: 20 * 2.625);
      tester.view
        ..padding = edges
        ..viewPadding = edges;
      await open(tester, size: size * 2.625, textScale: textScale);
    }

    void expectAllInSight(
      WidgetTester tester, {
      Finder? above,
      bool hasNew = true,
    }) {
      final end = tester.getRect(above ?? find.byType(Keypad));
      for (final name in [
        'Groceries', 'Gifts', 'Loans', 'Card bill', if (hasNew) 'New', //
      ]) {
        expect(category(name).hitTestable(), findsOneWidget, reason: name);
        expect(tester.getRect(category(name)).bottom, lessThan(end.top));
      }
      final page = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(EntrySheet),
          matching: find.byWidgetPredicate(
            (widget) => widget is Scrollable && widget.axis == Axis.vertical,
          ),
        ),
      );
      if (hasNew) expect(page.position.maxScrollExtent, 0);
    }

    for (final size in const [Size(360, 800), Size(390, 844), Size(412, 915)]) {
      final name = 'on ${size.width} x ${size.height}';

      testWidgets('$name, five side by side and one tap saves', (tester) async {
        await saveWithOneTap(db);
        await SettingsStore(db)
            .changeQuickEntry((now) => now.change(columns: 5));
        await openOn(tester, size);
        await add(tester);
        // The button for another one begins a fourth row.
        expectAllInSight(tester, hasNew: false);
      });

      testWidgets('$name, once the keys make room', (tester) async {
        await openOn(tester, size);
        await add(tester);
        await type(tester, '50');
        await tester.tap(chooseButton);
        await tester.pumpAndSettle();
        expectAllInSight(
          tester,
          above: find.widgetWithText(MainButton, 'Save'),
        );
      });

      testWidgets('$name, for an expense that exists', (tester) async {
        final id = await spend(9000, note: 'Coffee', category: 'loans');
        await openOn(tester, size);
        GoRouter.of(tester.element(find.byType(NavBar))).go('/entry/$id');
        await tester.pumpAndSettle();
        expect(find.text('Edit expense'), findsOneWidget);
        // Or the chosen one could be out of sight.
        expectAllInSight(
          tester,
          above: find.widgetWithText(MainButton, 'Save'),
        );
      });
    }

    testWidgets('and the first ones with large text', (tester) async {
      await openOn(tester, const Size(390, 844), textScale: 2);
      await add(tester);
      await type(tester, '50');
      await rest(tester);
      await saveAs(tester, 'Groceries');
      expect((await entries()).single.amount, 5000);
    });
  });

  testWidgets('the keys go for the categories, and come back', (tester) async {
    await open(tester);
    await add(tester);
    expect(chooseButton, findsNothing);
    await type(tester, '180');
    await tester.tap(chooseButton);
    await tester.pumpAndSettle();
    expect(find.byType(Keypad).hitTestable(), findsNothing);
    expect(await entries(), isEmpty);
    // A tap on the amount goes on with it.
    await tester.tap(here('₹180'));
    await tester.pumpAndSettle();
    await type(tester, '5');
    expect(here('₹1,805'), findsOneWidget);
    await tester.tap(chooseButton);
    await tester.pumpAndSettle();
    await saveAs(tester, 'Gifts');
    expect((await entries()).single.amount, 180500);
  });

  testWidgets('a thumb that slips on a key closes nothing', (tester) async {
    await open(tester);
    await add(tester);
    await type(tester, '180');
    await tester.fling(
      find.descendant(of: find.byType(Keypad), matching: find.text('5')),
      const Offset(0, 250),
      2000,
    );
    await tester.pumpAndSettle();
    expect(here('₹180'), findsOneWidget);
  });

  testWidgets('nothing of the page below shows behind the keyboard', (
    tester,
  ) async {
    await open(tester);
    await add(tester);
    await tester.tap(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 800);
    await tester.pumpAndSettle();
    final ground = find.ancestor(
      of: find.byType(EntrySheet),
      matching: find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color.a == 1,
      ),
    );
    expect(
      tester.getSize(ground.first),
      tester.view.physicalSize / tester.view.devicePixelRatio,
    );
  });

  testWidgets('a phone on its side still says which month it goes to', (
    tester,
  ) async {
    await open(tester, size: const Size(740, 360) * 2.625);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await add(tester);
    await type(tester, '5');
    expect(find.text('This will be saved in April 2027'), findsOneWidget);
  });

  testWidgets('large text makes room for a note and what goes on from it', (
    tester,
  ) async {
    for (final day in [3, 6]) {
      await spend(50000, note: 'Petrol', day: Day(2027, 4, day));
    }
    await open(tester, size: const Size(390, 844) * 2.625, textScale: 2);
    await add(tester);
    await tester.showKeyboard(find.byType(TextField));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320 * 2.625);
    await tester.pumpAndSettle();
    expect(find.text('Yesterday'), findsNothing);
    tester.testTextInput.enterText('Pet');
    await rest(tester);
    await tester.tap(chip('Petrol'));
    await rest(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Petrol',
    );
    expect(find.text('Yesterday'), findsOneWidget);
  });

  testWidgets('a screen reader hears what can be chosen', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await add(tester);
    await tester.tap(category('Fun'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(category('Fun')),
      isSemantics(
        label: 'Fun',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(tester.getSemantics(category('New')).label, 'Add category');
    expect(find.bySemanticsLabel('Note'), findsOneWidget);
    handle.dispose();
  });
}
