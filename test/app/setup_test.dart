import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/backup/cloud/cloud_config.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/category_store.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/features/files/cloud_screen.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/nav_bar.dart';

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
    CloudConfig? cloud,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: true),
    vault: vault,
    isSetUp: isSetUp,
    textScale: textScale,
    cloud: cloud,
  );

  Future<void> begin(WidgetTester tester) async {
    await open(tester);
    await tester.tap(find.text('Start without an account'));
    await tester.pumpAndSettle();
  }

  testWidgets('each bill that is ticked gets what is typed next', (
    tester,
  ) async {
    await begin(tester);
    await tester.enterText(find.byType(TextFormField), '125000');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    for (final (bill, amount) in [('Rent', '25,000'), ('Internet', '999')]) {
      await reachAndTap(tester, find.text(bill));
      // Whatever has the keyboard, as when somebody types without looking.
      tester.testTextInput.enterText(amount);
      await tester.pumpAndSettle();
      tester.testTextInput.log.clear();
    }
    // It stays open from one to the next. Android can lose it otherwise.
    await reachAndTap(tester, find.text('Phone'));
    expect(
      tester.testTextInput.log.map((call) => call.method),
      isNot(contains('TextInput.hide')),
    );
    await reachAndTap(tester, find.text('Phone'));
    final typed = [
      for (final field in tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      ))
        field.controller!.text,
    ];
    expect(typed, ['25,000', '999']);
  });

  testWidgets('three steps lead to a real number', (tester) async {
    await begin(tester);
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

    // In the order of the list.
    await tester.enterText(find.byType(TextFormField).first, '18000');
    await tester.enterText(find.byType(TextFormField).last, '1000');
    await tester.pumpAndSettle();
    expect(find.text('Left to spend so far'), findsOneWidget);
    expect(find.text('₹41,000').hitTestable(), findsOneWidget);
    // Nothing is saved before the end.
    expect(await db.select(db.budgetMonths).get(), isEmpty);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.text('Left to spend'), findsOneWidget);
    expect(findLeft('₹41,000'), findsOneWidget);
    expect(vault.secrets, isEmpty);
  });

  testWidgets('the currency, the first day and due days are kept', (
    tester,
  ) async {
    await begin(tester);
    await tester.enterText(find.byType(TextFormField), '5000');
    // Once there is an amount it stays, so it is said before.
    const locked = 'Fixed once you have entered an amount';
    expect(find.text(locked), findsOneWidget);
    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();
    expect(find.text(locked), findsNWidgets(2));
    await tester.ensureVisible(find.text('USD'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();
    // What was typed stays, in the other currency.
    expect(find.text('5,000'), findsOneWidget);
    await tester.tap(find.text('Month starts on'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Day 25'));
    await tester.pumpAndSettle();
    expect(find.text('Day 25'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '1500');
    await tester.tap(find.text('Choose'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Day 5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    final settings = SettingsStore(db);
    expect(await settings.currency(), 'USD');
    expect((await settings.calendar()).current, const StartDay(25));
    final rent = await db.select(db.fixedItems).getSingle();
    expect((rent.planned, rent.dueDate?.day), (150000, 5));
  });

  testWidgets('a bill that is tapped can be typed at once, and taken off', (
    tester,
  ) async {
    await begin(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    tester.testTextInput.enterText('900');
    await tester.pump();
    expect(find.text('900'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
    await tester.tap(find.text('Rent'));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('the keyboard covers neither the field nor the button', (
    tester,
  ) async {
    await begin(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Phone'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 1100);
    await tester.pumpAndSettle();
    expect(find.text('Next').hitTestable(), findsOneWidget);
    expect(find.byType(TextFormField).hitTestable(), findsOneWidget);
    // In landscape there is only room for the field.
    tester.view
      ..physicalSize = const Size(2400, 1080)
      ..viewInsets = FakeViewPadding.zero;
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 560);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(TextFormField).hitTestable(), findsOneWidget);
  });

  testWidgets('a PIN chosen here locks the app next time', (tester) async {
    await begin(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Turn on the lock'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('0'), 100);
    await tester.pumpAndSettle();
    await typePin(tester, '4826');
    await typePin(tester, '4826');
    expect(find.text('Add salary'), findsOneWidget);
    expect(vault.secrets.keys, contains('lock'));

    await tester.pumpWidget(const SizedBox());
    await open(tester);
    expect(find.byType(LockScreen), findsOneWidget);
  });

  testWidgets('a second tap in the same place does not skip a step', (
    tester,
  ) async {
    await begin(tester);
    await tester.enterText(find.byType(TextFormField), '60000');
    for (final (button, step) in [
      ('Next', 'Step 2 of 3'),
      ('Skip', 'Last step'),
    ]) {
      final place = tester.getCenter(find.text(button));
      await tester.tapAt(place);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(place);
      await tester.pumpAndSettle();
      expect(find.text(step), findsOneWidget);
    }
    // Nothing was saved by the second tap either.
    expect(await SettingsStore(db).currency(), isNull);
  });

  testWidgets('an amount is marked again for another currency', (tester) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: true),
      vault: vault,
      isSetUp: false,
      locale: const Locale('en', 'US'),
    );
    await tester.tap(find.text('Start without an account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('INR'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '100000');
    expect(find.text('1,00,000'), findsOneWidget);
    await tester.tap(find.text('Currency'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('AED'));
    expect(find.text('100,000'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
  });

  group('when the phone ends the app halfway', () {
    /// Leaves the app, which is then started anew.
    Future<void> startAgain(WidgetTester tester) async {
      leaveApp(tester);
      await tester.pumpAndSettle();
      returnToApp(tester);
      await tester.pumpWidget(const SizedBox());
      await open(tester);
    }

    Future<Object?> draft(WidgetTester tester) =>
        whilePumping(tester, SettingsStore(db).setupDraft());

    testWidgets('what was typed is still there, but no PIN', (tester) async {
      await begin(tester);
      await tester.enterText(find.byType(TextFormField), '5000');
      await tester.tap(find.text('Currency'));
      await tester.pumpAndSettle();
      await reachAndTap(tester, find.text('USD'));
      await tester.tap(find.text('Month starts on'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Day 10'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rent'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '1500');
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Day 5'));
      await tester.pumpAndSettle();

      await startAgain(tester);
      expect(find.text('Step 2 of 3'), findsOneWidget);
      expect(find.text('1,500'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Turn on the lock'));
      await tester.pumpAndSettle();
      await typePin(tester, '135790');
      await startAgain(tester);
      expect(find.text('Last step'), findsOneWidget);
      expect('${await draft(tester)}', isNot(contains('135790')));
      // It is of use on this phone only.
      final copy = await whilePumping(tester, BackupStore(db).read());
      expect(
        copy.tables['settings']!.map((row) => row['key']),
        isNot(contains('setupDraft')),
      );

      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(findLeft(r'$3,500'), findsOneWidget);
      final settings = SettingsStore(db);
      expect((await settings.calendar()).current, const StartDay(10));
      final rent = await db.select(db.fixedItems).getSingle();
      expect(rent.dueDate?.day, 5);
      expect(await draft(tester), isNull);
      // Nor does it come back, as when the app goes away right then.
      await settings.setSetupDraft({'step': 1});
      expect(await draft(tester), isNull);
    });

    testWidgets('a draft that cannot be read is left out', (tester) async {
      await SettingsStore(db).setSetupDraft({
        'region': 'en_IN',
        'step': 2,
        'currency': 'INR',
        'startDay': 1,
        'salary': '5,000',
        'bills': 'none',
      });
      await begin(tester);
      expect(find.text('Step 1 of 3'), findsOneWidget);
      expect(find.text('5,000'), findsNothing);
    });

    testWidgets('nothing is kept when nothing was typed', (tester) async {
      await open(tester);
      leaveApp(tester);
      await tester.pumpAndSettle();
      expect(await draft(tester), isNull);
      returnToApp(tester);
    });
  });

  testWidgets('a keyboard stops once at each bill', (tester) async {
    await begin(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 20; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        primaryFocus!.context!.findAncestorWidgetOfExactType<CheckCircle>(),
        isNull,
      );
    }
  });

  testWidgets('of several bills without an amount the upper one is shown', (
    tester,
  ) async {
    await begin(tester);
    tester.view.physicalSize = const Size(945, 1680);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Help at home'));
    await reachAndTap(tester, find.text('Rent'));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Rent').hitTestable(), findsOneWidget);
  });

  group('in a build with a cloud', () {
    // Nothing here gets as far as asking it anything.
    const cloud = CloudConfig(projectId: 'demo', apiKey: 'a', webClientId: 'b');

    testWidgets('Google is offered first, and nobody needs it', (tester) async {
      await open(tester, cloud: cloud);
      expect(
        tester.getTopLeft(find.text('Continue with Google')).dy,
        lessThan(tester.getTopLeft(find.text('Start without an account')).dy),
      );
      expect(find.text('I have a backup file'), findsOneWidget);
      await tester.tap(find.text('Start without an account'));
      await tester.pumpAndSettle();
      for (final button in ['Skip', 'Skip', 'Not now']) {
        await reachAndTap(tester, find.text(button));
      }
      expect(find.byType(NavBar), findsOneWidget);
      expect(find.byType(CloudScreen), findsNothing);
      expect(await SettingsStore(db).currency(), 'INR');
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('everybody can use it at ${scale}x text', (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, cloud: cloud, textScale: scale);
        await expectAccessible(tester);
        handle.dispose();
      });
    }
  });

  testWidgets('without a cloud in the build there is no Google', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Continue with Google'), findsNothing);
    expect(find.text('Start without an account'), findsOneWidget);
    expect(find.text('I have a backup file'), findsOneWidget);
  });

  group('the lock is recommended', () {
    Future<FakeDevice> toLock(
      WidgetTester tester, {
      bool hasFinger = true,
    }) async {
      final device = FakeDevice()..biometrics = hasFinger;
      await pumpApp(
        tester,
        DatabaseOpened(db, isNew: true),
        vault: vault,
        isSetUp: false,
        device: device,
      );
      for (final button in ['Start without an account', 'Skip', 'Skip']) {
        await reachAndTap(tester, find.text(button));
      }
      expect(find.text('Protect your money'), findsOneWidget);
      return device;
    }

    List<bool> switches(WidgetTester tester) => [
      for (final one in tester.widgetList<Switch>(find.byType(Switch)))
        one.value,
    ];

    Future<LockSettings?> choose(WidgetTester tester) async {
      await tester.tap(find.text('Turn on the lock'));
      await tester.pumpAndSettle();
      await typePin(tester, '4826');
      await typePin(tester, '4826');
      expect(find.byType(NavBar), findsOneWidget);
      return quickLock(vault).settings();
    }

    testWidgets('with fingerprint and PIN on', (tester) async {
      await toLock(tester);
      expect(switches(tester), [true, true]);
      expect((await choose(tester))!.useBiometrics, isTrue);
    });

    testWidgets('and the fingerprint can stay out', (tester) async {
      await toLock(tester);
      await tester.tap(find.text('Fingerprint or face'));
      await tester.pumpAndSettle();
      expect(switches(tester), [false, true]);
      expect((await choose(tester))!.useBiometrics, isFalse);
    });

    testWidgets('but there is none without a PIN', (tester) async {
      await toLock(tester);
      await tester.tap(find.text('4-digit PIN'));
      await tester.pumpAndSettle();
      expect(switches(tester), [false, false]);
      await tester.tap(find.text('Turn on the lock'));
      await tester.pumpAndSettle();
      expect(find.text('Protect your money'), findsOneWidget);
      // One brings the other back.
      await tester.tap(find.text('Fingerprint or face'));
      await tester.pumpAndSettle();
      expect(switches(tester), [true, true]);
    });

    testWidgets('with the PIN alone where the phone has no sensor', (
      tester,
    ) async {
      await toLock(tester, hasFinger: false);
      expect(find.text('Fingerprint or face'), findsNothing);
      expect(switches(tester), [true]);
      expect((await choose(tester))!.useBiometrics, isFalse);
    });
  });

  testWidgets('no lock is left behind by a try that could not be saved', (
    tester,
  ) async {
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration(minutes: 1)),
    );
    await open(tester);
    await typePin(tester, '135790');
    await tester.tap(find.text('Start without an account'));
    await tester.pumpAndSettle();
    for (final button in ['Skip', 'Skip', 'Not now']) {
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
    }
    expect(find.byType(NavBar), findsOneWidget);
    expect(await quickLock(vault).settings(), isNull);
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
      await openMore(tester);
      await reachAndTap(tester, find.text('Categories'));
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
      expect((await store.entry(id))!.categoryId, 'builtin-other');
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
      await tester.ensureVisible(find.text('Transport').last);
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
      await reachAndTap(tester, find.text('Start without an account'));
      await expectAccessible(tester);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await reachAndTap(tester, find.text('Rent'));
      await expectAccessible(tester);
      await reachAndTap(tester, find.text('Choose'));
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await reachAndTap(tester, find.text('Rent'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      await expectAccessible(tester);
      await reachAndTap(tester, find.text('Turn on the lock'));
      await expectAccessible(tester);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await reachAndTap(tester, find.text('Not now'));
      await openMore(tester);
      await reachAndTap(tester, find.text('Categories'));
      await expectAccessible(tester);
      await reachAndTap(tester, find.text('Groceries'));
      await expectAccessible(tester);
      handle.dispose();
    });
  }

  testWidgets('back returns to the step before, not out of the app', (
    tester,
  ) async {
    await begin(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Know what is left'), findsOneWidget);
  });

  testWidgets('a bill without an amount is noticed when scrolled away', (
    tester,
  ) async {
    await begin(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    for (final bill in [
      'Rent', 'Home loan EMI', 'Electricity', 'Water', 'Internet', 'Phone', //
      'Insurance', 'School fees', 'Family support', 'Loan or EMI',
      'Subscriptions', 'Help at home',
    ]) {
      await tester.ensureVisible(find.text(bill));
      await tester.pumpAndSettle();
      await tester.tap(find.text(bill));
      await tester.pumpAndSettle();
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
    await tester.tap(find.text('Add a bill'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Rent');
    await tester.enterText(find.byType(TextFormField).at(1), '8000');
    await reachAndTap(tester, find.text('Save'));
    final bill = await db.select(db.fixedItems).getSingle();
    expect(bill.categoryId, 'builtin-groceries');
  });
}
