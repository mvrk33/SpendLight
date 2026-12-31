import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/app/quick_add_app.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/home_widget/home_widget.dart';
import 'package:spendlight/data/quick/quick_add.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/look.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/quick_entry.dart';
import 'package:spendlight/features/entry/entry_sheet.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/state/lock.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/ui/buttons.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));

QuickEntry chai([String id = 'a']) => QuickEntry(
  id: id,
  amount: 2000,
  note: 'Chai',
  categoryId: 'builtin-eatingOut',
  day: testToday,
  at: 5000,
);

/// The phone below the small sheet.
class FakeHost implements QuickSheetHost {
  FakeHost(this.given);

  QuickSettings? given;
  bool isAllowed = true;
  final added = <(QuickEntry, String)>[];
  int closed = 0;

  String? tapped;

  @override
  Future<QuickSettings?> settings() async => given;

  @override
  Future<String?> category() async => tapped;

  @override
  Future<bool> add(QuickEntry entry, {required String said}) async {
    if (!isAllowed) return false;
    added.add((entry, said));
    return true;
  }

  @override
  Future<void> close() async => closed++;
}

const usualSettings = QuickSettings(
  currency: 'INR',
  region: 'en-IN',
  language: 'en',
  look: Look(),
  builtIns: ['groceries', 'eatingOut', 'transport', 'shopping', 'home', 'fun'],
  withoutPin: false,
);

