import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/debt_store.dart';
import 'package:spendlight/data/stores/goal_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/loan_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/quick_entry.dart';
import 'package:spendlight/domain/widget_cards.dart';
import 'package:spendlight/features/bills/bills_screen.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/features/people/person_screen.dart';
import 'package:spendlight/features/setup/setup_screen.dart';
import 'package:spendlight/l10n/app_localizations.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/list_row.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// The smaller widgets on the home screen: what they are told, and what comes
/// back from them.
void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late SettingsStore settings;
  late FakeHomeWidget phone;
  late FakeQuickAdd quick;

  setUp(() async {
    db = memoryDatabase();
    ledger = LedgerStore(db);
    settings = SettingsStore(db);
    phone = FakeHomeWidget();
    quick = FakeQuickAdd();
    await numberKeys(db);
  });

  Future<void> open(
    WidgetTester tester, {
    MemoryKeyVault? vault,
    FakeLanguage? language,
    double textScale = 1,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    homeWidget: phone,
    quick: quick,
    vault: vault,
    language: language,
    textScale: textScale,
  );

  Future<void> salary() =>
      ledger.setSalary(6000000, period: april, onlyThisMonth: false);

  Future<void> spend(int amount, {Day? day, String category = 'fun'}) =>
      ledger.addEntry(
        amount: amount,
        day: day ?? testToday,
        calendar: calendar,
        categoryId: 'builtin-$category',
      );

  Future<String> bill(String name, int amount, int dueDay) => ledger.addFixed(
    period: april,
    calendar: calendar,
    name: name,
    planned: amount,
    categoryId: 'builtin-utilities',
    dueDay: dueDay,
  );

  Future<String> lend(String name, int amount, {bool isBorrowed = false}) =>
      DebtStore(db).add(
        name: name,
        kind: isBorrowed ? DebtMoveKind.borrowed : DebtMoveKind.lent,
        amount: amount,
        day: testToday,
        calendar: calendar,
      );

  Future<MemoryKeyVault> locked() async {
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    return vault;
  }

  Future<void> comeBack(WidgetTester tester) async {
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await tester.pumpAndSettle();
  }

  Map<String, Object?> on(String key, [String day = '2027-04-12']) =>
      phone.cardOn(key, day) ?? const {};

  testWidgets('nothing is told before the user allows it', (tester) async {
    phone.kinds = {WidgetKind.today, WidgetKind.bill};
    await salary();
    await bill('Internet', 100000, 15);
    await open(tester);
    expect((phone.cards, phone.cardsReplaced), (null, 0));
    // The words for a widget with dots have nothing of the user in them.
    expect(phone.cardWords['title.bill'], 'Next bill');
    expect(phone.cardWords['tapToSee'], 'Tap to see it');
    await settings.setHomeAmounts(true);
    await tester.pumpAndSettle();
    expect(on('today')['big'], isNotNull);
    expect(on('bill')['big'], 'Internet');
    await settings.setHideAmounts(true);
    await tester.pumpAndSettle();
    expect(phone.cards, isNull);
    await settings.setHideAmounts(false);
    await tester.pumpAndSettle();
    expect(phone.cards, isNotNull);
    await settings.setHomeAmounts(false);
    await tester.pumpAndSettle();
    expect(phone.cards, isNull);
  });

  testWidgets('only for those that are there', (tester) async {
    await salary();
    await settings.setHomeAmounts(true);
    await lend('Ravi', 50000);
    await open(tester);
    expect(phone.cardsReplaced, 0);
    phone.changeCards({WidgetKind.split});
    await tester.pumpAndSettle();
    expect((phone.cards!['cards']! as Map).keys, ['split']);
    // Those that need nothing get nothing.
    phone.changeCards({WidgetKind.quickAdd});
    await tester.pumpAndSettle();
    expect(phone.cards, isNull);
    // Removed and added again at once: the phone has thrown the file away.
    phone.changeCards({WidgetKind.split});
    await tester.pumpAndSettle();
    phone.cards = null;
    phone.changeCards({WidgetKind.split});
    await tester.pumpAndSettle();
    expect(on('split')['big'], '₹500');
  });

  testWidgets('each says what it is for, day by day', (tester) async {
    phone
      ..kinds = {...WidgetKind.values}
      ..occasions = {7: ''};
    await salary();
    await settings.setHomeAmounts(true);
    await spend(42000);
    await spend(100000, day: testToday.addDays(-3), category: 'shopping');
    await bill('Internet', 100000, 15);
    await GoalStore(db).add(
      name: 'New phone',
      type: GoalType.want,
      target: 3000000,
      opening: 870000,
    );
    await OccasionStore(db).add(
      name: 'Diwali',
      kind: OccasionKind.festival,
      budget: 2500000,
      start: testToday.addDays(5),
    );
    await lend('Ravi', 50000);
    await lend('Anu', 20000, isBorrowed: true);
    await LoanStore(db).add(
      name: 'Home loan',
      figure: 84000000,
      asOf: testToday,
      rate: 850,
      payment: 1500000,
      original: 168000000,
    );
    await open(tester);

    final today = on('today');
    expect(today['title'], 'Today');
    expect(today['foot'], '₹420 spent');
    expect(today['counts'], isTrue);
    // Tomorrow has a day of its own.
    expect(on('today', '2027-04-13')['foot'], '₹0 spent');
    expect(on('today', '2027-05-01'), isEmpty);

    final internet = on('bill');
    expect((internet['title'], internet['big']), ('Next bill', 'Internet'));
    expect(internet['line'], '₹1,000, Thu, 15 Apr');
    expect(on('bill', '2027-04-15')['title'], 'Next bill');
    expect(on('bill', '2027-04-16')['title'], 'Was due Thu, 15 Apr');
    expect((internet['tap']! as Map)['kind'], 'paid');

    final goal = (on('goals')['rows']! as List).single as Map;
    expect((goal['name'], goal['end']), ('New phone', '₹8,700 of ₹30,000'));
    expect(goal['bar'], 290);

    expect(on('occasion:')['big'], '5 days');
    expect(on('occasion:', '2027-04-16')['big'], 'Tomorrow');
    expect(on('occasion:', '2027-04-17')['big'], 'Today');
    expect(on('occasion:', '2027-04-18'), isEmpty);
    expect(on('occasion:')['foot'], 'of ₹25,000');

    expect(on('week')['big'], '₹420');
    expect(on('week')['said'], 'This week: ₹420, Mon ₹420');
    expect(on('week', '2027-04-18')['big'], '₹420');
    // A new week begins with nothing, and does not go blank.
    expect(on('week', '2027-04-19')['big'], '₹0');
    expect(on('week', '2027-05-02')['big'], '₹0');
    expect(on('week', '2027-05-03'), isEmpty);
    // What does not change with the month stays when it ends.
    expect(on('goals', '2027-05-01')['rows'], on('goals')['rows']);
    expect(on('split', '2027-05-01')['tap'], on('split')['tap']);
    expect(on('loan', '2027-05-01')['big'], '₹8,40,000');
    expect(on('bill', '2027-05-01')['big'], 'Internet');
    expect(on('whereItWent', '2027-05-01'), isEmpty);
    expect(
      [
        for (final bar in on('week', '2027-04-13')['week']! as List)
          (bar as Map)['today'] ?? false,
      ],
      [false, true, false, false, false, false, false],
    );

    final festival = (on('festivals')['rows']! as List).single as Map;
    expect((festival['name'], festival['end']), ('Diwali', '₹25,000'));
    expect(on('festivals', '2027-04-18')['line'], 'Nothing planned yet');

    final where = [
      for (final row in on('whereItWent')['rows']! as List)
        ((row as Map)['name'], row['end']),
    ];
    // The bill is not paid, so it is not among them.
    expect(where, [('Shopping', '₹1,000'), ('Fun', '₹420')]);

    // Whoever owes the user comes before whom the user owes.
    expect(
      (on('split')['title'], on('split')['line']),
      ('Ravi', 'You get back'),
    );
    expect((on('split')['big'], on('split')['foot']), ('₹500', '1 more'));

    expect(on('loan')['big'], '₹8,40,000');
    expect(on('loan')['bar'], 500);
    expect(on('loan')['foot'], 'Next on 12 May');

    expect(on('slim')['title'], 'Left to spend');
    expect(on('slim', '2027-05-01'), isEmpty);
    // What "Quick add" offers is not in this file.
    expect((phone.cards!['cards']! as Map).keys, isNot(contains('quickAdd')));
    expect(phone.cards!['later'], 'Open Spendlight');
  });

  testWidgets('without anything entered they say so', (tester) async {
    phone
      ..kinds = {...WidgetKind.values}
      ..occasions = {7: ''};
    await settings.setHomeAmounts(true);
    await open(tester);
    // Nothing can be said about today without a salary.
    expect(on('today'), isEmpty);
    expect(on('slim'), isEmpty);
    expect(on('bill')['line'], 'No open bill');
    expect(on('bill')['tap'], isNull);
    expect(on('goals')['line'], 'No goal yet');
    expect(on('occasion:')['line'], 'Nothing planned yet');
    expect(on('split')['line'], 'Nobody owes anything');
    expect(on('loan')['line'], 'No loan');
    expect(on('whereItWent')['line'], 'Nothing logged this month');
  });

  testWidgets('a widget shows the occasion that was chosen for it', (
    tester,
  ) async {
    final occasions = OccasionStore(db);
    await occasions.add(
      name: 'Diwali',
      kind: OccasionKind.festival,
      start: testToday.addDays(5),
    );
    final goa = await occasions.add(
      name: 'Goa trip',
      kind: OccasionKind.trip,
      start: testToday.addDays(20),
    );
    await settings.setHomeAmounts(true);
    phone
      ..kinds = {WidgetKind.occasion}
      ..occasions = {7: '', 8: goa};
    await open(tester);
    expect(on('occasion:')['title'], 'Diwali');
    expect(on('occasion:$goa')['title'], 'Goa trip');

    // Android asks when it is added or held.
    phone.openCard(WidgetKind.occasion, 'choose:7');
    await tester.pumpAndSettle();
    expect(find.text('Which one should it show?'), findsOneWidget);
    await reachAndTap(tester, find.text('Goa trip'));
    expect(phone.occasions[7], goa);
    expect(on('occasion:'), isEmpty);

    // One that is new is chosen before it is added.
    await openMore(tester);
    await reachAndTap(tester, find.text('Widgets'));
    await reachAndTap(
      tester,
      find.bySemanticsLabel('Festival or trip: Add to home screen'),
    );
    await reachAndTap(tester, find.text('Diwali'));
    expect(phone.addedCards.single.$1, WidgetKind.occasion);
    expect(phone.addedCards.single.$2, isNot(goa));
  });

  testWidgets('a bill that was paid on the widget is paid once', (
    tester,
  ) async {
    phone.kinds = {WidgetKind.bill};
    await salary();
    final internet = await bill('Internet', 100000, 15);
    await bill('Electricity', 250000, 18);
    await settings.setHomeAmounts(true);
    await open(tester);
    Map<Object?, Object?> tap() => on('bill')['tap']! as Map;
    final first = tap();
    expect(first['about'], internet);

    HomeTick tick(Map<Object?, Object?> tap) => HomeTick(
      id: tap['id']! as String,
      kind: TickKind.paid,
      about: tap['about']! as String,
      amount: tap['amount']! as int,
      day: testToday,
      at: 5000,
    );

    quick
      ..forgetsDone = true
      ..inbox[first['id']! as String] = tick(first);
    await comeBack(tester);
    expect(find.text('Internet: Paid'), findsOneWidget);
    expect((await ledger.fixedItem(internet))!.status, FixedStatus.paid);
    // The next bill is there at once.
    expect(on('bill')['big'], 'Electricity');

    // Undo opens it again, and what comes a second time stays undone.
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect((await ledger.fixedItem(internet))!.status, FixedStatus.open);
    await comeBack(tester);
    expect((await ledger.fixedItem(internet))!.status, FixedStatus.open);
    // A new tap is a new one.
    expect(tap()['about'], internet);
    expect(tap()['id'], isNot(first['id']));
  });

  HomeTick tapped(Map<Object?, Object?> tap) => HomeTick(
    id: tap['id']! as String,
    kind: TickKind.values.byName(tap['kind']! as String),
    about: tap['about']! as String,
    amount: tap['amount']! as int,
    day: testToday,
    at: 5000,
  );

  testWidgets('a bill of the month before stays until it is paid', (
    tester,
  ) async {
    phone.kinds = {WidgetKind.bill};
    final march = calendar.before(april);
    await ledger.setSalary(6000000, period: march, onlyThisMonth: false);
    final rent = await ledger.addFixed(
      period: march,
      calendar: calendar,
      name: 'Rent',
      planned: 1500000,
      categoryId: 'builtin-home',
      dueDay: 31,
    );
    await bill('Internet', 100000, 15);
    await settings.setHomeAmounts(true);
    await open(tester);
    expect(on('bill')['big'], 'Rent');
    expect(on('bill')['title'], 'Was due Wed, 31 Mar');
    // The page of its month is the one with it.
    phone.openCard(WidgetKind.bill, rent);
    await tester.pumpAndSettle();
    expect(find.byType(BillsScreen), findsOneWidget);
    expect(
      ProviderScope.containerOf(tester.element(find.byType(BillsScreen)))
          .read(monthOffsetProvider),
      -1,
    );
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final tap = on('bill')['tap']! as Map;
    quick.inbox[tap['id']! as String] = tapped(tap);
    await comeBack(tester);
    expect((await ledger.fixedItem(rent))!.status, FixedStatus.paid);
    expect(on('bill')['big'], 'Internet');
  });

  testWidgets('where a balance check asks when it was, the app is opened', (
    tester,
  ) async {
    phone.kinds = {WidgetKind.bill, WidgetKind.split};
    await salary();
    await bill('Rent', 1500000, 5);
    await lend('Ravi', 50000);
    await lend('Anu', 20000, isBorrowed: true);
    await settings.setHomeAmounts(true);
    await open(tester);
    Object? inApp(String key, [String day = '2027-04-12']) =>
        (on(key, day)['tap']! as Map)['inApp'];
    expect((inApp('bill'), inApp('split')), (null, null));
    // 15,000 are missing: it can be the rent.
    await ledger.checkBalance(
      period: april,
      day: testToday,
      inHand: 4470000,
      salaryArrived: true,
    );
    await tester.pumpAndSettle();
    expect(inApp('bill'), isTrue);
    expect(inApp('bill', '2027-04-20'), isTrue);
    // What came in cannot be a part of what is missing.
    expect(inApp('split'), isNull);
    // Too much is there: it can be what Ravi gave back that day.
    await ledger.checkBalance(period: april, day: testToday, inHand: 6100000);
    await tester.pumpAndSettle();
    expect(inApp('bill'), isNull);
    expect(inApp('split'), isTrue);
    expect(inApp('split', '2027-04-13'), isNull);
  });

  testWidgets('after a restore a tap is a new one, and one that fails does not '
      'hold back the others', (tester) async {
    phone.kinds = {WidgetKind.split};
    await salary();
    await settings.setHomeAmounts(true);
    await lend('Ravi', 50000);
    await open(tester);
    Map<Object?, Object?> tap() => on('split')['tap']! as Map;
    final first = tap();
    quick.inbox[first['id']! as String] = tapped(first);
    await comeBack(tester);
    await lend('Ravi', 50000);
    await tester.pumpAndSettle();
    final backup = await tester.runAsync(BackupStore(db).read);
    await tester.runAsync(() => BackupStore(db).replaceWith(backup!));
    await tester.pumpAndSettle();
    expect(tap()['id'], isNot(first['id']));

    final second = tap();
    quick.failing.add('broken');
    quick.inbox['broken'] = null;
    quick.inbox[second['id']! as String] = tapped(second);
    await comeBack(tester);
    expect(quick.inbox.keys, ['broken']);
    expect((await DebtStore(db).all()).single.balance, 0);
  });

  testWidgets('a loan knows the bill that will change it', (tester) async {
    phone.kinds = {WidgetKind.bill, WidgetKind.loan};
    await salary();
    await settings.setHomeAmounts(true);
    final emi = await bill('EMI', 1500000, 15);
    await LoanStore(db).add(
      name: 'Home loan',
      figure: 84000000,
      asOf: testToday,
      rate: 850,
      payment: 1500000,
      seriesId: (await ledger.fixedItem(emi))!.seriesId,
    );
    await open(tester);
    expect(on('loan')['waitsFor'], (on('bill')['tap']! as Map)['id']);
    // Another bill before it does not matter to it.
    await bill('Water', 20000, 13);
    await tester.pumpAndSettle();
    expect(on('bill')['big'], 'Water');
    expect(on('loan')['waitsFor'], isNull);
  });

  testWidgets('what somebody gave back is settled', (tester) async {
    phone.kinds = {WidgetKind.split};
    await salary();
    await settings.setHomeAmounts(true);
    await lend('Ravi', 50000);
    await open(tester);
    final tap = on('split')['tap']! as Map;
    expect((tap['kind'], tap['asks']), ('gotBack', 'Did you get it?'));
    quick.inbox['x'] = HomeTick(
      id: 'x',
      kind: TickKind.gotBack,
      about: tap['about']! as String,
      amount: 50000,
      day: testToday,
      at: 5000,
    );
    quick.inbox['y'] = QuickEntry(
      id: 'y',
      amount: 2000,
      note: 'chai',
      categoryId: 'builtin-eatingOut',
      day: testToday,
      at: 6000,
    );
    await comeBack(tester);
    expect(find.text('2 things from your home screen saved'), findsOneWidget);
    final people = await DebtStore(db).all();
    expect(people.single.balance, 0);
    expect(on('split')['line'], 'Nobody owes anything');
    // Undone on the widget after the app had it.
    quick.undoLate('x');
    await tester.pumpAndSettle();
    expect((await DebtStore(db).all()).single.balance, 50000);
  });

  testWidgets('a tap opens the page of what it shows', (tester) async {
    phone.kinds = {...WidgetKind.values};
    await salary();
    await lend('Ravi', 50000);
    final ravi = (await DebtStore(db).all()).single.person.id;
    await open(tester, vault: await locked());
    // The PIN comes first.
    phone.openCard(WidgetKind.split, ravi);
    await tester.pumpAndSettle();
    expect(find.byType(LockScreen), findsOneWidget);
    await typePin(tester, '135790');
    expect(find.byType(PersonScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    phone.openCard(WidgetKind.bill);
    await tester.pumpAndSettle();
    expect(find.byType(BillsScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // With a lock, a category that was tapped waits on the page for an expense.
    phone.openCard(WidgetKind.quickAdd, 'transport');
    await tester.pumpAndSettle();
    expect(
      tester.widget<EntrySheet>(find.byType(EntrySheet)).builtIn,
      'transport',
    );
  });

  testWidgets('quick add knows the four usual kinds', (tester) async {
    phone.kinds = {WidgetKind.quickAdd};
    for (final category in ['health', 'health', 'family']) {
      await spend(1000, category: category);
    }
    await open(tester);
    List<String> tiles() => [for (final t in quick.settings!.tiles) t.label];
    // Without amounts there, nothing says what is bought most.
    expect(tiles(), ['Eating out', 'Transport', 'Shopping', 'Health']);
    await settings.setHomeAmounts(true);
    await tester.pumpAndSettle();
    expect(tiles(), ['Eating out', 'Transport', 'Health', 'Family']);
    phone.changeCards({WidgetKind.goals});
    await tester.pumpAndSettle();
    expect(quick.settings, isNull);
  });

  testWidgets('another language changes every word', (tester) async {
    phone.kinds = {WidgetKind.today};
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester);
    await openMore(tester);
    await reachAndTap(tester, find.text('Language'));
    await reachAndTap(tester, find.text('हिन्दी'));
    final hindi = lookupTexts(const Locale('hi'));
    expect(on('today')['title'], hindi.today);
    expect(phone.cards!['later'], hindi.homeWidgetLater);
    expect(phone.cardWords['tapToSee'], hindi.widgetTapToSee);
  });

  testWidgets('a restored backup and erased data change them at once', (
    tester,
  ) async {
    phone.kinds = {WidgetKind.split};
    await salary();
    await settings.setHomeAmounts(true);
    final backup = await tester.runAsync(BackupStore(db).read);
    await lend('Ravi', 50000);
    await open(tester);
    expect(on('split')['title'], 'Ravi');
    await tester.runAsync(() => BackupStore(db).replaceWith(backup!));
    await settings.markSetUp();
    await tester.pumpAndSettle();
    expect(on('split')['line'], 'Nobody owes anything');

    final before = phone.cardsReplaced;
    await ProviderScope.containerOf(tester.element(find.byType(MonthScreen)))
        .read(openResultProvider.notifier)
        .eraseEverything();
    await tester.pumpAndSettle();
    expect(find.byType(SetupScreen), findsOneWidget);
    expect((phone.cards, phone.cardsReplaced), (null, before));
  });

  testWidgets('while the app is locked nothing changes', (tester) async {
    phone.kinds = {WidgetKind.today};
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester, vault: await locked());
    expect((phone.cardsReplaced, phone.cardsCleared), (0, 0));
    expect(phone.cardWords, isNotEmpty);
    await typePin(tester, '135790');
    expect(on('today'), isNotEmpty);
  });

  testWidgets('old amounts do not stay when new ones cannot be kept', (
    tester,
  ) async {
    phone.kinds = {WidgetKind.today};
    await salary();
    await settings.setHomeAmounts(true);
    await open(tester);
    phone.isFull = true;
    await spend(1000);
    await tester.pumpAndSettle();
    expect(phone.cards, isNull);
    phone.isFull = false;
    await spend(1000);
    await tester.pumpAndSettle();
    expect(on('today')['foot'], '₹20 spent');
  });

  testWidgets('the page shows each one, and says how to add it by hand', (
    tester,
  ) async {
    phone.isUsed = true;
    await open(tester);
    await openMore(tester);
    await reachAndTap(tester, find.text('Widgets'));
    await reachAndTap(tester, find.text('Quick add'));
    expect(find.text('Four usual kinds of spending'), findsWidgets);
    await reachAndTap(tester, find.text('Add to home screen').last);
    expect(phone.addedCards, [(WidgetKind.quickAdd, null)]);
    phone.canAdd = false;
    phone.change(isUsed: true);
    await tester.pumpAndSettle();
    expect(find.text('Add'), findsNothing);
    await reach(tester, find.textContaining('hold an empty place'));
  });

  testWidgets('on a small phone with large text no word is broken', (
    tester,
  ) async {
    await open(tester, textScale: 2);
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    await openMore(tester);
    await reachAndTap(tester, find.text('Widgets'));
    final about = find.text('Four usual kinds of spending');
    await reach(tester, about);
    final row = find.ancestor(of: about, matching: find.byType(ListRow));
    final add = find.descendant(of: row, matching: find.byType(PillButton));
    expect(
      tester.getTopLeft(add).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(about).dy),
    );
    final words = tester.renderObject<RenderParagraph>(
      find.descendant(of: about, matching: find.byType(RichText)),
    );
    expect(
      words.getMinIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(words.size.width),
    );
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('its pages are accessible at $scale', (tester) async {
      final handle = tester.ensureSemantics();
      phone
        ..kinds = {WidgetKind.occasion}
        ..occasions = {7: ''};
      await OccasionStore(db).add(
        name: 'Diwali',
        kind: OccasionKind.festival,
        start: testToday.addDays(5),
      );
      await open(tester, textScale: scale);
      await openMore(tester);
      await reachAndTap(tester, find.text('Widgets'));
      tester.view.physicalSize = const Size(1080, 14000);
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await reachAndTap(tester, find.text('Next bill').first);
      await expectAccessible(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      phone.openCard(WidgetKind.occasion, 'choose:7');
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      handle.dispose();
    });
  }
}
