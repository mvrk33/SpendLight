import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/festivals.dart';
import 'package:spendlight/domain/layout_prefs.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/suggestions.dart';
import 'package:spendlight/features/month/festivals_section.dart';
import 'package:spendlight/features/occasions/event_row.dart';

import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late GoalStore goals;
  late OccasionStore store;
  late SettingsStore settings;

  setUp(() async {
    db = memoryDatabase();
    ledger = LedgerStore(db);
    goals = GoalStore(db);
    store = OccasionStore(db);
    settings = SettingsStore(db);
    await ledger.setSalary(6000000, period: april, onlyThisMonth: false);
    await ledger.setSalaryState(SalaryState.received, period: april);
  });

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(1080, 3000),
    FakeLanguage? language,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    textScale: textScale,
    size: size,
    language: language,
  );

  Future<void> tapText(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  Future<void> openDates(WidgetTester tester) async {
    await tapText(tester, 'Plan');
    await tapText(tester, 'All dates');
  }

  /// Down a list whose rows are only made when they come into sight.
  Future<Finder> row(WidgetTester tester, String title) async {
    final found = find.ancestor(
      of: find.text(title),
      matching: find.byType(EventRow),
    );
    await tester.scrollUntilVisible(
      found,
      200,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    return found;
  }

  Finder inRow(Finder row, String text) =>
      find.descendant(of: row, matching: find.textContaining(text));

  Future<int> left() async =>
      (await ledger.month(april, calendar)).summary(testToday).left;

  /// One with costs, and what was paid for each.
  Future<String> plan(
    String name,
    Day start,
    List<(String name, int planned, int paid)> costs, {
    int? budget,
    int other = 0,
  }) async {
    final id = await store.add(
      name: name,
      kind: OccasionKind.festival,
      start: start,
      budget: budget,
      costs: [
        for (final (name, planned, _) in costs)
          (name: name, categoryId: 'builtin-gifts', planned: planned),
      ],
    );
    final places = (await store.one(id))!.costs;
    Future<void> pay(int amount, String? costId) => ledger.addEntry(
      amount: amount,
      day: start,
      calendar: calendar,
      categoryId: 'builtin-gifts',
      occasion: (id: id, costId: costId),
    );
    for (final (index, (_, _, paid)) in costs.indexed) {
      if (paid > 0) await pay(paid, places[index].id);
    }
    if (other > 0) await pay(other, null);
    return id;
  }

  Future<String> lastDiwali() => plan('Diwali 2026', Day(2026, 11, 8), [
    ('Clothes', 500000, 540000),
    ('Gifts', 0, 510000),
    ('Lamps', 0, 0),
  ], other: 20000);

  group('all dates', () {
    testWidgets('stand year by year, and only those of the user', (
      tester,
    ) async {
      await open(tester);
      await openDates(tester);
      final diwali = await row(tester, 'Diwali');
      expect(inRow(diwali, '29 Oct'), findsOneWidget);
      expect(inRow(diwali, '200 days'), findsOneWidget);
      expect(inRow(diwali, 'Plan'), findsOneWidget);
      expect(find.text('Onam'), findsNothing);
      // The Moon decides, and nobody has announced it.
      await tapText(tester, '2028');
      final eid = await row(tester, 'Eid al-Fitr');
      expect(inRow(eid, 'around'), findsOneWidget);
      final holi = await row(tester, 'Holi');
      expect(inRow(holi, 'expected'), findsOneWidget);
      // No number of days where only the month is known.
      final krishna = await row(tester, 'Krishna Pushkaralu');
      expect(inRow(krishna, 'July 2028, expected'), findsOneWidget);
      expect(inRow(krishna, 'days'), findsNothing);
    });

    testWidgets('change with whose festivals are chosen', (tester) async {
      await open(tester);
      await openDates(tester);
      await row(tester, 'Christmas');
      await tapText(tester, 'Which festivals');
      await tapText(tester, 'Malayalam');
      await tapText(tester, 'All of India');
      await tapText(tester, 'Save');
      await row(tester, 'Onam');
      expect(find.text('Diwali'), findsNothing);
      expect(await whilePumping(tester, settings.watchFestivalGroups().first), {
        FestivalGroup.malayalam,
      });
    });

    testWidgets('begin with the language of the app', (tester) async {
      await open(tester, language: FakeLanguage()..chosen = 'te');
      await reachAndTap(tester, find.text('ప్లాన్').first);
      await tapText(tester, 'అన్ని తేదీలు');
      await row(tester, 'బతుకమ్మ');
    });

    testWidgets('have what is planned once, also under another name', (
      tester,
    ) async {
      final id = await plan('Deepavali 2027', Day(2027, 10, 29), [
        ('Clothes', 600000, 0),
      ]);
      await store.add(
        name: 'Office party',
        kind: OccasionKind.party,
        start: Day(2027, 5, 3),
      );
      await open(tester);
      await openDates(tester);
      await row(tester, 'Office party');
      final diwali = await row(tester, 'Deepavali 2027');
      expect(inRow(diwali, '₹6,000 planned'), findsOneWidget);
      expect(find.text('Diwali'), findsNothing);
      await tester.tap(diwali);
      await tester.pumpAndSettle();
      expect(find.text('Spent so far'), findsOneWidget);
      expect((await store.all()).map((v) => v.id), contains(id));
    });

    testWidgets('have the days of the user, and not those of the festival', (
      tester,
    ) async {
      for (final (name, start, end) in [
        ('Navratri 2027', Day(2027, 9, 30), null),
        ('Diwali 2027', Day(2027, 10, 29), Day(2027, 11, 2)),
        ('Krishna Pushkaralu 2028', Day(2028, 7, 1), null),
      ]) {
        await store.add(
          name: name,
          kind: OccasionKind.festival,
          start: start,
          end: end,
        );
      }
      await open(tester);
      await openDates(tester);
      final navratri = await row(tester, 'Navratri 2027');
      expect(inRow(navratri, '30 Sep'), findsOneWidget);
      expect(inRow(navratri, '8 Oct'), findsNothing);
      final diwali = await row(tester, 'Diwali 2027');
      expect(inRow(diwali, '29 Oct \u2013 2 Nov'), findsOneWidget);
      // Nobody knows the day yet, so none is said.
      await tapText(tester, '2028');
      final krishna = await row(tester, 'Krishna Pushkaralu 2028');
      expect(inRow(krishna, 'July 2028, expected'), findsOneWidget);
    });

    testWidgets('plan a new one on its day, without any amount', (
      tester,
    ) async {
      await open(tester);
      await openDates(tester);
      await tester.tap(await row(tester, 'Diwali'));
      await tester.pumpAndSettle();
      expect(find.text('Diwali 2027'), findsOneWidget);
      expect(
        find.text('The day comes from the checked list of festivals.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextFormField).first, 'With family');
      await tapText(tester, 'Save');
      final made = (await store.all()).single;
      expect(made.row.startDay, Day(2027, 10, 29));
      expect(made.row.kind, OccasionKind.festival);
      expect(made.row.budget, isNull);
      expect(made.costs, isNotEmpty);
      expect(made.sum.planned, 0);
      // It is still Diwali in the list.
      expect(await settings.festivalLinks(), {made.id: 'diwali'});
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Diwali'), findsNothing);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('can be read and pressed at $scale', (tester) async {
        final handle = tester.ensureSemantics();
        await lastDiwali();
        await open(
          tester,
          textScale: scale,
          size: const Size(320 * 2.625, 640 * 2.625),
        );
        await openDates(tester);
        await expectAccessible(tester);
        await tester.tap(await row(tester, 'Diwali'));
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('the same again', () {
    testWidgets('is planned with one tap, as it was really paid', (
      tester,
    ) async {
      await lastDiwali();
      await open(tester);
      await openDates(tester);
      final diwali = await row(tester, 'Diwali');
      expect(inRow(diwali, '₹10,700 last time'), findsOneWidget);
      await tester.tap(diwali);
      await tester.pumpAndSettle();
      expect(find.text('₹5,700 more than planned'), findsOneWidget);
      await tapText(tester, 'Plan with ₹10,700');
      final made = (await store.all()).firstWhere(
        (view) => view.name == 'Diwali 2027',
      );
      expect(made.row.startDay, Day(2027, 10, 29));
      expect(made.row.budget, 1070000);
      expect(
        {for (final cost in made.costs) cost.name: cost.row.planned},
        {
          'Clothes': 540000,
          'Gifts': 510000,
          'Lamps': 0,
          'Other expenses': 20000,
        },
      );
      expect(await left(), 6000000);
    });

    testWidgets('can be changed line by line, and as a whole', (tester) async {
      await lastDiwali();
      await open(tester);
      await openDates(tester);
      await tester.tap(await row(tester, 'Diwali'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Gifts').first);
      await tester.pumpAndSettle();
      expect(find.text('Plan with ₹5,600'), findsOneWidget);
      await tapText(tester, 'Clothes');
      await tester.enterText(find.byType(TextFormField), '4000');
      await tapText(tester, 'Save');
      expect(find.text('Plan with ₹4,200'), findsOneWidget);
      await tapText(tester, 'Budget');
      await tester.enterText(find.byType(TextFormField), '5000');
      await tapText(tester, 'Save');
      await tapText(tester, 'Plan with ₹5,000');
      final made = (await store.all()).firstWhere(
        (view) => view.name == 'Diwali 2027',
      );
      expect((made.row.budget, made.sum.planned), (500000, 420000));
      expect(made.costs.map((c) => c.name), isNot(contains('Gifts')));
    });

    testWidgets('is not planned twice', (tester) async {
      final last = await lastDiwali();
      await store.setDone(last, isDone: true);
      final next = await plan('Deepavali 2027', Day(2027, 10, 29), []);
      await open(tester);
      final context = tester.element(find.byType(Scaffold).first);
      GoRouter.of(context).push('/occasions/item/$last').ignore();
      await tester.pumpAndSettle();
      await tapText(tester, 'Plan the next one');
      expect(find.text('Deepavali 2027'), findsWidgets);
      expect(find.text('Plan the same again?'), findsOneWidget);
      expect((await store.all()).map((v) => v.id), {last, next});
    });

    testWidgets('says when only the old day is known', (tester) async {
      final last = await plan('Thrissur Pooram 2026', Day(2026, 4, 26), [
        ('Feast', 0, 400000),
      ]);
      await store.setDone(last, isDone: true);
      await open(tester);
      final context = tester.element(find.byType(Scaffold).first);
      GoRouter.of(context).push('/occasions/item/$last').ignore();
      await tester.pumpAndSettle();
      await tapText(tester, 'Plan the next one');
      expect(find.text('Plan with ₹4,000'), findsOneWidget);
      expect(find.textContaining('check the date'), findsOneWidget);
    });

    testWidgets('can start empty, and is offered there again', (tester) async {
      await lastDiwali();
      await open(tester);
      await openDates(tester);
      await tester.tap(await row(tester, 'Diwali'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Start empty');
      Future<OccasionView> now() async =>
          (await store.all()).firstWhere((view) => view.name == 'Diwali 2027');
      expect((await now()).costs, isEmpty);
      expect((await now()).row.budget, isNull);

      await tapText(tester, 'Plan the same');
      await tapText(tester, 'Plan with ₹10,700');
      expect((await now()).row.budget, 1070000);
      expect((await now()).costs, hasLength(4));
      await tapText(tester, 'Undo');
      expect((await now()).row.budget, isNull);
      expect((await now()).costs, isEmpty);
    });

    testWidgets('never writes over an amount that is there', (tester) async {
      await lastDiwali();
      final id = await plan('Diwali 2027', Day(2027, 10, 29), [
        ('Gifts', 0, 0),
      ]);
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Diwali 2027');
      expect(find.text('Plan the same again?'), findsOneWidget);
      final gifts = (await store.one(id))!.costs.single;
      await store.updateCost(gifts.id, (
        name: 'Gifts',
        categoryId: null,
        planned: 100,
      ));
      await tester.pumpAndSettle();
      expect(find.text('Plan the same again?'), findsNothing);
    });

    testWidgets('is no offer when there was no last time', (tester) async {
      await plan('Diwali 2027', Day(2027, 10, 29), []);
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Diwali 2027');
      expect(find.text('Plan the same again?'), findsNothing);
      expect(find.textContaining('last time'), findsNothing);
    });
  });

  group('another day', () {
    testWidgets('is offered and moves only after a tap', (tester) async {
      final id = await plan('Diwali 2027', Day(2027, 11, 8), []);
      await store.addGoal(
        id,
        () => goals.add(
          name: 'Diwali',
          type: GoalType.want,
          target: 100000,
          date: Day(2027, 10, 31),
        ),
      );
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Diwali 2027');
      expect((await store.one(id))!.row.startDay, Day(2027, 11, 8));
      Future<Day?> ready() async => (await goals.all(april)).single.goal.date;
      await tapText(tester, 'Move it');
      expect((await store.one(id))!.row.startDay, Day(2027, 10, 29));
      expect(await ready(), Day(2027, 9, 30));
      expect(find.text('Move it'), findsNothing);
      await tapText(tester, 'Undo');
      expect((await store.one(id))!.row.startDay, Day(2027, 11, 8));
      expect(await ready(), Day(2027, 10, 31));

      await tapText(tester, 'Keep my date');
      expect(find.text('Move it'), findsNothing);
      expect((await store.one(id))!.row.startDay, Day(2027, 11, 8));
    });

    testWidgets('is not offered with these suggestions off', (tester) async {
      await plan('Diwali 2027', Day(2027, 11, 8), []);
      await lastDiwali();
      await settings.changeSuggestions(
        testToday,
        (now) => now.turned(SuggestionKind.festivals, on: false),
      );
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Diwali 2027');
      expect(find.text('Move it'), findsNothing);
      expect(find.text('Plan the same again?'), findsNothing);
    });
  });

  group('saving early', () {
    testWidgets('takes a part of the budget each month until the one before', (
      tester,
    ) async {
      await open(tester);
      await openDates(tester);
      await tester.tap(await row(tester, 'Godavari Pushkaralu'));
      await tester.pumpAndSettle();
      expect(find.text('Godavari Pushkaralu 2027'), findsOneWidget);
      await tapText(tester, 'Save');
      // No amount is made up.
      expect(find.text('Choose a budget first'), findsOneWidget);
      expect(find.textContaining('Set aside ₹'), findsNothing);
      await tapText(tester, 'Choose a budget');
      await tester.enterText(find.byType(TextFormField).last, '12,000');
      await tapText(tester, 'Save');
      // April and May.
      expect(find.text('₹6,000 a month until May'), findsOneWidget);
      expect(await goals.all(april), isEmpty);
      expect(await left(), 6000000);

      await tapText(tester, 'Set aside ₹6,000 for April');
      final view = (await store.all()).single;
      final goal = (await goals.all(april)).single;
      expect(view.goalId, goal.goal.id);
      expect(
        (goal.goal.target, goal.goal.date, goal.balance),
        (1200000, Day(2027, 5, 31), 600000),
      );
      expect(await left(), 5400000);
      expect(find.textContaining('This is done for April.'), findsOneWidget);
      expect(find.text('Set aside ₹6,000 for April'), findsNothing);
      await tapText(tester, 'Undo');
      expect(await goals.all(april), isEmpty);
      expect((await store.all()).single.goalId, isNull);
      expect(await left(), 6000000);
    });

    Future<void> openSaving(WidgetTester tester, String id) async {
      await open(tester);
      final context = tester.element(find.byType(Scaffold).first);
      GoRouter.of(context).push('/occasions/item/$id/save').ignore();
      await tester.pumpAndSettle();
    }

    Future<String> saving({
      required Day start,
      required int budget,
      required int target,
      Day? date,
      int opening = 0,
    }) async {
      final id = await plan('Diwali ${start.year}', start, [], budget: budget);
      await store.addGoal(
        id,
        () => goals.add(
          name: 'Rainy day',
          type: GoalType.want,
          target: target,
          date: date,
          opening: opening,
        ),
      );
      return id;
    }

    testWidgets('works with a goal that has no date, or an old one', (
      tester,
    ) async {
      for (final date in [null, Day(2027, 2, 1)]) {
        final id = await saving(
          start: Day(2027, 10, 29),
          budget: 1200000,
          target: 1200000,
          date: date,
        );
        await openSaving(tester, id);
        expect(find.text('₹2,000 a month until September'), findsOneWidget);
        expect(find.text('Saved so far'), findsOneWidget);
        expect(find.text('Set aside ₹2,000 for April'), findsOneWidget);
      }
    });

    testWidgets('follows a budget that was raised, and offers it to the goal', (
      tester,
    ) async {
      final id = await saving(
        start: Day(2027, 10, 29),
        budget: 3000000,
        target: 1200000,
        date: Day(2027, 9, 30),
        opening: 600000,
      );
      await openSaving(tester, id);
      expect(find.textContaining('of ₹30,000 budget'), findsOneWidget);
      expect(find.text('₹4,000 a month until September'), findsOneWidget);
      expect(find.text('The goal is still for ₹12,000'), findsOneWidget);
      Future<int> target() async => (await goals.all(april)).single.goal.target;
      expect(await target(), 1200000);
      await tapText(tester, 'Make it ₹30,000');
      expect(await target(), 3000000);
      expect(find.textContaining('The goal is still for'), findsNothing);
      await tapText(tester, 'Undo');
      expect(await target(), 1200000);
    });

    testWidgets('takes only what the event needs from a goal for more', (
      tester,
    ) async {
      final id = await saving(
        start: Day(2027, 10, 29),
        budget: 600000,
        target: 10000000,
        date: Day(2028, 3, 31),
      );
      await openSaving(tester, id);
      expect(find.textContaining('of ₹6,000 budget'), findsOneWidget);
      expect(find.text('₹1,000 a month until September'), findsOneWidget);
      expect(find.textContaining('The goal is still for'), findsNothing);
      await tapText(tester, 'Set aside ₹1,000 for April');
      expect(find.textContaining('This is done for April.'), findsOneWidget);
      expect(await left(), 5900000);
    });

    testWidgets('names the year when it is another one', (tester) async {
      final id = await plan('Our trip', Day(2031, 5, 20), [], budget: 4900000);
      await openSaving(tester, id);
      expect(find.text('₹1,000 a month until Apr 2031'), findsOneWidget);
      expect(find.text('Set aside ₹1,000 for April'), findsOneWidget);
    });

    testWidgets('can be read in large words, with the offer', (tester) async {
      final handle = tester.ensureSemantics();
      final id = await saving(
        start: Day(2027, 10, 29),
        budget: 3000000,
        target: 1200000,
      );
      await open(
        tester,
        textScale: 2,
        size: const Size(320 * 2.625, 640 * 2.625),
      );
      final context = tester.element(find.byType(Scaffold).first);
      GoRouter.of(context).push('/occasions/item/$id/save').ignore();
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      handle.dispose();
    });

    testWidgets('leads to a goal that is there as well', (tester) async {
      await goals.add(name: 'Rainy day', type: GoalType.want, target: 100000);
      final id = await plan('Diwali 2027', Day(2027, 10, 29), [], budget: 100);
      await open(tester);
      await tapText(tester, 'Plan');
      await tapText(tester, 'Diwali 2027');
      await tapText(tester, 'Save up for it');
      await tapText(tester, 'Use a goal you have');
      await tapText(tester, 'Rainy day');
      expect((await store.one(id))!.goalId, isNotNull);
    });
  });

  group('the Month screen', () {
    final section = find.byType(FestivalsSection);
    Finder inSection(String text) =>
        find.descendant(of: section, matching: find.textContaining(text));

    testWidgets('shows nothing to those who never planned any', (tester) async {
      await open(tester);
      expect(find.text('Festivals this month'), findsNothing);
    });

    testWidgets('says "kept aside" only of money in a goal', (tester) async {
      final id = await plan('Rama Navami 2027', Day(2027, 4, 15), [
        ('Sweets', 150000, 0),
      ]);
      await open(tester);
      expect(inSection('Rama Navami 2027'), findsOneWidget);
      expect(inSection('₹1,500'), findsOneWidget);
      expect(inSection('kept aside'), findsNothing);
      expect(find.text('The festivals are kept aside already'), findsNothing);
      expect(await left(), 6000000);

      await tapText(tester, 'Keep aside');
      await tapText(tester, 'Keep ₹1,500 aside');
      expect(inSection('kept aside'), findsOneWidget);
      expect(find.text('The festivals are kept aside already'), findsOneWidget);
      expect(find.text('Keep aside'), findsNothing);
      expect(await left(), 5850000);
      final view = (await store.one(id))!;
      expect((await goals.all(april)).single.goal.id, view.goalId);
      await tapText(tester, 'Undo');
      expect(await left(), 6000000);
      expect(inSection('kept aside'), findsNothing);
    });

    testWidgets('counts the money of a goal for one festival only', (
      tester,
    ) async {
      final goal = await goals.add(
        name: 'Festivals',
        type: GoalType.want,
        target: 1000000,
        opening: 150000,
      );
      for (final (name, day) in [('Rama Navami', 15), ('Vaisakhi', 14)]) {
        final id = await plan(name, Day(2027, 4, day), [('Sweets', 150000, 0)]);
        await store.setGoal(id, goal);
      }
      await open(tester);
      expect(inSection('kept aside'), findsOneWidget);
      expect(find.text('The festivals are kept aside already'), findsNothing);

      // The second one is kept as well, and then nobody asks again.
      await tapText(tester, 'Keep aside');
      await tapText(tester, 'Keep ₹1,500 aside');
      expect(inSection('kept aside'), findsNWidgets(2));
      expect(find.text('Keep aside'), findsNothing);
      expect(find.text('The festivals are kept aside already'), findsOneWidget);
      expect(await left(), 5850000);
    });

    testWidgets('says that all is kept only when it is', (tester) async {
      await plan('Vaisakhi 2027', Day(2027, 4, 14), [], budget: 900000);
      final id = await plan(
        'Rama Navami 2027',
        Day(2027, 4, 15),
        [],
        budget: 2000000,
      );
      await store.addGoal(
        id,
        () => goals.add(
          name: 'Rama Navami',
          type: GoalType.want,
          target: 2000000,
          opening: 10000,
        ),
      );
      await open(tester);
      expect(inSection('kept aside'), findsOneWidget);
      expect(find.text('The festivals are kept aside already'), findsNothing);
    });

    testWidgets('asks "like last time?" for what was paid before', (
      tester,
    ) async {
      await plan('Vaisakhi 2026', Day(2026, 4, 14), [('Feast', 0, 300000)]);
      await open(tester);
      expect(inSection('like last time?'), findsOneWidget);
      await tapText(tester, 'Vaisakhi');
      expect(find.text('Plan with ₹3,000'), findsOneWidget);
    });

    testWidgets('leaves it out when the user hides it', (tester) async {
      await plan('Rama Navami 2027', Day(2027, 4, 15), []);
      await settings.changeMonthLayout(
        (now) => now.showing(MonthSection.festivals, isShown: false),
      );
      await open(tester);
      expect(section, findsNothing);
    });

    testWidgets('shows those of the month that is looked at', (tester) async {
      await plan('Bakrid 2027', Day(2027, 5, 17), []);
      await open(tester);
      expect(inSection('Bakrid'), findsNothing);
      await tester.tap(find.byTooltip('Next month'));
      await tester.pumpAndSettle();
      expect(find.text('Festivals in May'), findsOneWidget);
      expect(inSection('Bakrid 2027'), findsOneWidget);
    });
  });
}