void main() {
  group('the inbox', () {
    late AppDatabase db;
    late LedgerStore store;
    late SettingsStore settings;
    late FakeQuickAdd quick;
    late FakeHomeWidget widget;

    setUp(() {
      db = memoryDatabase();
      store = LedgerStore(db);
      settings = SettingsStore(db);
      quick = FakeQuickAdd();
      widget = FakeHomeWidget()..isUsed = true;
    });

    Future<void> open(
      WidgetTester tester, {
      MemoryKeyVault? vault,
      bool isSetUp = true,
      DatabaseHome? home,
      double textScale = 1,
      Locale locale = const Locale('en', 'IN'),
    }) => pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      locale: locale,
      quick: quick,
      homeWidget: widget,
      vault: vault,
      isSetUp: isSetUp,
      home: home,
      textScale: textScale,
    );

    Future<MemoryKeyVault> locked() async {
      final vault = MemoryKeyVault();
      await quickLock(vault).setPin(
        '135790',
        const LockSettings(useBiometrics: false, delay: Duration.zero),
      );
      return vault;
    }

    Future<int> spent() async => (await store.month(
      calendar.containing(testToday),
      calendar,
    )).summary(testToday).spent;

    testWidgets('what waited is saved once the app opens, with Undo', (
      tester,
    ) async {
      quick.inbox.addAll({'a': chai(), 'b': chai('b')});
      await open(tester);
      expect(await spent(), 4000);
      expect(quick.inbox, isEmpty);
      expect(find.text('2 expenses added'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await spent(), 0);
    });

    testWidgets('a shared receipt gets the category of its name', (
      tester,
    ) async {
      SharedReceipt receipt(String id, String note, {bool isCard = false}) =>
          SharedReceipt(
            id: id,
            amount: 10000,
            note: note,
            isCardBill: isCard,
            day: testToday,
            at: 1,
          );
      // Put into another category by the user once.
      await store.addEntry(
        amount: 5000,
        day: testToday,
        calendar: calendar,
        categoryId: 'builtin-fun',
        note: 'Sunrise Sports',
      );
      quick.inbox.addAll({
        'a': receipt('a', 'Blue Lake Veterinary Hospital'),
        'b': receipt('b', 'Sunrise Sports'),
        'c': receipt('c', 'Card bill Example Bank', isCard: true),
        'd': receipt('d', 'Somebody'),
      });
      await open(tester);
      expect(quick.inbox, isEmpty);
      Future<String?> category(String id) async =>
          (await store.entry(id))!.categoryId;
      expect(await category('a'), 'builtin-health');
      expect(await category('b'), 'builtin-fun');
      expect(await category('c'), 'builtin-cardBill');
      expect(await category('d'), 'builtin-other');
      expect(await spent(), 45000);
    });

    testWidgets('the chosen currency counts, not that of the region', (
      tester,
    ) async {
      await settings.setCurrency('INR');
      quick.inbox.addAll({
        'a': SharedReceipt(
          id: 'a',
          amount: 45000,
          day: testToday,
          note: 'Sri Balaji Fruits',
          isCardBill: false,
          at: 5,
        ),
        'b': QuickEntry(
          id: 'b',
          amount: 2000,
          day: testToday,
          note: 'chai',
          categoryId: 'builtin-eatingOut',
          at: 6,
        ),
      });
      await open(tester, locale: const Locale('en', 'US'));
      expect(find.text('2 expenses added'), findsOneWidget);
      expect(await spent(), 47000);
      expect(await settings.currency(), 'INR');
    });

    group('a receipt and its bill', () {
      SharedReceipt receipt(String id, String note, {bool isCard = false}) =>
          SharedReceipt(
            id: id,
            amount: 210000,
            note: note,
            isCardBill: isCard,
            day: testToday,
            at: 1,
          );
      Future<String> bill(String name, {String category = 'builtin-home'}) =>
          store.addFixed(
            period: calendar.containing(testToday),
            calendar: calendar,
            name: name,
            planned: 200000,
            categoryId: category,
            dueDay: 20,
          );
      Future<FixedItemRow> item(String id) async =>
          (await store.fixedItem(id))!;

      testWidgets('one with the same name is ticked off, with what was paid', (
        tester,
      ) async {
        final power = await bill('Electricity');
        final card = await bill('My card', category: 'builtin-cardBill');
        final rent = await bill('Rent');
        quick.inbox.addAll({
          'a': receipt('a', 'Electricity bill'),
          'b': receipt('b', 'Card bill Example Bank', isCard: true),
        });
        await open(tester);
        expect(quick.inbox, isEmpty);
        expect((await item(power)).status, FixedStatus.paid);
        expect((await item(power)).actual, 210000);
        expect((await item(card)).status, FixedStatus.paid);
        expect((await item(rent)).status, FixedStatus.open);
        // They are bills, and no expenses besides.
        expect(await store.entry('a'), isNull);
        await tester.tap(find.text('Undo'));
        await tester.pumpAndSettle();
        expect((await item(power)).status, FixedStatus.open);
        // Whoever shares it again wants it back.
        quick.inbox['a'] = receipt('a', 'Electricity bill');
        leaveApp(tester);
        returnToApp(tester);
        await tester.pumpAndSettle();
        expect((await item(power)).status, FixedStatus.paid);
        expect(quick.knownIds, isEmpty);
        // And once more is nothing new.
        quick.inbox['a'] = receipt('a', 'Electricity bill');
        leaveApp(tester);
        returnToApp(tester);
        await tester.pumpAndSettle();
        expect(quick.knownIds, ['a']);
        expect(
          find.text('It was added before, so nothing changed.'),
          findsOneWidget,
        );
        expect(await store.entry('a'), isNull);
      });

      testWidgets('of two cards the one of the bank is ticked off', (
        tester,
      ) async {
        final hdfc = await bill('HDFC card', category: 'builtin-cardBill');
        final icici = await bill('ICICI card', category: 'builtin-cardBill');
        quick.inbox['a'] = receipt('a', 'Card bill HDFC Bank', isCard: true);
        await open(tester);
        expect((await item(hdfc)).actual, 210000);
        expect((await item(icici)).status, FixedStatus.open);
        expect(await store.entry('a'), isNull);
        // The only one that is still open is not that of any other bank.
        quick.inbox['b'] = SharedReceipt(
          id: 'b',
          amount: 50000,
          note: 'Card bill HDFC Bank',
          isCardBill: true,
          day: testToday,
          at: 2,
        );
        leaveApp(tester);
        returnToApp(tester);
        await tester.pumpAndSettle();
        expect((await item(icici)).status, FixedStatus.open);
        expect((await store.entry('b'))!.amount, 50000);
      });

      testWidgets('a bill that was ticked by hand is not paid twice', (
        tester,
      ) async {
        final power = await bill('Electricity bill');
        await store.markPaid(
          power,
          actual: 210000,
          paidAt: DateTime(2027, 4, 11, 12).millisecondsSinceEpoch,
        );
        quick.inbox['a'] = receipt('a', 'Electricity bill');
        await open(tester);
        expect(quick.knownIds, ['a']);
        expect(await store.entry('a'), isNull);
        expect(await spent(), 0);
      });

      testWidgets('one that was linked is ticked off the next time', (
        tester,
      ) async {
        final coaching = await bill('Coaching');
        final series = (await item(coaching)).seriesId;
        quick.inbox['a'] = receipt('a', 'Ravi Kumar');
        await open(tester);
        expect((await item(coaching)).status, FixedStatus.open);
        await reachAndTap(tester, find.text('Ravi Kumar'));
        await tester.tap(find.text('More'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Pays a bill'));
        await tester.pumpAndSettle();
        expect(find.textContaining('receipt of Ravi Kumar'), findsOneWidget);
        await tester.tap(find.text('Coaching, ₹2,000'));
        await tester.pumpAndSettle();
        expect((await item(coaching)).status, FixedStatus.paid);
        expect(await store.entry('a'), isNull);
        expect(await settings.payeeBills(), {'ravi kumar': series});

        await store.markOpen(coaching);
        quick.inbox['b'] = receipt('b', 'RAVI KUMAR');
        leaveApp(tester);
        returnToApp(tester);
        await tester.pumpAndSettle();
        expect((await item(coaching)).status, FixedStatus.paid);
        expect(await store.entry('b'), isNull);
      });
    });

    testWidgets('a receipt that was taken back can be shared again', (
      tester,
    ) async {
      SharedReceipt fruits({int at = 5}) => SharedReceipt(
        id: 'a',
        amount: 45000,
        day: testToday,
        note: 'Sri Balaji Fruits',
        isCardBill: false,
        at: at,
      );
      Future<void> share(SharedReceipt receipt) async {
        quick.inbox['a'] = receipt;
        leaveApp(tester);
        returnToApp(tester);
        await tester.pumpAndSettle();
        expect(quick.inbox, isEmpty);
      }

      final later = DateTime.now().millisecondsSinceEpoch + 60000;
      quick.inbox['a'] = fruits();
      await open(tester);
      expect(await spent(), 45000);
      await share(fruits(at: later));
      expect(await spent(), 45000);
      expect(quick.knownIds, ['a']);
      await store.deleteEntry('a');
      // One that was still waiting from before does not bring it back.
      await share(fruits());
      expect(await spent(), 0);
      await share(fruits(at: later));
      expect(await spent(), 45000);
      expect(find.text('1 expense added'), findsOneWidget);
    });

    testWidgets('one that comes again counts once', (tester) async {
      quick
        ..inbox['a'] = chai()
        ..forgetsDone = true;
      await open(tester);
      leaveApp(tester);
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect(quick.inbox, isNotEmpty);
      expect(await spent(), 2000);
    });

    testWidgets('one that is undone after the app has it is taken back', (
      tester,
    ) async {
      quick.inbox.addAll({'a': chai(), 'b': chai('b')});
      await open(tester);
      expect(await spent(), 4000);
      quick.undoLate('a');
      await tester.pumpAndSettle();
      expect(await spent(), 2000);
      expect(quick.undoneIds, isEmpty);
      // The message still offers Undo for both.
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await spent(), 0);
      expect(find.textContaining('could not'), findsNothing);
    });

    testWidgets('one that is undone on its way in is not said', (tester) async {
      quick.inbox['a'] = chai();
      quick.undoneIds.add('a');
      await open(tester);
      expect(await spent(), 0);
      expect(find.textContaining('from your home screen'), findsNothing);
    });

    testWidgets('several that came in behind another app are said together', (
      tester,
    ) async {
      await open(tester);
      leaveApp(tester);
      for (final id in ['a', 'b', 'c']) {
        quick.inbox[id] = chai(id);
        quick.tell();
        await tester.pump();
        await tester.pump();
      }
      // Undo in its notification, before the user is back.
      quick.undoLate('b');
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('added'), findsNothing);
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect(await spent(), 4000);
      expect(find.text('2 expenses added'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(await spent(), 0);
      // Said once.
      leaveApp(tester);
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect(find.textContaining('added'), findsNothing);
    });

    testWidgets('while locked an undo waits like everything else', (
      tester,
    ) async {
      await store.addOnce(chai(), calendar: calendar);
      quick.undoneIds.add('a');
      await open(tester, vault: await locked());
      expect(quick.undoneIds, ['a']);
      await typePin(tester, '135790');
      expect(await spent(), 0);
    });

    testWidgets('it is also looked at when the app comes back', (tester) async {
      await open(tester);
      leaveApp(tester);
      quick.inbox['a'] = chai();
      await tester.pump();
      expect(quick.inbox, isNotEmpty);
      returnToApp(tester);
      await tester.pumpAndSettle();
      expect(await spent(), 2000);
      expect(find.text('1 expense added'), findsOneWidget);
    });

    testWidgets('while the app is locked everything stays where it is', (
      tester,
    ) async {
      quick.inbox['a'] = chai();
      await open(tester, vault: await locked());
      expect(find.byType(LockScreen), findsOneWidget);
      expect((quick.inbox.length, quick.allowed), (1, 0));
      await typePin(tester, '135790');
      expect(quick.inbox, isEmpty);
      expect(await spent(), 2000);
    });

    testWidgets('nor is anything taken before the app is set up', (
      tester,
    ) async {
      quick.inbox['a'] = chai();
      await open(tester, isSetUp: false);
      expect(quick.inbox, isNotEmpty);
      expect(quick.settings, isNull);
    });

    testWidgets('one that cannot be read is said, and does not stay', (
      tester,
    ) async {
      quick.inbox.addAll({'x': null, 'a': chai()});
      await open(tester);
      expect(quick.inbox, isEmpty);
      expect(await spent(), 2000);
      expect(find.textContaining('could not be read'), findsOneWidget);
    });

    testWidgets('erasing everything takes it as well', (tester) async {
      await open(tester, home: ErasingHome(db));
      quick.inbox['a'] = chai();
      final erasing = ProviderScope.containerOf(
        tester.element(find.byType(MonthScreen)),
      ).read(openResultProvider.notifier).eraseEverything();
      await tester.pump();
      expect((quick.inbox.length, quick.settings), (0, null));
      await tester.pump(const Duration(seconds: 1));
      await erasing;
      await tester.pumpAndSettle();
      expect(quick.settings, isNull);
    });

    testWidgets('a usual one that waited for the PIN is added after it', (
      tester,
    ) async {
      quick.held = chai();
      widget.asked = AskedPage.addUsual;
      await open(tester, vault: await locked());
      expect(find.byType(LockScreen), findsOneWidget);
      expect(quick.held, isNotNull);
      await typePin(tester, '135790');
      expect(await spent(), 2000);
      expect(find.byType(EntrySheet), findsNothing);
      expect(find.text('1 expense added'), findsOneWidget);
    });

    testWidgets('the phone learns only what the sheet needs', (tester) async {
      await CategoryStore(db)
          .add(name: 'Secret hobby', icon: 'other', bucket: Bucket.want);
      await open(tester);
      final told = quick.settings!;
      expect(
        (told.currency, told.region, told.language),
        ('INR', 'en-IN', 'en'),
      );
      expect(told.withoutPin, isFalse);
      expect(told.builtIns, contains('transport'));
      // Those stand for something else than what was bought.
      expect(told.builtIns, isNot(contains('cash')));
      expect(jsonEncode(told.toJson()), isNot(contains('Secret')));
    });

    testWidgets('without a widget it learns nothing', (tester) async {
      widget.isUsed = false;
      await open(tester);
      expect((quick.settings, quick.allowed), (null, 0));
    });

    testWidgets('adding without the PIN is off, and only the owner allows it', (
      tester,
    ) async {
      await open(tester, vault: await locked());
      await typePin(tester, '135790');
      expect(quick.settings!.withoutPin, isFalse);
      await openMore(tester);
      await reachAndTap(tester, find.text('Widgets'));
      final row = find.text('Add without the PIN');
      await reachAndTap(tester, row);
      // Asked once more, and going back changes nothing.
      expect(quick.settings!.withoutPin, isFalse);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(quick.settings!.withoutPin, isFalse);
      await reachAndTap(tester, row);
      await typePin(tester, '135790');
      expect(quick.settings!.withoutPin, isTrue);
      // Taking it back needs no PIN.
      await reachAndTap(tester, row);
      expect(quick.settings!.withoutPin, isFalse);
    });

    testWidgets('a new lock starts without that permission', (tester) async {
      await settings.setAddWithoutPin(true);
      await open(tester, vault: await locked());
      await typePin(tester, '135790');
      expect(quick.settings!.withoutPin, isTrue);
      final lock = ProviderScope.containerOf(
        tester.element(find.byType(MonthScreen)),
      ).read(lockProvider.notifier);
      await lock.remove();
      await tester.pumpAndSettle();
      expect(
        await whilePumping(tester, settings.watchAddWithoutPin().first),
        isFalse,
      );
      await lock.setPin('246801');
      await tester.pumpAndSettle();
      expect(quick.settings!.withoutPin, isFalse);
    });

    testWidgets('usual expenses are on the widget only if wanted', (
      tester,
    ) async {
      await store.setSalary(
        6000000,
        period: calendar.containing(testToday),
        onlyThisMonth: false,
      );
      for (var i = 1; i <= 6; i++) {
        await store.addEntry(
          amount: 2000,
          day: testToday.addDays(-i),
          calendar: calendar,
          categoryId: 'builtin-eatingOut',
          note: 'chai',
        );
      }
      await settings.setHomeAmounts(true);
      await open(tester);
      expect(widget.notes, isNotNull);
      expect(widget.usual, isEmpty);
      await openMore(tester);
      await reachAndTap(tester, find.text('Widgets'));
      await reachAndTap(tester, find.text('Show what you buy often'));
      final usual = widget.usual.single;
      expect((usual.label, usual.text, usual.amount), ('Chai', '₹20', 2000));
      // The expense itself keeps the note as it was typed.
      expect(usual.note, 'chai');
      expect((usual.categoryId, usual.icon), ('builtin-eatingOut', 'fork'));
      expect(widget.addedWhat, '{} added');
      // The page shows the same.
      await reach(tester, find.text('Chai'));
      expect(find.text('Chai'), findsOneWidget);
      await settings.setHideAmounts(true);
      await tester.pumpAndSettle();
      expect((widget.notes, widget.usual.length), (null, 0));
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('the switches are accessible at $scale', (tester) async {
        final handle = tester.ensureSemantics();
        await settings.setHomeAmounts(true);
        await open(tester, vault: await locked(), textScale: scale);
        await typePin(tester, '135790');
        await openMore(tester);
        await reachAndTap(tester, find.text('Widgets'));
        tester.view.physicalSize = const Size(1080, 14000);
        await tester.pumpAndSettle();
        expect(find.text('Add without the PIN'), findsOneWidget);
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  group('the small sheet', () {
    late FakeHost host;

    setUp(() => host = FakeHost(usualSettings));

    Future<void> open(WidgetTester tester, {double textScale = 1}) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      tester.view
        ..physicalSize = const Size(1080, 2400)
        ..devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(QuickAddApp(host: host));
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String line) async {
      await tester.enterText(find.byType(TextField), line);
      await tester.pumpAndSettle();
    }

    bool canSave(WidgetTester tester) =>
        tester.widget<MainButton>(find.byType(MainButton)).onPressed != null;

    testWidgets('a category that was tapped on the widget is chosen', (
      tester,
    ) async {
      host.tapped = 'shopping';
      await open(tester);
      // Only the amount is missing, and other words do not change the choice.
      await type(tester, 'petrol 250');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final (entry, _) = host.added.single;
      expect((entry.amount, entry.categoryId), (25000, 'builtin-shopping'));
      // One that is gone since the widget was drawn is no choice.
      host = FakeHost(usualSettings)..tapped = 'gone';
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await type(tester, 'petrol 250');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(host.added.single.$1.categoryId, 'builtin-transport');
    });

    testWidgets('"petrol 500" gives the amount and the category', (
      tester,
    ) async {
      await open(tester);
      expect(canSave(tester), isFalse);
      await type(tester, 'petrol 500');
      expect(find.text('₹500'), findsOneWidget);
      expect(find.text('Transport, today'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      final (entry, said) = host.added.single;
      expect((entry.amount, entry.note), (50000, 'petrol'));
      expect(entry.categoryId, 'builtin-transport');
      expect(entry.day, Day.of(DateTime.now()));
      expect(said, 'petrol ₹500');
      expect(host.closed, 1);
    });

    testWidgets('a word it does not know is saved with its category', (
      tester,
    ) async {
      await open(tester);
      await type(tester, 'kunafa 240');
      expect(find.text('Tap its category to save it'), findsOneWidget);
      expect(canSave(tester), isFalse);
      await tester.tap(find.text('Eating out'));
      await tester.pumpAndSettle();
      expect(host.added.single.$1.categoryId, 'builtin-eatingOut');
    });

    testWidgets('another category can be chosen before saving', (tester) async {
      await open(tester);
      await type(tester, 'chai 20');
      await tester.tap(find.text('Groceries'));
      await tester.pumpAndSettle();
      expect(host.added, isEmpty);
      expect(find.text('Groceries, today'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(host.added.single.$1.categoryId, 'builtin-groceries');
    });

    testWidgets('without a clear amount nothing can be saved', (tester) async {
      await open(tester);
      for (final line in ['chai', 'chai 20 30', '']) {
        await type(tester, line);
        expect(canSave(tester), isFalse, reason: line);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();
      }
      await type(tester, 'chai 20 30');
      expect(find.textContaining('Which number is the amount'), findsOneWidget);
      expect(host.added, isEmpty);
    });

    testWidgets('a second try is the same expense', (tester) async {
      await open(tester);
      host.isAllowed = false;
      await type(tester, 'chai 20');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(host.closed, 0);
      expect(find.textContaining('could not be saved'), findsOneWidget);
      host.isAllowed = true;
      await tester.tap(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(host.added, hasLength(1));
    });

    testWidgets('where it may not add it closes by itself', (tester) async {
      host.given = null;
      await tester.pumpWidget(QuickAddApp(host: host));
      await tester.pumpAndSettle();
      expect(host.closed, 1);
      expect(find.byType(TextField), findsNothing);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('it is accessible at $scale', (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, textScale: scale);
        await type(tester, 'petrol 500');
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });
}
