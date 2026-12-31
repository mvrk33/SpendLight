import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/copy_plan.dart';
import 'package:spendlight/features/new_month/bill_row.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/big_amount.dart';
import 'package:spendlight/ui/lamp.dart';

import 'pump_app.dart';
import 'readable_text.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);
final march = calendar.before(april);

/// What the lamp says is left. The same stands ready in its short form.
Finder inLamp(String amount) => find.descendant(
  of: find.descendant(of: find.byType(Lamp), matching: find.byType(BigAmount)),
  matching: find.text(amount),
);

void main() {
  late AppDatabase db;
  late LedgerStore store;

  setUp(() {
    db = memoryDatabase();
    store = LedgerStore(db);
  });

  Future<void> open(WidgetTester tester, {double textScale = 1}) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    textScale: textScale,
    // Everything on a page is in sight.
    size: const Size(1080, 4200),
  );

  /// March: pay 60,000, bills 32,000, and [spent] spent.
  Future<void> fillMarch({int spent = 2570000}) async {
    await store.setSalary(6000000, period: march, onlyThisMonth: false);
    for (final (name, amount, lastDay) in [
      ('Rent', 2000000, null),
      ('Electricity', 200000, null),
      ('Car loan', 1000000, march.lastDay),
    ]) {
      final id = await store.addFixed(
        period: march,
        calendar: calendar,
        name: name,
        planned: amount,
        categoryId: 'builtin-home',
        dueDay: 5,
        lastDay: lastDay,
      );
      await store.markPaid(id, actual: name == 'Electricity' ? 230000 : null);
    }
    await store.addEntry(
      amount: spent,
      day: Day(2027, 3, 9),
      calendar: calendar,
      categoryId: 'builtin-fun',
    );
  }

  testWidgets('a new month is set up with the leftover brought in', (
    tester,
  ) async {
    await fillMarch();
    await open(tester);
    // No misleading amount before the bills are known.
    expect(find.text('Left to spend'), findsNothing);

    await tester.tap(find.text('Set up April'));
    await tester.pumpAndSettle();
    // 60,000 less rent and electricity.
    expect(inLamp('₹38,000'), findsOneWidget);
    expect(find.text('March ended with ₹2,000 left'), findsOneWidget);
    expect(find.textContaining('Car loan ended'), findsOneWidget);

    await tester.tap(find.text('Bring it into April'));
    await tester.pumpAndSettle();
    expect(inLamp('₹40,000'), findsOneWidget);
    await tester.tap(find.text('Use ₹2,300, what you paid'));
    await tester.pumpAndSettle();
    expect(inLamp('₹39,700'), findsOneWidget);

    // Nothing is saved until the button is pressed.
    expect(await db.select(db.budgetMonths).get(), hasLength(1));
    await tester.tap(find.text('Start April'));
    await tester.pumpAndSettle();
    expect(find.text('Left to spend'), findsOneWidget);
    expect(findLeft('₹39,700'), findsOneWidget);
    expect(find.text('April is ready with 2 bills'), findsOneWidget);
    expect(find.textContaining('left over'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Set up April'), findsOneWidget);
  });

  testWidgets('two quick taps start the month once', (tester) async {
    await fillMarch();
    await open(tester);
    await tester.tap(find.text('Set up April'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start April'));
    await tester.tap(find.text('Start April'), warnIfMissed: false);
    await tester.pumpAndSettle();
    final items = await db.select(db.fixedItems).get();
    expect(items.where((i) => i.monthId == april.id), hasLength(2));
  });

  testWidgets('an unticked bill is left out', (tester) async {
    await fillMarch();
    await open(tester);
    await tester.tap(find.text('Set up April'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Rent'));
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    expect(inLamp('₹58,000'), findsOneWidget);
    await tester.tap(find.text('Start April'));
    await tester.pumpAndSettle();
    expect(find.text('Rent'), findsNothing);
    expect(find.text('Electricity'), findsOneWidget);
  });

  group('with three months before it', () {
    /// January to March, each with rent and internet, and the gym by hand.
    Future<void> fillThree() async {
      final months = [
        for (var ago = 3; ago > 0; ago--) calendar.step(april, -ago),
      ];
      await store.setSalary(
        6000000,
        period: months.first,
        onlyThisMonth: false,
      );
      final series = <CopySource>[];
      for (final month in months) {
        if (month == months.first) {
          for (final (name, amount) in [
            ('Rent', 1800000),
            ('Internet', 100000),
          ]) {
            await store.addFixed(
              period: month,
              calendar: calendar,
              name: name,
              planned: amount,
              categoryId: name == 'Rent' ? 'builtin-home' : 'builtin-utilities',
              dueDay: 5,
            );
          }
        } else {
          await store.startMonth(
            period: month,
            copy: [
              for (final row in CopyPlan.of(
                from: series,
                to: month,
                calendar: calendar,
                existing: const {},
              ).ready)
                (row: row, planned: row.source.planned),
            ],
          );
        }
        series
          ..clear()
          ..addAll(await store.copySources(month));
        for (final item in (await store.month(month, calendar)).fixed) {
          await store.markPaid(
            item.id,
            actual: item.name == 'Internet' ? 109900 : null,
          );
        }
        await store.addEntry(
          amount: 120000,
          day: month.start.addDays(4),
          calendar: calendar,
          categoryId: 'builtin-health',
          note: 'Gym',
        );
        // So that nothing is left over to ask about.
        await store.addEntry(
          amount: 6000000 - 1800000 - 109900 - 120000,
          day: month.start.addDays(9),
          calendar: calendar,
          categoryId: 'builtin-fun',
        );
      }
    }

    Future<void> openSetUp(
      WidgetTester tester, {
      double textScale = 1,
      Brightness brightness = Brightness.light,
      Size size = const Size(1080, 2400),
    }) async {
      await fillThree();
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: false),
        textScale: textScale,
        brightness: brightness,
        size: size,
      );
      await reachAndTap(tester, find.text('Set up April'));
    }

    Finder checkOf(String name) => find.descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(BillRow)),
      matching: find.byType(CheckCircle),
    );

    testWidgets('a better amount is taken, and taken back', (tester) async {
      await openSetUp(tester);
      expect(find.text('2 bills to copy'), findsOneWidget);
      expect(inLamp('₹41,000'), findsOneWidget);
      expect(find.text('You paid this the last 2 times'), findsOneWidget);
      await tester.tap(find.text('Use ₹1,099'));
      await tester.pumpAndSettle();
      expect(inLamp('₹40,901'), findsOneWidget);
      expect(find.text('Use ₹1,099'), findsNothing);

      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(inLamp('₹41,000'), findsOneWidget);
      expect(find.text('Use ₹1,099'), findsOneWidget);
    });

    testWidgets('an amount typed by hand is what is saved', (tester) async {
      await openSetUp(tester);
      await tester.tap(find.text('Use ₹1,099'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('₹1,099'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'nonsense');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Enter an amount'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '1,250');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(inLamp('₹40,750'), findsOneWidget);
      // Its own amount has nothing to go back to.
      expect(find.text('Undo'), findsNothing);
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      final data = await store.month(april, calendar);
      expect(
        {for (final item in data.fixed) item.name: item.planned},
        {'Rent': 1800000, 'Internet': 125000},
      );
    });

    testWidgets('all bills are turned off and on together', (tester) async {
      await openSetUp(tester);
      await tester.tap(find.text('Turn all off'));
      await tester.pumpAndSettle();
      expect(inLamp('₹60,000'), findsOneWidget);
      await tester.tap(find.text('Rent'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 2 bills to copy'), findsOneWidget);
      await tester.tap(find.text('Turn all on'));
      await tester.pumpAndSettle();
      expect(inLamp('₹41,000'), findsOneWidget);
    });

    testWidgets('another month can be copied', (tester) async {
      await openSetUp(tester);
      await tester.tap(find.text('Rent'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Copy from'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('January 2027'));
      await tester.pumpAndSettle();
      expect(find.textContaining('January'), findsOneWidget);
      // A new list starts with everything.
      expect(find.text('2 bills to copy'), findsOneWidget);
    });

    testWidgets('what was paid by hand becomes a bill when ticked', (
      tester,
    ) async {
      await openSetUp(tester);
      expect(find.text('You also paid'), findsOneWidget);
      expect(tester.widget<CheckCircle>(checkOf('Gym')).isOn, isFalse);
      expect(inLamp('₹41,000'), findsOneWidget);
      await tester.tap(find.text('Gym'));
      await tester.pumpAndSettle();
      expect(inLamp('₹39,800'), findsOneWidget);

      // What was ticked stays, and only the offers go.
      await reachAndTap(tester, find.text('Stop suggestions'));
      expect(find.text('Gym'), findsOneWidget);
      expect(find.text('Use ₹1,099'), findsNothing);
      expect(inLamp('₹39,800'), findsOneWidget);

      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      final data = await store.month(april, calendar);
      expect(data.fixed.map((item) => item.name), contains('Gym'));
      expect(data.summary(testToday).left, 3980000);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await store.month(april, calendar)).fixed, isEmpty);
    });

    testWidgets('its amount is part of what ticks it', (tester) async {
      final handle = tester.ensureSemantics();
      await openSetUp(tester);
      await tester.tap(find.text('₹1,200'));
      await tester.pumpAndSettle();
      expect(tester.widget<CheckCircle>(checkOf('Gym')).isOn, isTrue);
      expect(tester.getSemantics(find.text('Gym')).label, endsWith('\n₹1,200'));
      handle.dispose();
    });

    testWidgets('left unticked, it is not saved', (tester) async {
      await openSetUp(tester);
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      final data = await store.month(april, calendar);
      expect(data.fixed.map((item) => item.name), {'Rent', 'Internet'});
    });

    testWidgets('it can be the only thing added to a month that has begun', (
      tester,
    ) async {
      await openSetUp(tester);
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      unawaited(
        GoRouter.of(tester.element(find.byType(Scaffold).last))
            .push('/new-month'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Already in April'), findsOneWidget);
      expect(find.byType(BillRow), findsOneWidget);
      expect(find.text('Rent'), findsOneWidget);
      expect(find.text('Internet'), findsOneWidget);
      MainButton button() => tester.widget(find.byType(MainButton));
      expect(button().onPressed, isNull);
      await tester.tap(find.text('Gym'));
      await tester.pumpAndSettle();
      expect(button().onPressed, isNotNull);
      expect(find.text('Add 1 bill'), findsOneWidget);
    });

    testWidgets('a bill added from here shows, and the month still starts', (
      tester,
    ) async {
      await openSetUp(tester);
      await reachAndTap(tester, find.text('Add a bill'));
      await tester.enterText(find.byType(TextFormField).first, 'Netflix');
      await tester.enterText(find.byType(TextFormField).at(1), '500');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('New in April'), findsOneWidget);
      expect(inLamp('₹40,500'), findsOneWidget);
      // Its amount can be changed like the others, and it can be left out.
      await reachAndTap(tester, find.text('₹500'));
      await tester.enterText(find.byType(TextFormField), '700');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(inLamp('₹40,300'), findsOneWidget);
      await reachAndTap(tester, find.text('Netflix'));
      expect(inLamp('₹41,000'), findsOneWidget);
      await reachAndTap(tester, find.text('Netflix'));
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      final data = await store.month(april, calendar);
      expect(data.isSetUp, isTrue);
      expect(data.fixed, hasLength(3));
      expect(
        data.fixed.singleWhere((item) => item.name == 'Netflix').planned,
        70000,
      );
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect((await store.month(april, calendar)).fixed, isEmpty);
    });

    testWidgets('going back after adding a bill still asks for the others', (
      tester,
    ) async {
      await openSetUp(tester);
      await reachAndTap(tester, find.text('Add a bill'));
      await tester.enterText(find.byType(TextFormField).first, 'Gym');
      await tester.enterText(find.byType(TextFormField).at(1), '1000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Gym'), findsWidgets);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Set up April'), findsOneWidget);
      expect((await store.month(april, calendar)).fixed, isEmpty);
      // It was not kept for the next time either.
      await tester.tap(find.text('Set up April'));
      await tester.pumpAndSettle();
      expect(find.text('New in April'), findsNothing);
    });

    testWidgets('a month with its own bills begins without copying any', (
      tester,
    ) async {
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Water',
        planned: 30000,
        categoryId: 'builtin-home',
      );
      await fillThree();
      await pumpApp(tester, DatabaseOpened(db, isNew: false));
      unawaited(
        GoRouter.of(tester.element(find.byType(Scaffold).last))
            .push('/new-month'),
      );
      await tester.pumpAndSettle();
      expect(find.text('Add 2 bills'), findsOneWidget);
      await tester.tap(find.text('Turn all off'));
      await tester.pumpAndSettle();
      // It would read "Nothing to add", and still do something.
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      final data = await store.month(april, calendar);
      expect(data.isSetUp, isTrue);
      expect(data.fixed, hasLength(1));
    });

    testWidgets('hidden amounts stay hidden', (tester) async {
      await SettingsStore(db).setHideAmounts(true);
      await openSetUp(tester);
      expect(find.text('Rent'), findsOneWidget);
      expect(find.textContaining('₹'), findsNothing);
    });

    for (final (scale, brightness) in [
      (1.0, Brightness.dark),
      (2.0, Brightness.light),
    ]) {
      testWidgets('is accessible on a small phone at ${scale}x text', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await openSetUp(
          tester,
          textScale: scale,
          brightness: brightness,
          size: const Size(840, 1680),
        );
        await expectAccessible(tester);
        for (final name in ['Internet', 'Gym', 'Add a bill']) {
          await tester.scrollUntilVisible(
            find.text(name),
            120,
            scrollable: find.byType(Scrollable).last,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(const ReadableText()));
        }
        // All of it at once. What is half behind the title counts as too small.
        tester.view.physicalSize = const Size(840, 6000);
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }

    testWidgets('a screen reader hears each bill as one switch', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await openSetUp(tester);
      expect(
        tester.getSemantics(find.text('Rent')),
        matchesSemantics(
          label: 'Rent\n5 Apr',
          hasCheckedState: true,
          isChecked: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });
  });

  testWidgets('long names keep whole words beside long amounts', (
    tester,
  ) async {
    await store.setSalary(300000000, period: march, onlyThisMonth: false);
    await store.addFixed(
      period: march,
      calendar: calendar,
      name: 'Maintenance',
      planned: 123456789,
      categoryId: 'builtin-home',
      dueDay: 7,
    );
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      size: const Size(945, 1680),
    );
    await reachAndTap(tester, find.text('Set up April'));
    await tester.drag(
      find.byType(CustomScrollView).last,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final name = find.text('Maintenance');
    // On one line, with the date and the amount below it.
    expect(tester.getSize(name).height, lessThan(30));
    final field = find.descendant(
      of: find.byType(BillRow),
      matching: find.byType(TextButton),
    );
    expect(
      tester.getTopLeft(field).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(name).dy - 1),
    );
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsOneWidget);
  });

  testWidgets('an overspend can be decided later', (tester) async {
    await fillMarch(spent: 3000000);
    await open(tester);
    await tester.tap(find.text('Start empty'));
    await tester.pumpAndSettle();
    expect(findLeft('₹60,000'), findsOneWidget);
    expect(find.text('₹2,300 too much'), findsOneWidget);
    await tester.tap(find.text('₹2,300 too much'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start April lower'));
    await tester.pumpAndSettle();
    expect(findLeft('₹57,700'), findsOneWidget);
    expect(find.textContaining('too much'), findsNothing);
  });

  testWidgets('late salary is left out, then counted when it arrives', (
    tester,
  ) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    await tester.tap(find.text('Not in yet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('It is late'));
    await tester.pumpAndSettle();
    expect(findLeft('₹0'), findsOneWidget);
    await reachAndTap(tester, find.text('Late, left out'));
    await tester.tap(find.text('Yes, it has arrived'));
    await tester.pumpAndSettle();
    expect(findLeft('₹60,000'), findsOneWidget);
    expect(find.text('Not in yet'), findsNothing);
  });

  testWidgets('extra income is added and shown as income', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    await tester.tap(find.text('Left to spend'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add extra income'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '5000');
    await tester.enterText(find.byType(TextField).last, 'Bonus');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(findLeft('₹65,000'), findsOneWidget);
    expect(find.text('Bonus'), findsOneWidget);
    expect(find.text('+₹5,000'), findsOneWidget);
  });

  testWidgets('the month can start on payday', (tester) async {
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await open(tester);
    await openMore(tester);
    await tester.tap(find.text('Month starts on'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Day 25'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('will run from 1 Apr to 24 May'),
      findsOneWidget,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await openMonth(tester);
    expect(find.text('1 Apr to 24 May'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('25 May to 24 Jun'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('new screens are accessible at ${scale}x text', (tester) async {
      final handle = tester.ensureSemantics();
      await fillMarch();
      await open(tester, textScale: scale);
      // High enough that no line is half beneath the bar.
      tester.view.physicalSize = const Size(1080, 6000);
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('Set up April'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await tester.tap(find.text('Start April'));
      await tester.pumpAndSettle();
      // Let the Undo message go away first.
      await tester.pump(const Duration(seconds: 7));
      await tester.pumpAndSettle();
      await reachAndTap(tester, find.textContaining('left over'));
      await expectAccessible(tester);
      await tester.tap(find.text('Start fresh'));
      await tester.pumpAndSettle();
      await reachAndTap(tester, find.text('Not in yet'));
      expect(find.text('Has your salary arrived?'), findsOneWidget);
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
