import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/domain/look.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/ui/colour_math.dart';
import 'package:spendlight/ui/icons.dart';
import 'package:spendlight/ui/keypad.dart';
import 'package:spendlight/ui/limit_bar.dart';
import 'package:spendlight/ui/list_row.dart';
import 'package:spendlight/ui/nav_bar.dart';
import 'package:spendlight/ui/lamp_page.dart';
import 'package:spendlight/ui/palette.dart';

import '../ui/show.dart' show findIcon;
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);

void main() {
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) =>
      pumpApp(tester, DatabaseOpened(db, isNew: false), textScale: textScale);

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  Future<void> tapTip(WidgetTester tester, String tip) =>
      reachAndTap(tester, find.byTooltip(tip));

  Future<void> openSettings(WidgetTester tester, String page) async {
    await openMore(tester);
    await tapText(tester, page);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }

  Finder tab(String name) =>
      find.descendant(of: find.byType(NavBar), matching: find.text(name));

  Future<String> spend(
    int amount, {
    Day? day,
    String note = '',
    String category = 'fun',
  }) => store.addEntry(
    amount: amount,
    day: day ?? testToday,
    calendar: calendar,
    categoryId: 'builtin-$category',
    note: note,
  );

  group('tabs', () {
    testWidgets('are chosen, and what is left out stays reachable', (
      tester,
    ) async {
      await open(tester);
      await openSettings(tester, 'Tabs');
      await tapTip(tester, 'Take Bills out');
      await tapTip(tester, 'Add Activity');
      expect(
        find.textContaining('Two fit between Month and More.'),
        findsOneWidget,
      );
      // Moving without dragging, and saying where it went.
      await tapTip(tester, 'Move Activity');
      await tapText(tester, 'Move to the top');
      expect(find.text('Activity: now 1 of 2'), findsOneWidget);
      // It goes as soon as it is no longer true.
      await tapTip(tester, 'Take Plan out');
      expect(find.text('Activity: now 1 of 2'), findsNothing);
      await tapTip(tester, 'Add Bills');
      await back(tester);
      expect(find.text('Month, Activity, Bills'), findsOneWidget);
      await reachAndTap(tester, find.text('Insights'));
      expect(find.text('Nothing to compare yet'), findsOneWidget);
      await back(tester);
      await tester.tap(tab('Bills'));
      await tester.pumpAndSettle();
      expect(find.text('Add a bill'), findsOneWidget);
    });

    testWidgets('taking out the open one leads back to Month', (tester) async {
      await open(tester);
      await tester.tap(tab('Plan'));
      await tester.pumpAndSettle();
      await openSettings(tester, 'Tabs');
      await tapTip(tester, 'Take Plan out');
      // The settings stay open meanwhile.
      expect(find.text('At the bottom'), findsOneWidget);
      await back(tester);
      await openMonth(tester);
      expect(find.text('Left to spend'), findsOneWidget);
      expect(tab('Plan'), findsNothing);
    });

    testWidgets('Month and More are always there', (tester) async {
      await settings.changeTabs((_) => const TabLayout([]));
      await open(tester);
      expect(tab('Month'), findsOneWidget);
      expect(tab('More'), findsOneWidget);
      await tester.tap(find.byTooltip('Add expense'));
      await tester.pumpAndSettle();
      expect(find.byType(Keypad), findsOneWidget);
    });

    testWidgets('the usual ones come back, with Undo', (tester) async {
      await settings.changeTabs((_) => const TabLayout([AppTab.bills]));
      await open(tester);
      await openSettings(tester, 'Tabs');
      await tapText(tester, 'Back to the usual layout');
      expect((await settings.watchTabsNow(tester)), const TabLayout());
      await tapText(tester, 'Undo');
      expect((await settings.watchTabsNow(tester)).tabs, [AppTab.bills]);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('four of them fit at text size $scale', (tester) async {
        final handle = tester.ensureSemantics();
        await settings.changeTabs(
          (_) => const TabLayout([AppTab.insights, AppTab.activity]),
        );
        await open(tester, textScale: scale);
        await expectAccessible(tester);
        for (final name in ['Insights', 'Activity', 'More', 'Month']) {
          await tester.tap(tab(name));
          await tester.pumpAndSettle();
        }
        handle.dispose();
      });
    }
  });

  group('the Month screen', () {
    testWidgets('sections are hidden, shown and moved', (tester) async {
      await GoalStore(db).setLimits({'want': 5000}, period: april);
      await spend(7000);
      await open(tester);
      expect(find.byType(LimitBar), findsNothing);
      await tapText(tester, 'Arrange this page');
      await tester.tap(find.byType(Switch).at(1));
      await tester.tap(find.byType(Switch).at(2));
      await tester.pumpAndSettle();
      await tapTip(tester, 'Move Spending');
      await tapText(tester, 'Move to the top');
      await back(tester);
      expect(find.text('All bills'), findsNothing);
      // Whether the salary is there still has to be said somewhere.
      expect(find.text('Not in yet'), findsOneWidget);
      expect(find.text('₹70 of ₹50'), findsOneWidget);
      final spending = tester.getTopLeft(find.text('Spending')).dy;
      // The first one is the shortcut.
      expect(find.text('Limits'), findsNWidgets(2));
      expect(
        spending,
        lessThan(tester.getTopLeft(find.text('Limits').last).dy),
      );
    });

    testWidgets('going over is never hidden with the goals', (tester) async {
      final goals = GoalStore(db);
      final trip = await goals.add(
        name: 'Goa',
        type: GoalType.trip,
        target: 100000,
        opening: 50000,
      );
      expect(trip, isNotEmpty);
      await spend(6100000);
      await settings.changeMonthLayout(
        (now) => now.showing(MonthSection.goals, isShown: false),
      );
      await open(tester);
      expect(find.text('Cover this from a goal'), findsOneWidget);
    });

    testWidgets('a long list folds when something follows it', (tester) async {
      for (var i = 1; i <= 12; i++) {
        await spend(i * 100, note: 'Thing $i');
      }
      await settings.changeMonthLayout(
        (now) => now.moved(MonthSection.spending, 0),
      );
      await open(tester);
      await tapText(tester, 'Show all 12');
      await tester.scrollUntilVisible(
        find.text('Thing 1'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Show all 12'), findsNothing);
    });

    testWidgets('limits of a past month cannot be changed there', (
      tester,
    ) async {
      await settings.changeMonthLayout(
        (now) => now.showing(MonthSection.limits, isShown: true),
      );
      await open(tester);
      expect(find.text('Set limits'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pumpAndSettle();
      expect(find.text('Set limits'), findsNothing);
      expect(find.text('Limits'), findsNothing);
    });
  });

  group('adding an expense', () {
    Future<void> add(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Add expense'));
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String digits) async {
      for (final digit in digits.split('')) {
        await tester.tap(
          find.descendant(of: find.byType(Keypad), matching: find.text(digit)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    testWidgets('with a button, a tap only chooses', (tester) async {
      await settings.changeQuickEntry((now) => now.change(hasSaveButton: true));
      await open(tester);
      await add(tester);
      await tapText(tester, 'Fun');
      expect(find.byType(Keypad), findsOneWidget);
      await type(tester, '25');
      await tapText(tester, 'Transport');
      await tapText(tester, 'Save');
      final entry = (await db.select(db.entries).get()).single;
      expect((entry.amount, entry.categoryId), (2500, 'builtin-transport'));
    });

    testWidgets('three side by side, and back to the usual', (tester) async {
      await open(tester);
      await openSettings(tester, 'Adding expenses');
      await reachAndTap(tester, find.text('3'));
      await back(tester);
      await openMonth(tester);
      await add(tester);
      double top(String name) => tester.getTopLeft(find.text(name)).dy;
      expect(top('Transport'), top('Groceries'));
      expect(top('Shopping'), greaterThan(top('Groceries')));
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await openSettings(tester, 'Adding expenses');
      await tapText(tester, 'Back to the usual layout');
      expect(
        await whilePumping(tester, settings.watchQuickEntry().first),
        const QuickEntry(),
      );
    });

    testWidgets('hidden fields are behind More, and show when they matter', (
      tester,
    ) async {
      await settings.changeQuickEntry(
        (now) => now.change(hasDate: false, hasNote: false, hasGoal: false),
      );
      final id = await spend(100, day: Day(2027, 4, 2), note: 'Bag');
      await open(tester);
      await add(tester);
      expect(find.text('Yesterday'), findsNothing);
      expect(find.text('Note'), findsNothing);
      await tester.tap(find.byTooltip('More'));
      await tester.pumpAndSettle();
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.text('Note'), findsOneWidget);
      expect(find.byTooltip('More'), findsNothing);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      // An expense that exists shows everything it says.
      expect(id, isNotEmpty);
      await tapText(tester, 'Bag');
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Yesterday'), findsOneWidget);
      expect(find.byTooltip('More'), findsNothing);
    });

    testWidgets('typing a note keeps the keyboard', (tester) async {
      await open(tester);
      await add(tester);
      final note = find.byType(TextField);
      await tester.tap(note);
      await tester.pump();
      // The keyboard comes up, and the keypad has to move.
      tester.view.viewInsets = const FakeViewPadding(bottom: 800);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      await tester.enterText(note, 'Lunch');
      await tester.pumpAndSettle();
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isTrue);
      expect(find.text('Lunch'), findsOneWidget);
    });

    testWidgets('a note can be seen while it is typed in landscape', (
      tester,
    ) async {
      await open(tester);
      await add(tester);
      tester.view.physicalSize = const Size(2400, 1080);
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();
      final note = find.byType(TextField);
      await reachAndTap(tester, note);
      tester.view.viewInsets = const FakeViewPadding(bottom: 550);
      await tester.pumpAndSettle();
      await tester.enterText(note, 'Lunch');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isTrue);
      final rect = tester.getRect(find.byType(EditableText));
      expect(rect.bottom, lessThanOrEqualTo((1080 - 550) / 2.625));
      expect(rect.top, greaterThanOrEqualTo(0));
    });

    testWidgets('the keypad stays clear of the buttons of the phone', (
      tester,
    ) async {
      await open(tester);
      tester.view
        ..padding = const FakeViewPadding(bottom: 126)
        ..viewPadding = const FakeViewPadding(bottom: 126);
      addTearDown(tester.view.reset);
      await tester.pumpAndSettle();
      await add(tester);
      final screen = tester.view.physicalSize.height / 2.625;
      expect(
        tester.getBottomLeft(find.byType(Keypad)).dy,
        lessThanOrEqualTo(screen - 48),
      );
    });

    testWidgets('the left hand gets Add and the erase key', (tester) async {
      await open(tester);
      double x(Finder finder) => tester.getCenter(finder).dx;
      final middle = tester.view.physicalSize.width / 2.625 / 2;
      expect(x(find.byTooltip('Add expense')), closeTo(middle, 1));
      await openSettings(tester, 'Adding expenses');
      await tapText(tester, 'For the left hand');
      await back(tester);
      await openMonth(tester);
      expect(x(find.byTooltip('Add expense')), lessThan(100));
      await add(tester);
      expect(x(findIcon(AppIcon.backspace)), lessThan(150));
    });
  });

  group('activity', () {
    testWidgets('shows all months, and a bill opens in its own', (
      tester,
    ) async {
      await spend(100, day: Day(2027, 3, 3), note: 'Old');
      await spend(200, note: 'New');
      final rent = await store.addFixed(
        period: march,
        calendar: calendar,
        name: 'Rent',
        planned: 90000,
        categoryId: 'builtin-home',
      );
      await store.markPaid(
        rent,
        paidAt: DateTime(2027, 4, 2, 12).millisecondsSinceEpoch,
      );
      await open(tester);
      await reachAndTap(tester, find.text('See all').last);
      expect(find.text('April 2027'), findsOneWidget);
      expect(find.text('March 2027'), findsOneWidget);
      expect(find.text('Bill for March 2027'), findsOneWidget);
      // It says nothing about moving, because nothing moves.
      await tapText(tester, 'Old');
      expect(find.textContaining('saved in March'), findsNothing);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Rent');
      await tapText(tester, 'Save');
      expect((await store.month(march, calendar)).fixed, hasLength(1));
      expect((await store.month(april, calendar)).fixed, isEmpty);
    });

    testWidgets('more is loaded while scrolling', (tester) async {
      await db.batch((batch) {
        batch.insertAll(db.entries, [
          for (var i = 0; i < 250; i++)
            EntriesCompanion.insert(
              id: 'e$i',
              monthId: april.id,
              kind: EntryKind.expense,
              amount: 100,
              day: april.start.addDays(i % 12),
            ),
        ]);
      });
      await open(tester);
      await openSettings(tester, 'Activity');
      await tester.scrollUntilVisible(
        find.text('Thu, 1 Apr'),
        500,
        scrollable: find.byType(Scrollable).hitTestable().first,
      );
      expect(find.text('Thu, 1 Apr'), findsOneWidget);
    });
  });

  group('colours', () {
    Palette palette(WidgetTester tester) =>
        Palette.of(tester.element(find.byType(Scaffold).last));

    testWidgets('a ready-made one applies at once and is put back', (
      tester,
    ) async {
      await open(tester);
      final before = palette(tester);
      await openSettings(tester, 'Theme and colours');
      await tapText(tester, 'Teal');
      expect(palette(tester).accent, isNot(before.accent));
      expect(palette(tester).ink, before.ink);
      await tapText(tester, 'Sage');
      expect(palette(tester).background, isNot(before.background));
      await tapText(tester, 'Back to the original colours');
      expect(palette(tester), before);
      await tapText(tester, 'Undo');
      expect(palette(tester).accent, isNot(before.accent));
    });

    testWidgets('an own one that means something else is moved on', (
      tester,
    ) async {
      await open(tester);
      await openSettings(tester, 'Theme and colours');
      await reachAndTap(tester, find.text('Your own').first);
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'FFB5');
      await tester.pumpAndSettle();
      expect(find.textContaining('too close'), findsNothing);
      await tester.enterText(find.byType(TextField), 'FFB51F');
      await tester.pumpAndSettle();
      expect(
        find.textContaining('too close to the colour for money you still'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'ZZZZZZ');
      await tester.pumpAndSettle();
      expect(find.textContaining('Use 6 letters'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '2F6B5E');
      await tester.pumpAndSettle();
      expect(find.textContaining('Shown as '), findsOneWidget);
      await tester.tap(find.text('Save').last);
      await tester.pumpAndSettle();
      expect(find.text('Colours changed'), findsOneWidget);
      expect(palette(tester).accent, isNot(Palette.day.accent));
    });

    for (final look in [
      const Look(),
      const Look(accent: Tint(205, 85), tint: Tint(150, 40)),
      const Look(mode: LookMode.dark, trueBlack: true),
    ]) {
      testWidgets('icons stand out from their buttons: ${look.toStored()}', (
        tester,
      ) async {
        await settings.changeLook((_) => look);
        await open(tester);
        final plus = find.descendant(
          of: find.byTooltip('Add expense'),
          matching: find.byType(LineIcon),
        );
        final icon = tester.element(plus);
        final button = tester.widget<Material>(
          find.ancestor(of: plus, matching: find.byType(Material)).first,
        );
        expect(button.color, palette(tester).accent);
        expect(
          contrast(IconTheme.of(icon).color!, button.color!),
          greaterThan(4.5),
        );
      });
    }

    testWidgets('a code can be typed on a small phone', (tester) async {
      await open(tester);
      tester.view.physicalSize = const Size(945, 1680);
      addTearDown(tester.view.reset);
      await openSettings(tester, 'Theme and colours');
      await reachAndTap(tester, find.text('Your own').first);
      final field = find.byType(TextField);
      await reachAndTap(tester, field);
      // The keyboard leaves so little that the preview has to move.
      tester.view.viewInsets = const FakeViewPadding(bottom: 735);
      await tester.pumpAndSettle();
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isTrue);
      await tester.enterText(field, '2F6B5E');
      await tester.pumpAndSettle();
      expect(find.text('2F6B5E'), findsOneWidget);
    });

    testWidgets('locking does not change them', (tester) async {
      await settings.changeLook(
        (_) => const Look(mode: LookMode.dark, accent: Tint(205, 85)),
      );
      final opened = await pumpApp(tester, DatabaseOpened(db, isNew: false));
      final before = palette(tester);
      expect(before.brightness, Brightness.dark);
      opened.showLocked();
      await tester.pumpAndSettle();
      final room = tester.element(find.byType(LampRoom));
      expect(Palette.of(room).background, before.background);
    });
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the settings are accessible at text size $scale', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await settings.changeLook((_) => const Look(accent: Tint(40, 35)));
      await open(tester, textScale: scale);
      await openMore(tester);
      // Every row at once, and none half below the title.
      tester.view.physicalSize = const Size(1080, 9000);
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      for (final page in [
        'Suggestions',
        'Theme and colours',
        'Tabs',
        'Month screen',
        'Adding expenses',
        'Activity',
      ]) {
        await tapText(tester, page);
        if (page == 'Adding expenses' && scale == 1) {
          // Moves a title out of the edge where the page fades away.
          await tester.drag(find.text('Categories'), const Offset(0, -70));
          await tester.pumpAndSettle();
        }
        await expectAccessible(tester);
        await back(tester);
      }
      await tapText(tester, 'Theme and colours');
      await reachAndTap(tester, find.text('Your own').first);
      expect(find.text('Save'), findsWidgets);
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('About leads to the pages in the browser', (tester) async {
    await pumpApp(tester, await openedDatabase());
    final opened = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('spendlight/device'),
      (call) async {
        if (call.method != 'openPage') return null;
        opened.add(call.arguments as String);
        return opened.length < 2;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('spendlight/device'),
        null,
      ),
    );
    await openMore(tester);
    await reachAndTap(tester, find.text('About'));
    await expectAccessible(tester);
    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(opened.single, endsWith('/PRIVACY.md'));
    expect(find.byType(SnackBar), findsNothing);
    // Without a browser the address is shown instead.
    await tester.tap(find.text('Source code'));
    await tester.pumpAndSettle();
    expect(find.text(opened.last), findsOneWidget);
    expect(find.text('Developer'), findsOneWidget);
    await tester.tap(find.text('Venkata Rajesh Murala'));
    await tester.pumpAndSettle();
    expect(opened.last, 'https://github.com/mvrk33');
    await reachAndTap(tester, find.text('Licences of what it is built with'));
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('every step of the first setup starts at its top', (
    tester,
  ) async {
    final db = memoryDatabase();
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: true),
      isSetUp: false,
      size: const Size(945, 1680),
    );
    await tester.tap(find.text('Start without an account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '60000');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Last step').hitTestable(), findsOneWidget);
  });

  testWidgets('large text on a small phone keeps names and amounts whole', (
    tester,
  ) async {
    final db = memoryDatabase();
    await SettingsStore(db).setCurrency('INR');
    await LedgerStore(db).addEntry(
      amount: 1250000000,
      day: testToday,
      calendar: MonthCalendar(const StartDay(1)),
      categoryId: 'builtin-groceries',
    );
    await pumpApp(
      tester,
      await openedDatabase(database: db),
      textScale: 2,
      size: const Size(840, 1491),
    );
    await reachAndTap(tester, find.text('See all').last);
    final name = tester.getSize(find.text('Groceries').last);
    // It has the row to itself, not three letters on each of many lines.
    expect(name.width, greaterThan(190));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tablet keeps names and amounts together', (tester) async {
    final db = memoryDatabase();
    await LedgerStore(db).addEntry(
      amount: 5000,
      day: testToday,
      calendar: MonthCalendar(const StartDay(1)),
      categoryId: 'builtin-groceries',
    );
    await pumpApp(
      tester,
      await openedDatabase(database: db),
      size: const Size(3360, 2100),
    );
    final row = tester.getSize(
      find.ancestor(of: find.text('Groceries'), matching: find.byType(ListRow)),
    );
    expect(row.width, lessThanOrEqualTo(720));
    expect(tester.takeException(), isNull);
  });

  testWidgets('hidden amounts are called hidden', (tester) async {
    final db = memoryDatabase();
    await LedgerStore(db).addEntry(
      amount: 5000,
      day: testToday,
      calendar: MonthCalendar(const StartDay(1)),
      categoryId: 'builtin-groceries',
    );
    await SettingsStore(db).setHideAmounts(true);
    await pumpApp(tester, await openedDatabase(database: db));
    expect(find.bySemanticsLabel(RegExp('Amount hidden')), findsWidgets);
  });
}

extension on SettingsStore {
  Future<TabLayout> watchTabsNow(WidgetTester tester) =>
      whilePumping(tester, watchTabs().first);
}
