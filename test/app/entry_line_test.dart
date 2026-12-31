import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/event_link.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/features/entry/amount_head.dart';
import 'package:spendlight/features/entry/category_cards.dart';
import 'package:spendlight/features/entry/category_grid.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/entry/usual_tiles.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/nav_bar.dart';

import '../../tool/preview_test.dart' show loadFonts;
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// A new expense in one line, such as "chai 20".
void main() {
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;

  setUpAll(loadFonts);
  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
  });

  Future<List<EntryRow>> entries() async => [
    for (final entry in await db.select(db.entries).get())
      if (entry.deletedAt == null) entry,
  ];

  Future<void> spend(
    int amount, {
    String note = '',
    String category = 'eatingOut',
    Day? day,
  }) => store.addEntry(
    amount: amount,
    day: day ?? testToday,
    calendar: calendar,
    categoryId: 'builtin-$category',
    note: note,
    recordedAt: DateTime(
      2027,
      4,
      (day ?? testToday).day,
      9,
    ).millisecondsSinceEpoch,
  );

  Future<void> chai() async {
    for (var i = 1; i <= 6; i++) {
      await spend(2000, note: 'Chai', day: testToday.addDays(-i));
    }
  }

  Future<void> rest(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 310));
    await tester.pump(const Duration(milliseconds: 410));
    await tester.pumpAndSettle();
  }

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(1080, 2400),
    FakeEventCounter? eventCounter,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    textScale: textScale,
    size: size,
    eventCounter: eventCounter,
    clock: () => DateTime(2027, 4, 12, 9, 10),
  );

  Future<void> add(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Add expense'));
    await tester.pumpAndSettle();
    await rest(tester);
  }

  Future<void> write(WidgetTester tester, String line) async {
    await tester.enterText(find.byType(TextField), line);
    await rest(tester);
  }

  Future<void> done(WidgetTester tester) async {
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Future<bool> hasKeys(WidgetTester tester) async =>
      (await whilePumping(tester, settings.watchQuickEntry().first)).hasKeys;

  Finder here(String text) =>
      find.descendant(of: find.byType(EntrySheet), matching: find.text(text));
  Finder card(String text) =>
      find.descendant(of: find.byType(AmountHead), matching: find.text(text));
  Finder likely(String name) => find.descendant(
    of: find.byType(CategoryCards),
    matching: find.text(name),
  );
  final save = find.widgetWithText(MainButton, 'Save');

  /// It is always in its place, but cannot be pressed yet.
  void expectSaveOff(WidgetTester tester) =>
      expect(tester.widget<MainButton>(save).onPressed, isNull);
  String lineOf(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  testWidgets('a known word is saved with one tap', (tester) async {
    await open(tester);
    await add(tester);
    // Ready to type, without number keys.
    expect(tester.testTextInput.isVisible, isTrue);
    expect(find.byType(Keypad), findsNothing);
    expect(card('₹60,000 left'), findsOneWidget);
    expectSaveOff(tester);
    await write(tester, 'petrol 500');
    expect(card('₹500'), findsOneWidget);
    expect(card('Leaves ₹59,500'), findsOneWidget);
    expect(card('Transport'), findsOneWidget);
    expect(await entries(), isEmpty);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final saved = (await entries()).single;
    expect(
      (saved.amount, saved.note, saved.categoryId, saved.day),
      (50000, 'petrol', 'builtin-transport', testToday),
    );
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(await entries(), isEmpty);
  });

  testWidgets('the large key of the keyboard saves only what is complete', (
    tester,
  ) async {
    await open(tester);
    await add(tester);
    for (final line in ['', 'chai', 'chai 20 30', 'kunafa 240']) {
      await write(tester, line);
      await done(tester);
      expect(await entries(), isEmpty, reason: line);
      expect(find.byType(EntrySheet), findsOneWidget);
    }
    await write(tester, '20 chai');
    await done(tester);
    expect((await entries()).single.categoryId, 'builtin-eatingOut');
  });

  testWidgets('a new word is saved with its category, and is known then', (
    tester,
  ) async {
    await open(tester);
    await add(tester);
    await write(tester, 'Kunafa 240');
    expectSaveOff(tester);
    expect(here('New word: choose its category'), findsOneWidget);
    await tester.tap(likely('Eating out'));
    await tester.pumpAndSettle();
    expect(await entries(), isEmpty);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((await entries()).single.categoryId, 'builtin-eatingOut');
    await add(tester);
    await write(tester, 'kunafa 300');
    expect(card('Eating out'), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(await entries(), hasLength(2));
  });

  testWidgets('another category can be chosen, also from all of them', (
    tester,
  ) async {
    await open(tester);
    await add(tester);
    await write(tester, 'petrol 500');
    await tester.tap(likely('Groceries'));
    await tester.pumpAndSettle();
    expect(card('Groceries'), findsOneWidget);
    await tester.tap(likely('All'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryGrid), findsOneWidget);
    await reachAndTap(
      tester,
      find.descendant(
        of: find.byType(CategoryGrid),
        matching: find.text('Gifts'),
      ),
    );
    expect(await entries(), isEmpty);
    expect(card('Gifts'), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((await entries()).single.categoryId, 'builtin-gifts');
  });

  testWidgets('a tap on another category saves where that was chosen', (
    tester,
  ) async {
    await saveWithOneTap(db);
    await open(tester);
    await add(tester);
    await write(tester, 'petrol 500');
    await tester.tap(likely('Groceries'));
    await tester.pumpAndSettle();
    expect((await entries()).single.categoryId, 'builtin-groceries');
  });

  testWidgets('nothing moves while the line is typed', (tester) async {
    await open(tester);
    await add(tester);
    await write(tester, 'Kunafa 240');
    double top(Finder finder) => tester.getTopLeft(finder).dy;
    List<double> places() => [
      top(find.byType(CategoryCards)),
      top(here('Split a bill')),
      top(save),
    ];
    final before = places();
    await write(tester, 'petrol 500');
    expect(places(), before);
    await tester.tap(likely('Groceries'));
    await tester.pumpAndSettle();
    expect(places(), before);
  });

  testWidgets('a tap on the category of a new word saves where that was '
      'chosen', (tester) async {
    await saveWithOneTap(db);
    await open(tester);
    await add(tester);
    await write(tester, 'Kunafa 240');
    expect(save, findsNothing);
    expect(
      here('New word. Tap its category to save, it is remembered.'),
      findsOneWidget,
    );
    await tester.tap(likely('Eating out'));
    await tester.pumpAndSettle();
    expect((await entries()).single.categoryId, 'builtin-eatingOut');
  });

  testWidgets('what is unclear is asked, and never guessed', (tester) async {
    await open(tester);
    await add(tester);
    await write(tester, 'Shoes 1 250');
    expect(
      here('Which number is the amount? Write ₹ before it.'),
      findsOneWidget,
    );
    expectSaveOff(tester);
    expect(find.byType(CategoryCards), findsNothing);
    await write(tester, 'Shoes 1 ₹250');
    await tester.tap(save);
    await tester.pumpAndSettle();
    final saved = (await entries()).single;
    expect((saved.amount, saved.note), (25000, 'Shoes 1'));
  });

  group('usual expenses', () {
    testWidgets('are added with one tap, once, with Undo', (tester) async {
      await chai();
      await open(tester);
      await add(tester);
      expect(here('Tap to add at once'), findsOneWidget);
      final tile = find.descendant(
        of: find.byType(UsualTiles),
        matching: find.text('Chai'),
      );
      await tester.tap(tile);
      await tester.tap(tile, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(await entries(), hasLength(7));
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await entries(), hasLength(6));
    });

    testWidgets('are hidden or turned off after a long press', (tester) async {
      await chai();
      await open(tester);
      await add(tester);
      await tester.longPress(find.text('Chai').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop these'));
      await rest(tester);
      expect(find.byType(UsualTiles), findsNothing);
      expect(here('You will not see these any more.'), findsOneWidget);
      expect(
        (await settings.suggestions()).wants(SuggestionKind.usual),
        isFalse,
      );
      await tester.tap(here('Undo'));
      await rest(tester);
      expect(find.byType(UsualTiles), findsOneWidget);
    });

    testWidgets('fill in only the name while amounts are hidden', (
      tester,
    ) async {
      await settings.setHideAmounts(true);
      await chai();
      await open(tester);
      await add(tester);
      expect(find.text('₹20'), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(UsualTiles),
          matching: find.text('Chai'),
        ),
      );
      await rest(tester);
      expect(await entries(), hasLength(6));
      expect(lineOf(tester), 'Chai ');
    });
  });

  testWidgets('a note completes itself and goes on with the amount', (
    tester,
  ) async {
    for (final day in [3, 6]) {
      await spend(50000, note: 'Petrol', day: Day(2027, 4, day));
    }
    await open(tester);
    await add(tester);
    await write(tester, 'pet');
    await tester.tap(here('Petrol'));
    await rest(tester);
    expect(lineOf(tester), 'Petrol ');
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('an open bill is ticked instead of counted twice', (
    tester,
  ) async {
    await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Internet',
      planned: 100000,
      categoryId: 'builtin-utilities',
      dueDay: 15,
    );
    await open(tester);
    await add(tester);
    await write(tester, 'internet 1000');
    await tester.tap(find.text('Tick Internet'));
    await tester.pumpAndSettle();
    expect(find.text('Internet: Paid'), findsOneWidget);
    expect(await entries(), isEmpty);
  });

  testWidgets('a card bill asks what is in it already', (tester) async {
    await open(tester);
    await add(tester);
    await write(tester, 'HDFC 9000');
    await tester.tap(likely('All'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Card bill'));
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Adds ₹9,000'), findsOneWidget);
    await tester.tap(find.byTooltip('Close').hitTestable().last);
    await tester.pumpAndSettle();
    expect(await entries(), isEmpty);
    expect(lineOf(tester), 'HDFC 9000');
  });

  testWidgets('the day, a goal and friends all go along', (tester) async {
    await GoalStore(db).add(
      name: 'Goa trip',
      type: GoalType.trip,
      target: 3000000,
      opening: 10000,
      date: Day(2027, 6, 20),
    );
    await open(tester);
    await add(tester);
    await write(tester, 'Dinner 600');
    await tester.tap(here('Today'));
    await tester.pumpAndSettle();
    // Straight to the calendar, at today.
    expect(find.text('Yesterday'), findsNothing);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('11'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(here('Yesterday'), findsOneWidget);
    await tester.tap(here('Pay from a goal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Goa trip').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('Paid from Goa trip'), findsOneWidget);
    await tester.tap(here('Split a bill'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Anu');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(here('Your share ₹300, lent ₹300'), findsOneWidget);
    expect(lineOf(tester), 'Dinner 600');
    await tester.tap(save);
    await tester.pumpAndSettle();
    final saved = (await entries()).single;
    expect(
      (saved.amount, saved.fromGoal, saved.day, saved.note),
      (30000, 10000, testToday.addDays(-1), 'Dinner'),
    );
    expect((await DebtStore(db).sharesOf(saved.id)).single.amount, 30000);
  });

  testWidgets('an event is one tap, and brings its cost and category', (
    tester,
  ) async {
    final occasions = OccasionStore(db);
    final diwali = await occasions.add(
      name: 'Diwali',
      kind: OccasionKind.festival,
      start: Day(2027, 4, 20),
      budget: 500000,
    );
    await open(tester);
    await add(tester);
    await write(tester, 'Lamps 300');
    await tester.tap(find.text('For Diwali?'));
    await tester.pumpAndSettle();
    if (find.byTooltip('Close').evaluate().length > 1) {
      await tester.tap(find.text('Diwali').last);
      await tester.pumpAndSettle();
    }
    await tester.tap(likely('Shopping'));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((await entries()).single.occasionId, diwali);
  });

  testWidgets('number keys are remembered, and so is the line', (tester) async {
    await open(tester);
    await add(tester);
    await write(tester, 'Petrol');
    await tester.tap(here('Number keys'));
    await tester.pumpAndSettle();
    expect(find.byType(Keypad), findsOneWidget);
    expect(find.text('Petrol'), findsWidgets);
    await tester.tap(
      find.descendant(of: find.byType(Keypad), matching: find.text('7')),
    );
    await tester.pumpAndSettle();
    expect(await hasKeys(tester), isTrue);
    expect(find.text('Type in one line'), findsNothing);
    await tester.tap(find.byTooltip('Type in one line'));
    await rest(tester);
    expect(lineOf(tester), 'Petrol 7');
    expect(save, findsOneWidget);
    expect(await hasKeys(tester), isFalse);
  });

  testWidgets('number keys say how to get back to the line', (tester) async {
    await open(tester);
    await add(tester);
    await tester.tap(here('Number keys'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await add(tester);
    expect(find.byType(Keypad), findsOneWidget);
    await tester.tap(find.byTooltip('Type in one line'));
    await tester.pumpAndSettle();
    expect(find.byType(Keypad), findsNothing);
    expect(await hasKeys(tester), isFalse);
  });

  testWidgets('the settings offer the line and the number keys', (
    tester,
  ) async {
    await open(tester);
    GoRouter.of(tester.element(find.byType(NavBar))).go('/settings/adding');
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Number keys'));
    expect(await hasKeys(tester), isTrue);
    await reachAndTap(tester, find.text('Type in one line'));
    expect(await hasKeys(tester), isFalse);
  });

  testWidgets('a half-typed line comes back after the app was away', (
    tester,
  ) async {
    await open(tester);
    await add(tester);
    await write(tester, '7 up 40');
    await tester.tap(likely('Shopping'));
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    await add(tester);
    await write(tester, '100 pipers ₹90');
    leaveApp(tester);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpWidget(const SizedBox());
    returnToApp(tester);
    // The page itself is remembered as well.
    await open(tester);
    await rest(tester);
    expect(lineOf(tester), '100 pipers ₹90');
    expect(card('₹90'), findsOneWidget);
  });

  testWidgets('Event Counter fills in the name, and only the button saves', (
    tester,
  ) async {
    // Asked before what it may see.
    await settings.setLinkSharing(const LinkSharing());
    final other = FakeEventCounter();
    await open(tester, eventCounter: other);
    other.ask({'what': 'expense', 'name': "Mum's birthday"});
    await rest(tester);
    expect(lineOf(tester), "Mum's birthday ");
    await write(tester, "Mum's birthday 500");
    await tester.tap(likely('Shopping'));
    await tester.pumpAndSettle();
    expect(await entries(), isEmpty);
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect((await entries()).single.note, "Mum's birthday");
  });

  testWidgets('the keyboard learns nothing', (tester) async {
    await open(tester);
    await add(tester);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enableSuggestions, isFalse);
    expect(field.autocorrect, isFalse);
    expect(field.enableIMEPersonalizedLearning, isFalse);
  });

  testWidgets('notes that are not wanted name no category', (tester) async {
    await settings.changeSuggestions(
      testToday,
      (choices) => choices.turned(SuggestionKind.notes, on: false),
    );
    await open(tester);
    await add(tester);
    await write(tester, 'petrol 500');
    expect(card('Transport'), findsNothing);
    expect(here('Choose a category'), findsOneWidget);
  });

  for (final (name, size, scale) in [
    ('a small phone', const Size(360, 640), 1.0),
    ('a narrow phone', const Size(320, 640), 1.0),
    ('a narrow phone with large text', const Size(320, 640), 2.0),
    ('a phone with large text', const Size(411, 914), 2.0),
    ('a phone on its side', const Size(844, 390), 1.0),
    ('half a screen', const Size(411, 420), 1.0),
    ('a tablet', const Size(800, 1280), 1.0),
  ]) {
    testWidgets('fits on $name', (tester) async {
      final handle = tester.ensureSemantics();
      await chai();
      await open(tester, size: size * 2.625, textScale: scale);
      await add(tester);
      for (final keyboard in [0.0, 0.42]) {
        tester.view.viewInsets = FakeViewPadding(
          bottom: size.height * keyboard * 2.625,
        );
        for (final line in ['', 'Petrol 1234567.89', 'Kunafa 240', 'a 1 2']) {
          await write(tester, line);
          expect(tester.takeException(), isNull, reason: line);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          final field = tester.getRect(find.byType(EditableText));
          expect(field.top, greaterThanOrEqualTo(0));
          expect(field.bottom, lessThanOrEqualTo(size.height * (1 - keyboard)));
        }
      }
      tester.view.viewInsets = FakeViewPadding.zero;
      await write(tester, 'Kunafa 240');
      if (size.height > 600) {
        // Whole, and not half beneath the title.
        await tester.drag(
          find.byType(SingleChildScrollView).first,
          const Offset(0, 400),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      }
      handle.dispose();
    });
  }

  testWidgets('a screen reader hears the category and what a card adds', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await chai();
    await open(tester);
    await add(tester);
    expect(tester.getSemantics(find.byType(UsualTiles)), isNotNull);
    expect(find.bySemanticsLabel('Chai ₹20'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('What you bought and the amount')),
      findsWidgets,
    );
    await write(tester, 'petrol 500');
    expect(
      tester.getSemantics(likely('Transport')),
      isSemantics(
        label: 'Transport',
        isButton: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('one that exists has a page of its own', (tester) async {
    await spend(9000, note: 'Coffee');
    final id = (await entries()).single.id;
    await open(tester);
    GoRouter.of(tester.element(find.byType(NavBar))).go('/entry/$id');
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
    expect(find.byTooltip('Type in one line'), findsNothing);
    expect(find.text('Money back'), findsOneWidget);
  });
}
