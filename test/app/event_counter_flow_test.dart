import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/bill_rhythm.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/event_link.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/bills/bill_sheet.dart';
import 'package:spendlight/features/entry/category_grid.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/loans/loan_screen.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/features/occasions/occasion_screen.dart';
import 'package:spendlight/features/occasions/occasion_sheet.dart';
import 'package:spendlight/features/plan/goal_screen.dart';
import 'package:spendlight/features/plan/goal_sheet.dart';
import 'package:spendlight/features/settings/event_counter_screen.dart';
import 'package:spendlight/features/setup/setup_screen.dart';
import 'package:spendlight/state/event_counter.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/keypad.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

const goa = {
  'what': 'occasion',
  'name': 'Goa with friends',
  'day': '2027-05-20',
  'kind': 'trip',
  'eventId': 'event-1',
};

void main() {
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;
  late OccasionStore occasions;
  late GoalStore goals;
  late FakeEventCounter app;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    occasions = OccasionStore(db);
    goals = GoalStore(db);
    app = FakeEventCounter();
    // These type amounts. The one line has its own tests.
    await numberKeys(db);
  });

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    MemoryKeyVault? vault,
    bool isSetUp = true,
    DateTime Function()? clock,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    eventCounter: app,
    textScale: textScale,
    vault: vault,
    isSetUp: isSetUp,
    clock: clock,
  );

  Future<void> ask(WidgetTester tester, Map<String, String> wish) async {
    app.ask(wish);
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<MemoryKeyVault> locked() async {
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    return vault;
  }

  Future<String> rent({int dueDay = 20}) async {
    await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 1200000,
      categoryId: 'builtin-home',
      dueDay: dueDay,
    );
    return (await store.month(april, calendar)).fixed.single.seriesId;
  }

  Future<String> phone() => goals.add(
    name: 'New phone',
    type: GoalType.want,
    target: 3000000,
    date: Day(2027, 6, 1),
  );

  String? textIn(WidgetTester tester, String label) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.ancestor(
            of: find.text(label),
            matching: find.byType(TextFormField),
          ),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;

  /// As Android tells it: the first row of each.
  List<Object?> datesOf(FakeEventCounter app) {
    final seen = <Object?>{};
    return [
      for (final date in app.file!['dates']! as List)
        if (seen.add((date as Map)['id'])) date,
    ];
  }

  group('a wish', () {
    // Asked before, and it was a no.
    setUp(() => settings.setLinkSharing(const LinkSharing()));

    testWidgets('waits for the PIN, and then fills in an occasion', (
      tester,
    ) async {
      app.ask(goa, now: false);
      await open(tester, vault: await locked());
      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.byType(OccasionSheet), findsNothing);
      await typePin(tester, '135790');
      expect(find.byType(OccasionSheet), findsOneWidget);
      expect(textIn(tester, 'Name'), 'Goa with friends');
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Trip'))
            .selected,
        isTrue,
      );
      expect(find.textContaining('20 May'), findsWidgets);
      // Nothing is saved by asking.
      expect(await occasions.all(), isEmpty);
      expect(await settings.eventLinks(), isEmpty);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final saved = (await occasions.all()).single;
      expect(saved.name, 'Goa with friends');
      expect(saved.row.kind, OccasionKind.trip);
      expect(saved.row.startDay, Day(2027, 5, 20));
      expect(await settings.eventLinks(), {'event-1': saved.id});
      expect(find.byType(OccasionScreen), findsOneWidget);
      // Asking again shows it, and not a second time over itself.
      await ask(tester, goa);
      expect(find.byType(OccasionSheet), findsNothing);
      await back(tester);
      expect(find.byType(MonthScreen), findsOneWidget);
      await ask(tester, goa);
      expect(find.byType(OccasionScreen), findsOneWidget);
    });

    testWidgets('a gift is saved for its milestone, shown, and found again', (
      tester,
    ) async {
      const gift = {
        'what': 'goal',
        'name': 'Gift: 1000 days',
        'day': '2027-09-20',
        'eventId': 'event-1#milestone:1000 days',
      };
      await open(tester);
      await ask(tester, gift);
      expect(find.byType(GoalSheet), findsOneWidget);
      expect(textIn(tester, 'Name'), 'Gift: 1000 days');
      await tester.enterText(find.byType(TextFormField).at(1), '3,000');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final saved = (await goals.all(april)).single.goal;
      expect(await settings.eventGoals(), {gift['eventId']: saved.id});
      // Where it went, and the way back.
      expect(find.byType(GoalScreen), findsOneWidget);
      expect(find.text('Gift: 1000 days is planned'), findsOneWidget);
      expect(find.text('To Event Counter'), findsOneWidget);
      await back(tester);
      // What it needs this month is on the first page.
      expect(find.text('To put aside this month'), findsOneWidget);
      expect(find.text('Needed by 20 Sept'), findsOneWidget);
      // Asked again, it opens and no second one is made.
      await ask(tester, gift);
      expect(find.byType(GoalSheet), findsNothing);
      expect(find.byType(GoalScreen), findsOneWidget);
    });

    testWidgets('the page for what is shared is asked for', (tester) async {
      await open(tester);
      await ask(tester, const {'what': 'open', 'id': 'sharing'});
      expect(find.byType(EventCounterScreen), findsOneWidget);
    });

    testWidgets('spending for an event counts in its budget', (tester) async {
      await open(tester);
      await ask(tester, goa);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final trip = (await occasions.all()).single;
      await ask(tester, const {
        'what': 'expense',
        'name': 'Goa with friends',
        'eventId': 'event-1',
      });
      expect(
        tester.widget<EntrySheet>(find.byType(EntrySheet)).occasion.id,
        trip.id,
      );
    });

    testWidgets('outlives the page of the phone that unlocks, not more', (
      tester,
    ) async {
      var now = DateTime(2027, 4, 12, 9);
      await open(tester, vault: await locked(), clock: () => now);
      Future<void> comeBackAfter(Duration time) async {
        leaveApp(tester);
        await tester.pump();
        now = now.add(time);
        returnToApp(tester);
        await tester.pumpAndSettle();
        await typePin(tester, '135790');
      }

      await ask(tester, goa);
      await comeBackAfter(const Duration(seconds: 40));
      expect(find.byType(OccasionSheet), findsOneWidget);
      await back(tester);
      leaveApp(tester);
      await tester.pump();
      returnToApp(tester);
      await ask(tester, goa);
      await comeBackAfter(const Duration(seconds: 60));
      expect(find.byType(OccasionSheet), findsNothing);
    });

    testWidgets('a form comes back filled in after a lock', (tester) async {
      await open(tester, vault: await locked());
      await ask(tester, goa);
      await typePin(tester, '135790');
      leaveApp(tester);
      await tester.pump();
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect(find.byType(OccasionSheet), findsNothing);
      await typePin(tester, '135790');
      expect(textIn(tester, 'Name'), 'Goa with friends');
    });

    testWidgets('of an occasion that was deleted makes a new one', (
      tester,
    ) async {
      final id = await settings.linkEvent(
        'event-1',
        () => occasions.add(
          name: 'Goa',
          kind: OccasionKind.trip,
          start: Day(2027, 5, 20),
        ),
      );
      await occasions.delete(id);
      await open(tester);
      await ask(tester, goa);
      expect(find.byType(OccasionSheet), findsOneWidget);
    });

    testWidgets('names the festival, and keeps a kind it cannot show', (
      tester,
    ) async {
      await open(tester);
      await ask(tester, {...goa, 'name': 'Diwali 2027', 'kind': 'festival'});
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Diwali'))
            .selected,
        isTrue,
      );
      await back(tester);
      await ask(tester, {...goa, 'name': 'Village fair', 'kind': 'festival'});
      expect(
        tester
            .widgetList<ChoiceChip>(find.byType(ChoiceChip))
            .any((c) => c.selected),
        isFalse,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect((await occasions.all()).single.row.kind, OccasionKind.festival);
    });

    testWidgets('fills in a goal, without an amount', (tester) async {
      await open(tester);
      await ask(tester, {
        'what': 'goal',
        'name': 'Gift for Anu',
        'day': '2027-08-20',
      });
      expect(find.byType(GoalSheet), findsOneWidget);
      expect(textIn(tester, 'Name'), 'Gift for Anu');
      expect(find.textContaining('20 Aug'), findsWidgets);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      // The amount is for the user to say.
      expect(find.byType(GoalSheet), findsOneWidget);
      expect(await goals.all(april), isEmpty);
    });

    testWidgets('lies above an expense that is half typed, which stays', (
      tester,
    ) async {
      final vault = await locked();
      await open(tester, vault: vault);
      await typePin(tester, '135790');
      await tester.tap(find.byTooltip('Add expense'));
      await tester.pumpAndSettle();
      Future<void> type(String key) async {
        await tester.tap(
          find
              .descendant(of: find.byType(Keypad), matching: find.text(key))
              .hitTestable(),
        );
        await tester.pumpAndSettle();
      }

      await type('7');
      await ask(tester, {'what': 'expense', 'name': 'Birthday of Anu'});
      await type('4');
      await type('5');
      expect(find.byType(EntrySheet, skipOffstage: false), findsNWidgets(2));
      expect(find.text('Birthday of Anu'), findsWidgets);
      // The same wish again adds no third one.
      await ask(tester, {'what': 'expense', 'name': 'Birthday of Anu'});
      expect(find.byType(EntrySheet, skipOffstage: false), findsNWidgets(2));

      // Both survive a lock, each with its own.
      leaveApp(tester);
      await tester.pump();
      returnToApp(tester);
      await tester.pumpAndSettle();
      await typePin(tester, '135790');
      expect(find.text('Birthday of Anu'), findsWidgets);
      expect(find.textContaining('₹45'), findsWidgets);
      await back(tester);
      expect(find.byType(EntrySheet), findsOneWidget);
      expect(find.text('Birthday of Anu'), findsNothing);
      expect(find.textContaining('₹7'), findsWidgets);
    });

    testWidgets('of an expense is saved only with the button', (tester) async {
      await saveWithOneTap(db);
      await open(tester);
      await ask(tester, {'what': 'expense', 'name': 'Cake'});
      await tester.tap(
        find.descendant(of: find.byType(Keypad), matching: find.text('9')),
      );
      await tester.pumpAndSettle();
      Future<int> entries() async =>
          (await store.month(april, calendar)).entries.length;
      final choice = find.descendant(
        of: find.byType(CategoryGrid),
        matching: find.text('Gifts'),
      );
      await tester.ensureVisible(choice);
      await tester.pumpAndSettle();
      await tester.tap(choice);
      await tester.pumpAndSettle();
      expect(find.byType(EntrySheet), findsOneWidget);
      expect(await entries(), 0);
      await saveAs(tester, 'Gifts');
      expect(find.byType(EntrySheet), findsNothing);
      expect(await entries(), 1);
    });

    testWidgets('opens what was shared, and nothing that is not there', (
      tester,
    ) async {
      final bill = await rent();
      final goal = await phone();
      final loan = await LoanStore(db).add(
        name: 'Car loan',
        figure: 10000000,
        asOf: Day(2027, 4, 1),
        rate: 900,
        payment: 1000000,
      );
      final trip = await occasions.add(
        name: 'Goa',
        kind: OccasionKind.trip,
        start: Day(2027, 5, 20),
      );
      // Paid for this year, so there is no payment to open but the next.
      await store.addFixed(
        period: april,
        calendar: calendar,
        name: 'Insurance',
        planned: 900000,
        categoryId: 'builtin-home',
        rhythm: BillRhythm(BillRepeat.month, 12, Day(2027, 4, 15)),
      );
      final yearly = (await store.month(
        april,
        calendar,
      )).fixed.firstWhere((item) => item.name == 'Insurance');
      await store.markPaid(yearly.id);
      await open(tester);
      // Whichever month was looked at last.
      ProviderScope.containerOf(tester.element(find.byType(MonthScreen)))
          .read(monthOffsetProvider.notifier)
          .show(-3);
      await tester.pumpAndSettle();
      for (final (id, page) in [
        ('bill:$bill', BillSheet),
        ('bill:${yearly.seriesId}', BillSheet),
        ('goal:$goal', GoalScreen),
        ('loan:$loan', LoanScreen),
        ('occasion:$trip', OccasionScreen),
      ]) {
        await ask(tester, {'what': 'open', 'id': id});
        expect(find.byType(page), findsOneWidget, reason: id);
        if (id == 'bill:${yearly.seriesId}') {
          expect(find.textContaining('15 Apr 2028'), findsWidgets);
        }
        await back(tester);
        expect(find.byType(MonthScreen), findsOneWidget);
      }
      for (final id in [
        'bill:x',
        'goal:$loan',
        'loan:x',
        'occasion:',
        '/erase',
      ]) {
        await ask(tester, {'what': 'open', 'id': id});
        expect(find.byType(MonthScreen), findsOneWidget, reason: id);
      }
    });

    testWidgets('opens after the first questions', (tester) async {
      app.ask(goa, now: false);
      await open(tester, isSetUp: false);
      expect(find.byType(SetupScreen), findsOneWidget);
      expect(find.byType(OccasionSheet, skipOffstage: false), findsNothing);
      for (final button in [
        'Start without an account',
        'Skip',
        'Skip',
        'Not now',
      ]) {
        await reachAndTap(tester, find.text(button));
        await tester.pumpAndSettle();
      }
      expect(find.byType(OccasionSheet), findsOneWidget);
    });
  });

  group('the first wish', () {
    testWidgets('asks once what Event Counter may see', (tester) async {
      await open(tester);
      await ask(tester, goa);
      expect(find.text('Show this in Event Counter?'), findsOneWidget);
      expect(find.byType(OccasionSheet), findsNothing);
      await tester.tap(find.text('Yes, with amounts'));
      await tester.pumpAndSettle();
      expect(find.byType(OccasionSheet), findsOneWidget);
      expect(await settings.hasLinkAnswer(), isTrue);
      expect(app.file!['amounts'], isTrue);
      await back(tester);
      await ask(tester, goa);
      expect(find.text('Show this in Event Counter?'), findsNothing);
      expect(find.byType(OccasionSheet), findsOneWidget);
    });

    testWidgets('a no is kept, tapping it away is not', (tester) async {
      await open(tester);
      await ask(tester, goa);
      await back(tester);
      expect(find.byType(OccasionSheet), findsOneWidget);
      expect(await settings.hasLinkAnswer(), isFalse);
      await back(tester);
      await ask(tester, goa);
      await tester.tap(find.text('Do not show'));
      await tester.pumpAndSettle();
      expect(await settings.hasLinkAnswer(), isTrue);
      expect(app.file, isNull);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('its question is accessible at $scale', (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, textScale: scale);
        await ask(tester, goa);
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('sharing', () {
    Future<void> openPage(WidgetTester tester) async {
      await openMore(tester);
      await reachAndTap(tester, find.text('Event Counter'));
      expect(find.byType(EventCounterScreen), findsOneWidget);
    }

    testWidgets('gives nothing away until it is switched on', (tester) async {
      final bill = await rent();
      final goal = await phone();
      final trip = await settings.linkEvent(
        'event-1',
        () => occasions.add(
          name: 'Goa trip',
          kind: OccasionKind.trip,
          start: Day(2027, 5, 20),
          budget: 5000000,
        ),
      );
      // One that belongs to no event is nobody's business.
      await occasions.add(
        name: 'Secret party',
        kind: OccasionKind.party,
        start: Day(2027, 5, 1),
      );
      await store.addEntry(
        amount: 1800000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-fun',
        occasion: (id: trip, costId: null),
      );
      await open(tester);
      expect(app.file, isNull);
      expect(app.shared, 0);
      await openPage(tester);
      // Said before the switch is touched.
      expect(find.textContaining('without the PIN'), findsOneWidget);
      expect(find.text('With amounts'), findsNothing);
      expect(app.shared, 0);

      await tester.tap(find.text('Share dates'));
      await tester.pumpAndSettle();
      // It goes on with these while the app is not opened.
      expect(
        [
          for (final date in app.file!['dates']! as List)
            if ((date as Map)['id'] == 'bill:$bill') date['day'],
        ],
        ['2027-04-20', '2027-05-20', '2027-06-20'],
      );
      expect(
        {...?app.file, 'dates': datesOf(app)},
        {
          'version': 1,
          'amounts': false,
          'dates': [
            {
              'id': 'bill:$bill',
              'kind': 'bill',
              'name': 'Rent',
              'day': '2027-04-20',
            },
            {
              'id': 'goal:$goal',
              'kind': 'goal',
              'name': 'New phone',
              'day': '2027-06-01',
            },
          ],
          'budgets': [
            {'id': 'occasion:$trip', 'eventId': 'event-1', 'name': 'Goa trip'},
          ],
          'goals': isEmpty,
        },
      );
      expect(jsonEncode(app.file), isNot(contains('₹')));

      await tester.tap(find.text('With amounts'));
      await tester.pumpAndSettle();
      expect((datesOf(app).first! as Map)['amount'], '₹12,000');
      expect((datesOf(app).last! as Map)['amount'], '₹30,000');
      expect((app.file!['budgets']! as List).single, {
        'id': 'occasion:$trip',
        'eventId': 'event-1',
        'name': 'Goa trip',
        'planned': '₹50,000',
        'spent': '₹18,000',
        'part': 0.36,
      });

      // Hidden in the app means hidden there.
      await settings.setHideAmounts(true);
      await tester.pumpAndSettle();
      expect(app.file!['amounts'], isFalse);
      expect(jsonEncode(app.file), isNot(contains('amount"')));
      expect(find.textContaining('Event Counter sees none'), findsOneWidget);
      await settings.setHideAmounts(false);
      await tester.pumpAndSettle();
      expect(app.file!['amounts'], isTrue);

      await tester.tap(find.text('Share dates'));
      await tester.pumpAndSettle();
      expect(app.file, isNull);
      // The next yes does not bring the amounts back with it.
      await tester.tap(find.text('Share dates'));
      await tester.pumpAndSettle();
      expect(app.file!['amounts'], isFalse);
    });

    testWidgets('follows every change, and nothing else', (tester) async {
      final goal = await phone();
      final trip = await settings.linkEvent(
        'event-1',
        () => occasions.add(
          name: 'Goa',
          kind: OccasionKind.trip,
          start: Day(2027, 5, 20),
        ),
      );
      await settings.setLinkSharing(
        const LinkSharing(dates: true, amounts: true),
      );
      await open(tester);
      Map<String, Object?> budget() =>
          (app.file!['budgets']! as List).single as Map<String, Object?>;
      expect(datesOf(app), hasLength(1));
      expect(budget().containsKey('planned'), isFalse);
      expect(budget().containsKey('part'), isFalse);
      final before = app.shared;
      await settings.setInsightTables(true);
      await tester.pumpAndSettle();
      expect(app.shared, before);

      final loan = await LoanStore(db).add(
        name: 'Car loan',
        figure: 10000000,
        asOf: Day(2027, 4, 1),
        rate: 0,
        payment: 1000000,
      );
      await rent();
      await store.addEntry(
        amount: 1800000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-fun',
        occasion: (id: trip, costId: null),
      );
      await tester.pumpAndSettle();
      expect(
        [for (final date in datesOf(app)) (date! as Map)['kind']],
        ['bill', 'goal', 'loan'],
      );
      expect((datesOf(app).last! as Map)['id'], 'loan:$loan');
      expect((datesOf(app).last! as Map).containsKey('amount'), isFalse);
      expect(budget()['spent'], '₹18,000');

      await settings.setCurrency('USD');
      await goals.setState(goal, GoalState.done);
      await tester.pumpAndSettle();
      expect(budget()['spent'], startsWith(r'$'));
      expect(datesOf(app), hasLength(2));

      // A day later than the rent, which comes again a month after.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MonthScreen)),
      );
      (container.read(todayProvider.notifier) as FixedToday).day = Day(
        2027,
        4,
        21,
      );
      await tester.pumpAndSettle();
      expect((datesOf(app).first! as Map)['day'], '2027-05-20');

      await occasions.delete(trip);
      await tester.pumpAndSettle();
      expect(app.file!['budgets'], isEmpty);
    });

    testWidgets('leaves nothing old behind when the phone is full', (
      tester,
    ) async {
      await phone();
      await settings.setLinkSharing(const LinkSharing(dates: true));
      await open(tester);
      expect(app.file, isNotNull);
      app.isFull = true;
      await rent();
      await tester.pumpAndSettle();
      expect(app.file, isNull);
    });

    testWidgets('locking changes nothing', (tester) async {
      await phone();
      await settings.setLinkSharing(const LinkSharing(dates: true));
      await open(tester, vault: await locked());
      expect((app.shared, app.cleared), (0, 0));
      await typePin(tester, '135790');
      expect(app.file, isNotNull);
      final told = (app.shared, app.cleared);
      leaveApp(tester);
      await tester.pump();
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect((app.shared, app.cleared), told);
    });

    testWidgets('nothing that was erased comes back', (tester) async {
      await phone();
      await settings.setLinkSharing(const LinkSharing(dates: true));
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: false),
        home: ErasingHome(db),
        files: FakeFiles(),
        eventCounter: app,
      );
      expect(app.file, isNotNull);
      final told = app.shared;
      final erasing = ProviderScope.containerOf(
        tester.element(find.byType(MonthScreen)),
      ).read(openResultProvider.notifier).eraseEverything();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        expect(app.file, isNull);
      }
      await erasing;
      await tester.pumpAndSettle();
      expect(find.byType(SetupScreen), findsOneWidget);
      expect((app.file, app.shared), (null, told));
    });

    testWidgets('a payment that was made far ahead is not due', (tester) async {
      final september = calendar.containing(Day(2027, 9, 15));
      await store.addFixed(
        period: september,
        calendar: calendar,
        name: 'Insurance',
        planned: 900000,
        categoryId: 'builtin-home',
        rhythm: BillRhythm(BillRepeat.month, 12, Day(2027, 9, 15)),
      );
      await settings.setLinkSharing(const LinkSharing(dates: true));
      await open(tester);
      List<Object?> days() => [
        for (final date in app.file!['dates']! as List) (date as Map)['day'],
      ];
      expect(days(), ['2027-09-15', '2028-09-15']);
      final item = (await store.month(september, calendar)).fixed.single;
      await store.markPaid(item.id);
      await tester.pumpAndSettle();
      expect(days(), ['2028-09-15', '2029-09-15']);
    });

    testWidgets('ends when Event Counter is gone, not when nobody knows', (
      tester,
    ) async {
      await phone();
      await settings.setLinkSharing(const LinkSharing(dates: true));
      app.isUnsure = true;
      await open(tester);
      LinkSharing? sharing() =>
          ProviderScope.containerOf(tester.element(find.byType(MonthScreen)))
              .read(linkSharingProvider)
              .value;
      expect(sharing(), const LinkSharing(dates: true));
      Future<void> comeBack() async {
        leaveApp(tester);
        await tester.pump();
        returnToApp(tester);
        await tester.pumpAndSettle();
      }

      app.isUnsure = false;
      await comeBack();
      expect(app.file, isNotNull);
      app.isUnsure = true;
      await comeBack();
      expect(app.file, isNotNull);
      app
        ..isUnsure = false
        ..isThere = false;
      await comeBack();
      expect(app.file, isNull);
      // Installed once more, it has to be allowed again.
      app.isThere = true;
      await comeBack();
      expect(app.file, isNull);
      expect(sharing(), const LinkSharing());
    });

    testWidgets('without Event Counter there is no row and no file', (
      tester,
    ) async {
      await phone();
      await settings.setLinkSharing(const LinkSharing(dates: true));
      app
        ..isThere = false
        ..file = {'old': true};
      await open(tester);
      expect(app.file, isNull);
      await openMore(tester);
      tester.view.physicalSize = const Size(1080, 7000);
      await tester.pumpAndSettle();
      expect(find.text('Hide amounts'), findsOneWidget);
      expect(find.text('Event Counter'), findsNothing);
    });

    test('is left out of backups, and outlives a restore', () async {
      await settings.markSetUp();
      await settings.linkEvent('event-1', () async => 'trip');
      await settings.setLinkSharing(
        const LinkSharing(dates: true, amounts: true),
      );
      await settings.setAskedDraft('Cake', {'typed': '45'});
      final backup = await BackupStore(db).read();
      expect(
        jsonEncode(backup.tables['settings']),
        isNot(contains('askedDrafts')),
      );
      expect(
        jsonEncode(backup.tables['settings']),
        isNot(contains('linkSharing')),
      );
      await settings.setLinkSharing(const LinkSharing());
      await BackupStore(db).replaceWith(backup);
      expect(await settings.watchLinkSharing().first, const LinkSharing());
      expect(await settings.eventLinks(), {'event-1': 'trip'});
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('its page is accessible at $scale', (tester) async {
        final handle = tester.ensureSemantics();
        await settings.setLinkSharing(const LinkSharing(dates: true));
        await open(tester, textScale: scale);
        await openPage(tester);
        tester.view.physicalSize = const Size(1080, 7000);
        await tester.pumpAndSettle();
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });
}
