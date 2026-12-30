import 'package:drift/drift.dart'
    show ApplyInterceptor, DatabaseConnection, QueryExecutor, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/home_widget/home_widget.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/live_spending.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/live/live_sheet.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/features/occasions/occasion_screen.dart';
import 'package:spendlight/state/providers.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));

/// Answers as late as the real database, which works in the background.
class SlowReads extends QueryInterceptor {
  Duration delay = Duration.zero;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    return super.runSelect(executor, statement, args);
  }
}

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late OccasionStore occasions;
  late SettingsStore settings;
  late FakeLiveSpending phone;
  late FakeHomeWidget outside;
  late FakeReminders reminders;
  late String goa;

  Future<void> spend(int amount, {String? on}) => ledger.addEntry(
    amount: amount,
    day: testToday,
    calendar: calendar,
    categoryId: 'builtin-fun',
    occasion: on == null ? null : (id: on, costId: null),
  );

  Future<String> trip({int start = 0, int days = 4, int? budget = 300000}) =>
      occasions.add(
        name: 'Goa trip',
        kind: OccasionKind.trip,
        start: testToday.addDays(start),
        end: testToday.addDays(start + days - 1),
        budget: budget,
      );

  setUp(() async {
    db = memoryDatabase();
    ledger = LedgerStore(db);
    occasions = OccasionStore(db);
    settings = SettingsStore(db);
    phone = FakeLiveSpending();
    outside = FakeHomeWidget();
    reminders = FakeReminders();
    goa = await trip();
    await spend(125000, on: goa);
  });

  Future<void> open(
    WidgetTester tester, {
    MemoryKeyVault? vault,
    double textScale = 1,
    bool isThere = true,
    DatabaseHome? home,
    FakeLanguage? language,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    live: isThere ? phone : null,
    homeWidget: outside,
    reminders: reminders,
    vault: vault,
    textScale: textScale,
    home: home,
    language: language,
  );

  Future<void> go(WidgetTester tester, String path) async {
    GoRouter.of(
      tester.element(find.byType(Scaffold, skipOffstage: false).first),
    ).push(path).ignore();
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester) async {
    await go(tester, '/occasions/item/$goa');
    await reachAndTap(tester, find.text('Keep it in view'));
    expect(find.byType(LiveSheet), findsOneWidget);
    expect(phone.started, 0);
    await reachAndTap(
      tester,
      find.widgetWithText(FilledButton, 'Keep it in view'),
    );
  }

  Future<void> tapInSheet(WidgetTester tester, String text) => reachAndTap(
    tester,
    find.descendant(of: find.byType(LiveSheet), matching: find.text(text)),
  );

  testWidgets('a trip that is going on is kept in view until "End"', (
    tester,
  ) async {
    await open(tester);
    expect((phone.started, phone.updated), (0, 0));
    await start(tester);
    expect(find.byType(LiveSheet), findsNothing);
    var note = phone.note!;
    expect(note.title, 'Goa trip, today');
    expect(note.text, '₹1,250 of ₹3,000 spent');
    expect((note.short, note.done), ('₹1,250', 416));
    expect((note.waiting, note.waitingRest), ('', ''));
    expect(
      (note.sum, note.measure, note.rest),
      ('₹1,250', 'of ₹3,000', '₹1,750 left'),
    );
    expect((note.picture, note.colour, note.limit), ('plane', 0x0F7A55, null));
    expect(note.until, '2027-04-15');
    expect((note.add, note.end), ('Add expense', 'End'));
    expect(note.isOnLockScreen, isFalse);
    expect(find.text('In view now'), findsOneWidget);

    await spend(225000, on: goa);
    await tester.pumpAndSettle();
    note = phone.note!;
    expect(note.text, '₹3,500 of ₹3,000 spent');
    expect((note.short, note.done), ('₹3,500', 1000));
    expect(
      (note.rest, note.limit, note.overColour),
      ('over by ₹500', 857, 0xC23A12),
    );
    // Something else is not part of it.
    final before = phone.updated;
    await spend(500);
    await tester.pumpAndSettle();
    expect(phone.updated, before);

    await reachAndTap(tester, find.text('In view now'));
    await tapInSheet(tester, 'End');
    expect(phone.note, isNull);
    expect(await settings.live(), isNull);
    expect(find.text('Keep it in view'), findsOneWidget);
    expect(phone.started, 1);
  });

  testWidgets('without a budget it says only what is spent', (tester) async {
    await occasions.delete(goa);
    goa = await trip(budget: null);
    await spend(12345000, on: goa);
    await open(tester);
    await start(tester);
    expect(phone.note!.text, '₹1,23,450 spent');
    expect((phone.note!.short, phone.note!.done), ('₹123k', null));
    expect(
      (phone.note!.sum, phone.note!.measure, phone.note!.rest),
      ('₹1,23,450', 'spent', ''),
    );
  });

  testWidgets('on the way there it does not say today', (tester) async {
    await occasions.delete(goa);
    goa = await trip(start: 1);
    await open(tester);
    await start(tester);
    expect(phone.note!.title, 'Goa trip');
  });

  testWidgets('nothing offers it for what is far away, over or finished', (
    tester,
  ) async {
    await open(tester);
    final far = await trip(start: 9);
    final over = await trip(start: -9);
    final done = await trip();
    await occasions.setDone(done, isDone: true);
    for (final id in [far, over, done]) {
      await go(tester, '/occasions/item/$id');
      expect(find.text('Goa trip'), findsWidgets);
      expect(find.text('Keep it in view'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('nor where the phone has no such thing, such as an iPhone', (
    tester,
  ) async {
    await open(tester, isThere: false);
    await go(tester, '/occasions/item/$goa');
    expect(find.text('Keep it in view'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await go(tester, '/budget');
    expect(find.text('Shopping'), findsNothing);
  });

  testWidgets('a limit for shopping counts what is added from now on', (
    tester,
  ) async {
    await spend(99900);
    // Everything of a test can happen within a millisecond.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await open(tester);
    await go(tester, '/budget');
    await reachAndTap(tester, find.text('Shopping'));
    await tapInSheet(tester, 'Keep it in view');
    // A limit is needed.
    expect(phone.started, 0);

    expect(find.text('₹0'), findsWidgets);
    expect(find.text('spent'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '2000');
    await tester.pumpAndSettle();
    expect(find.text('of ₹2,000'), findsOneWidget);
    expect(find.text('₹2,000 left'), findsOneWidget);
    await tapInSheet(tester, 'Show on the lock screen');
    await tapInSheet(tester, 'Keep it in view');
    expect(phone.note!.title, 'Shopping, today');
    expect(phone.note!.text, '₹0 of ₹2,000 spent');
    // What the widget adds counts here, but not for a trip.
    expect(phone.note!.waiting, '₹0 of ₹2,000 spent, without the new ones');
    expect(phone.note!.waitingRest, 'Without the new ones');
    expect((phone.note!.picture, phone.note!.colour), ('bag', 0x4455D6));
    expect(phone.note!.until, '$testToday');
    expect(phone.note!.isOnLockScreen, isTrue);
    await spend(45000);
    await tester.pumpAndSettle();
    expect(phone.note!.text, '₹450 of ₹2,000 spent');
    expect(phone.note!.done, 225);

    // Midnight, with the app open.
    (ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    ).read(todayProvider.notifier) as FixedToday).day = testToday.addDays(
      1,
    );
    await tester.pumpAndSettle();
    expect(phone.note, isNull);
    expect(await settings.live(), isNull);
    expect(phone.started, 1);
  });

  testWidgets('its sheet never says that it is over while it still reads', (
    tester,
  ) async {
    final reads = SlowReads();
    db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory().interceptWith(reads),
        closeStreamsSynchronously: true,
      ),
    );
    ledger = LedgerStore(db);
    settings = SettingsStore(db);
    await open(tester);
    await go(tester, '/live/shopping');
    await tester.enterText(find.byType(TextFormField), '2000');
    await tester.pumpAndSettle();
    await tapInSheet(tester, 'Keep it in view');
    await spend(45000);
    await tester.pumpAndSettle();
    await go(tester, '/live/shopping');

    final sum = find.descendant(
      of: find.byType(LiveSheet),
      matching: find.text('₹450'),
    );
    reads.delay = const Duration(milliseconds: 5);
    await tester.tap(find.text('Show the last expenses'));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 2));
      expect(find.textContaining('This is over'), findsNothing);
      expect(sum, findsWidgets);
    }
    await tester.pumpAndSettle();
    expect(phone.note!.latest, hasLength(1));
    // What has really ended is no longer shown.
    reads.delay = Duration.zero;
    phone.endOutside();
    await tester.pumpAndSettle();
    expect(sum, findsNothing);
  });

  testWidgets('only one is in view at a time', (tester) async {
    await open(tester);
    await start(tester);
    await go(tester, '/live/shopping');
    expect(find.text('This ends what is in view now.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '500');
    await tester.pumpAndSettle();
    await tapInSheet(tester, 'Keep it in view');
    expect(phone.note!.title, 'Shopping, today');
    expect(await settings.live(), isA<LiveShopping>());
    await spend(1000, on: goa);
    await tester.pumpAndSettle();
    expect(phone.note!.title, 'Shopping, today');
    // It has no page of its own, only the sheet that ends it.
    outside.askNow(AskedPage.openLive);
    await tester.pumpAndSettle();
    await tapInSheet(tester, 'End');
    expect(phone.note, isNull);
  });

  testWidgets('hiding amounts hides them at once', (tester) async {
    await open(tester);
    await start(tester);
    await settings.setHideAmounts(true);
    await tester.pumpAndSettle();
    final note = phone.note!;
    expect(note.title, 'Goa trip, today');
    expect(
      (note.text, note.short, note.done),
      ('Amounts are hidden', '', null),
    );
    expect(note.toJson(), isNot(contains('₹')));
    // Neither the picture nor the colour says that it is a trip, or over.
    expect(
      (note.picture, note.colour, note.limit, note.rest),
      ('wallet', 0x4455D6, null, ''),
    );
    await reachAndTap(tester, find.text('In view now'));
    expect(find.textContaining('no amounts are shown'), findsOneWidget);
  });

  testWidgets('what was bought is only named if the user wants that', (
    tester,
  ) async {
    Future<void> pay(String note, int amount, {String? costId}) =>
        ledger.addEntry(
          amount: amount,
          day: testToday,
          calendar: calendar,
          categoryId: 'builtin-transport',
          note: note,
          occasion: (id: goa, costId: costId),
        );
    final tickets = await occasions.addCost(goa, (
      name: 'Tickets',
      categoryId: 'builtin-transport',
      planned: 50000,
    ));
    await occasions.addCost(goa, (
      name: 'Hotel',
      categoryId: null,
      planned: 400000,
    ));
    await pay('Train', 50000, costId: tickets);
    await pay('', 4000);
    await pay('Taxi to  the ${'very ' * 12}far beach', 30000);
    await open(tester);
    await start(tester);
    var note = phone.note!;
    expect((note.latest.length, note.next), (0, null));
    expect(note.toJson(), isNot(contains('Train')));
    expect(note.toJson(), isNot(contains('Hotel')));

    await reachAndTap(tester, find.text('In view now'));
    await tapInSheet(tester, 'Show the last expenses');
    note = phone.note!;
    expect(
      [for (final row in note.latest) (row.name, row.amount, row.picture)],
      [
        ('Taxi to the very very very very very ve…', '₹300', 'bus'),
        ('Transport', '₹40', 'bus'),
        ('Train', '₹500', 'bus'),
      ],
    );
    expect((note.next!.name, note.next!.amount), ('Next: Hotel', '₹4,000'));
    expect(
      find.descendant(
        of: find.byType(LiveSheet),
        matching: find.text('Next: Hotel'),
      ),
      findsOneWidget,
    );

    // Hidden amounts hide them as well.
    await settings.setHideAmounts(true);
    await tester.pumpAndSettle();
    note = phone.note!;
    expect((note.latest.length, note.next), (0, null));
    expect(note.toJson(), isNot(contains('Hotel')));
    await settings.setHideAmounts(false);
    await tester.pumpAndSettle();
    expect(phone.note!.latest, hasLength(3));
    await tapInSheet(tester, 'Show the last expenses');
    expect(phone.note!.latest, isEmpty);
    expect(phone.started, 1);
  });

  testWidgets(
    'the lock screen can be allowed and forbidden while it is there',
    (tester) async {
      await open(tester);
      await start(tester);
      await reachAndTap(tester, find.text('In view now'));
      for (final isShown in [true, false]) {
        await tapInSheet(tester, 'Show on the lock screen');
        expect(phone.note!.isOnLockScreen, isShown);
      }
      expect(phone.started, 1);
    },
  );

  testWidgets('one that was swiped away never comes back', (tester) async {
    await open(tester);
    await start(tester);
    phone.endOutside();
    await tester.pumpAndSettle();
    expect(await settings.live(), isNull);
    await spend(100, on: goa);
    await tester.pumpAndSettle();
    expect(phone.note, isNull);
    expect(find.text('Keep it in view'), findsOneWidget);
  });

  testWidgets('also when it ended while the app was locked', (tester) async {
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    await open(tester, vault: vault);
    await typePin(tester, '135790');
    await start(tester);
    final told = (phone.updated, phone.ended);
    leaveApp(tester);
    await tester.pump();
    expect(phone.note, isNotNull);
    phone.endOutside(isHeard: false);
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    expect((phone.updated, phone.ended), told);
    await typePin(tester, '135790');
    expect((phone.note, phone.started), (null, 1));
    expect(await settings.live(), isNull);
  });

  for (final (name, change) in [
    ('deleted', () => occasions.delete(goa)),
    ('finished', () => occasions.setDone(goa, isDone: true)),
  ]) {
    testWidgets('it ends when the trip is $name, for good', (tester) async {
      await open(tester);
      await start(tester);
      await change();
      await tester.pumpAndSettle();
      expect(phone.note, isNull);
      expect(await settings.live(), isNull);
      await occasions.restore(goa);
      await occasions.setDone(goa, isDone: false);
      await tester.pumpAndSettle();
      expect(phone.note, isNull);
    });
  }

  testWidgets('it ends when everything is erased', (tester) async {
    await open(tester, home: ErasingHome(db));
    await start(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(OccasionScreen)),
    );
    final erasing = container
        .read(openResultProvider.notifier)
        .eraseEverything();
    await tester.pump();
    final told = phone.updated;
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(phone.note, isNull);
    }
    await erasing;
    await tester.pumpAndSettle();
    expect((phone.note, phone.updated, phone.started), (null, told, 1));
  });

  testWidgets('a phone that shows none says so, and nothing is kept', (
    tester,
  ) async {
    phone.isAllowed = false;
    await open(tester);
    await start(tester);
    expect(reminders.asked, 1);
    expect(find.textContaining('does not let Spendlight show'), findsOneWidget);
    expect(find.text('Open phone settings'), findsOneWidget);
    expect((phone.note, await settings.live()), (null, null));
    phone.isAllowed = true;
    await tapInSheet(tester, 'Keep it in view');
    expect(phone.note, isNotNull);
  });

  testWidgets('what cannot be kept right is taken back', (tester) async {
    await open(tester);
    await start(tester);
    phone.isFull = true;
    await spend(100, on: goa);
    await tester.pumpAndSettle();
    expect((phone.note, await settings.live()), (null, null));
  });

  testWidgets('"Add expense" opens the page for this trip, after the PIN', (
    tester,
  ) async {
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    await settings.setLive(LiveOccasion(id: 5, occasionId: goa));
    outside.asked = AskedPage.addLive;
    await open(tester, vault: vault);
    expect(find.byType(EntrySheet), findsNothing);
    await typePin(tester, '135790');
    expect(find.byType(EntrySheet), findsOneWidget);
    expect(find.textContaining('Goa trip'), findsOneWidget);
  });

  testWidgets('a tap on it opens what it is about', (tester) async {
    await open(tester);
    await start(tester);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    outside.askNow(AskedPage.openLive);
    await tester.pumpAndSettle();
    expect(find.byType(OccasionScreen), findsOneWidget);
  });

  testWidgets('after it has ended, "Add expense" adds an ordinary one', (
    tester,
  ) async {
    await open(tester);
    outside.askNow(AskedPage.addLive);
    await tester.pumpAndSettle();
    expect(find.byType(EntrySheet), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    outside.askNow(AskedPage.openLive);
    await tester.pumpAndSettle();
    expect(find.byType(LiveSheet), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('its sheets are accessible at $scale', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, textScale: scale);
      for (final path in ['/live/shopping', '/live/occasion/$goa']) {
        await go(tester, path);
        await tapInSheet(tester, 'Show the last expenses');
        await expectAccessible(tester);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      handle.dispose();
    });
  }
}
