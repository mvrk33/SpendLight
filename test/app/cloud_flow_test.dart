import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/cloud_rules.dart';
import 'package:spendlight/features/erase/erase_screen.dart';
import 'package:spendlight/features/files/cloud_screen.dart';
import 'package:spendlight/features/month/decisions.dart';
import 'package:spendlight/ui/page_start.dart';
import 'package:spendlight/state/cloud.dart';
import 'package:spendlight/state/files.dart';
import 'package:spendlight/state/lock.dart';

import '../data/cloud/fake_google.dart';
import '../data/memory_key_vault.dart';
import '../data/sample_data.dart';
import 'pump_app.dart';

const password = 'seven quiet lamps';

void main() {
  late FakeGoogle google;
  late Directory folder;

  setUp(() async {
    // Tests of pages are otherwise not allowed to connect to anything.
    HttpOverrides.global = null;
    google = await FakeGoogle.start();
    folder = Directory.systemTemp.createTempSync('spendlight_cloud');
  });
  tearDown(() async {
    await google.stop();
    folder.deleteSync(recursive: true);
  });

  Future<void> open(
    WidgetTester tester,
    AppDatabase db,
    MemoryKeyVault vault, {
    bool isSetUp = true,
    double textScale = 1,
    FakeGoogleAccount? account,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: !isSetUp),
    vault: vault,
    safetyFolder: folder,
    isSetUp: isSetUp,
    textScale: textScale,
    cloud: google.config,
    account: account,
  );

  /// Not while something is still going on: the test's clock would run ahead of
  /// the answer.
  bool shows(String text) =>
      find.textContaining(text).evaluate().isNotEmpty &&
      find.byType(WorkingSign).evaluate().isEmpty;

  /// Taps and waits for what Google answers.
  Future<void> tapFor(WidgetTester tester, String text, String until) async {
    final button = find.text(text);
    await tester.ensureVisible(button.last);
    await tester.pump();
    await tester.tap(button.last);
    await tester.pump();
    await settleForReal(tester, () => shows(until));
    expect(find.textContaining(until), findsWidgets);
    expect(find.textContaining('That did not work'), findsNothing);
  }

  /// Signs in where there is no backup yet, and chooses a password.
  Future<void> toPassword(WidgetTester tester) async {
    await tapFor(tester, 'Continue with Google', 'How should it open?');
    await reachAndTap(tester, find.text('Password'));
    await tapFor(tester, 'Continue', 'Choose a backup password');
  }

  Future<void> openCloud(WidgetTester tester, String row) async {
    await openMore(tester);
    await reachAndTap(tester, find.text('Backup and files'));
    await tester.ensureVisible(find.textContaining(row));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining(row));
    await tester.pump();
    // The page asks Google as soon as it is there.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await settleForReal(
      tester,
      () => find.byType(WorkingSign).evaluate().isEmpty,
    );
  }

  Future<void> turnOn(WidgetTester tester) async {
    await openCloud(tester, 'Turn on backup');
    await toPassword(tester);
    for (final field in [0, 1]) {
      await tester.enterText(find.byType(TextFormField).at(field), password);
    }
    await tapFor(tester, 'Turn on backup', 'Last backup');
  }

  /// A phone with sample data that has just made its first backup.
  Future<(AppDatabase, MemoryKeyVault)> backedUp(WidgetTester tester) async {
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await whilePumping(tester, fillSample(db));
    await open(tester, db, vault);
    await turnOn(tester);
    return (db, vault);
  }

  CloudState stateIn(MemoryKeyVault vault) => CloudState.fromStored(
    jsonDecode(utf8.decode(vault.secrets[CloudBackup.stateName]!)),
  );

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SpendlightApp)));

  Future<void> saveNow(WidgetTester tester) async {
    var isDone = false;
    unawaited(
      containerOf(tester)
          .read(cloudProvider.notifier)
          .save()
          .whenComplete(() => isDone = true),
    );
    await settleForReal(tester, () => isDone);
    expect(isDone, isTrue);
  }

  Iterable<String> slots() =>
      google.records.keys.where((k) => RegExp(r'slots/\d$').hasMatch(k));

  testWidgets('without settings in the build nothing is offered', (
    tester,
  ) async {
    await pumpApp(tester, await openedDatabase());
    await openMore(tester);
    await reachAndTap(tester, find.text('Backup and files'));
    await tester.tap(find.text('Not set up in this build of the app'));
    await tester.pumpAndSettle();
    expect(find.text('Backup file'), findsOneWidget);
    expect(google.seen, isEmpty);
  });

  testWidgets('turning it on asks for a good password and backs up', (
    tester,
  ) async {
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await whilePumping(tester, fillSample(db));
    final account = FakeGoogleAccount(null);
    await open(tester, db, vault, account: account);
    await openCloud(tester, 'Turn on backup');
    expect(google.seen, isEmpty);
    await expectAccessible(tester);

    await tapFor(tester, 'Continue with Google', 'Signing in was not finished');
    account.next = 'anu';
    await toPassword(tester);
    expect(find.text('anu@example.com'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '1234567890');
    await tapFor(tester, 'Turn on backup', 'not only numbers');
    expect(find.text('The two passwords are different'), findsOneWidget);
    expect(google.records, isEmpty);

    for (final field in [0, 1]) {
      await tester.enterText(find.byType(TextFormField).at(field), password);
    }
    await expectAccessible(tester);
    await tapFor(tester, 'Turn on backup', 'Last backup');
    expect(slots(), hasLength(1));
    expect(find.textContaining('2 months'), findsOneWidget);
    expect(google.sent.toString(), isNot(contains(password)));
    await expectAccessible(tester);

    // Settings says so too.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('Last backup'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining('Last backup'), findsWidgets);
  });

  testWidgets('a new phone gets everything back during setup', (tester) async {
    final (old, _) = await backedUp(tester);
    final expected = await whilePumping(tester, totals(old));
    await tester.pumpWidget(const SizedBox());

    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await open(tester, db, vault, isSetUp: false);
    // The first page leads to Google at once.
    await tapFor(tester, 'Continue with Google', 'Enter your backup password');
    await tester.enterText(find.byType(TextFormField), 'seven quiet lamp');
    await tapFor(tester, 'Continue', 'not the right backup password');
    await tester.enterText(find.byType(TextFormField), password);
    await tapFor(tester, 'Continue', '2 months');
    // It is only about getting data back here.
    expect(find.text('Back up now'), findsNothing);
    await tester.tap(find.textContaining('2 months'));
    await tester.pump();
    await settleForReal(tester, () => shows('In this backup'));
    expect(await db.select(db.entries).get(), isEmpty);
    await tester.tap(find.text('Restore'));
    await tester.pump();
    await settleForReal(tester, () => shows('Backup restored'));
    expect(find.text('Backup restored'), findsOneWidget);
    expect(await whilePumping(tester, totals(db)), expected);

    // This phone goes on from there without asking anything.
    expect(stateIn(vault).pause, isNull);
    await saveNow(tester);
    expect(stateIn(vault).pause, isNull);
    expect(slots(), hasLength(2));
    expect(find.text('Your backup needs your attention'), findsNothing);
  });

  testWidgets('someone without a backup is told so during setup', (
    tester,
  ) async {
    await open(tester, memoryDatabase(), MemoryKeyVault(), isSetUp: false);
    await reachAndTap(tester, find.text('I have a backup file'));
    await tester.tap(find.text('Get it from Google'));
    await tester.pumpAndSettle();
    await tapFor(
      tester,
      'Continue with Google',
      'There is no backup for this Google account',
    );
    expect(find.byType(TextFormField), findsNothing);
    await tapFor(tester, 'Use another account', 'Continue with Google');
  });

  testWidgets('a second phone chooses, and the first one is asked', (
    tester,
  ) async {
    final (firstDb, firstVault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());

    final db = memoryDatabase();
    await LedgerStore(db).addEntry(
      amount: 777700,
      day: testToday,
      calendar: MonthCalendar(const StartDay(1)),
      categoryId: 'builtin-fun',
      note: 'Only here',
    );
    google.now = google.now.add(const Duration(hours: 1));
    final vault = MemoryKeyVault();
    await open(tester, db, vault);
    await openCloud(tester, 'Turn on backup');
    await tapFor(tester, 'Continue with Google', 'Enter your backup password');
    await tester.enterText(find.byType(TextFormField), password);
    await tapFor(tester, 'Continue', 'already has backups');
    expect(slots(), hasLength(1));
    await expectAccessible(tester);
    await tapFor(tester, 'Keep what is on this phone', 'Back up now');
    expect(slots(), hasLength(2));
    expect(stateIn(vault).pause, isNull);
    await tester.pumpWidget(const SizedBox());

    // The first phone does not save over it, and says why on the first page.
    await open(tester, firstDb, firstVault);
    await saveNow(tester);
    expect(slots(), hasLength(2));
    await tester.tap(find.text('Your backup needs your attention'));
    await tester.pump();
    await settleForReal(tester, () => shows('1 expense'));
    expect(find.textContaining('not from this phone'), findsOneWidget);
    // Restores the one from the second phone, and can take it back.
    await tester.tap(find.textContaining('1 expense').first);
    await tester.pump();
    await settleForReal(tester, () => shows('On this phone now'));
    await tester.tap(find.text('Restore'));
    await tester.pump();
    await settleForReal(tester, () => shows('Backup restored'));
    expect(stateIn(firstVault).pause, isNull);
    expect(
      (await firstDb.select(firstDb.entries).get()).single.note,
      'Only here',
    );
    expect(folder.listSync(), hasLength(1));
  });

  testWidgets('backs up by itself, but only when something changed', (
    tester,
  ) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());

    /// As if this phone had last looked [ago].
    Future<int> openLater(Duration ago) async {
      final state = stateIn(vault);
      vault.secrets[CloudBackup.stateName] = Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            ...state.toStored(),
            'checkedAt': DateTime.now().subtract(ago).toIso8601String(),
          }),
        ),
      );
      google
        ..seen.clear()
        ..now = google.now.add(const Duration(days: 1));
      await open(tester, db, vault);
      await tester.pump(const Duration(seconds: 7));
      expect(google.seen, isEmpty);
      await tester.pump(const Duration(seconds: 2));
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      final writes = google.seen.where((s) => s.endsWith(':commit')).length;
      await tester.pumpWidget(const SizedBox());
      return writes;
    }

    expect(await openLater(const Duration(hours: 5)), 0);
    expect(google.seen, isEmpty);
    // It is time, but nothing is different.
    expect(await openLater(const Duration(days: 2)), 0);
    expect(google.seen, isNotEmpty);
    expect(await openLater(Duration.zero), 0);
    expect(google.seen, isEmpty);

    await LedgerStore(db).addEntry(
      amount: 5000,
      day: testToday,
      calendar: MonthCalendar(const StartDay(1)),
      categoryId: 'builtin-fun',
    );
    expect(await openLater(const Duration(days: 2)), 1);
    expect(slots(), hasLength(2));
  });

  testWidgets('a sign-in that ran out can be renewed', (tester) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    google.acceptsRefresh = false;
    await open(tester, db, vault);
    await saveNow(tester);
    await tester.tap(find.text('Your backup needs your attention'));
    await tester.pump();
    await settleForReal(tester, () => shows('sign in again'));
    await tapFor(tester, 'Sign in again', 'Back up now');
    expect(slots(), hasLength(2));
  });

  testWidgets('also while something else has to be decided', (tester) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final state = stateIn(vault);
    vault.secrets[CloudBackup.stateName] = Uint8List.fromList(
      utf8.encode(jsonEncode({...state.toStored(), 'pause': 'shrunk'})),
    );
    google.acceptsRefresh = false;
    await open(tester, db, vault);
    await tester.tap(find.text('Your backup needs your attention'));
    await tester.pump();
    await settleForReal(tester, () => shows('sign in again'));
    expect(find.textContaining('far fewer records'), findsOneWidget);
    await tapFor(tester, 'Sign in again', '2 months');
    expect(find.textContaining('far fewer records'), findsOneWidget);
    expect(find.text('Sign in again'), findsNothing);
    expect(slots(), hasLength(1));
  });

  testWidgets('undoing a restore asks before replacing the other phone', (
    tester,
  ) async {
    await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await open(tester, db, vault);
    await openCloud(tester, 'Turn on backup');
    await tapFor(tester, 'Continue with Google', 'Enter your backup password');
    await tester.enterText(find.byType(TextFormField), password);
    await tapFor(tester, 'Continue', 'already has backups');
    await tester.tap(find.textContaining('2 months'));
    await tester.pump();
    await settleForReal(tester, () => shows('On this phone now'));
    await tester.tap(find.text('Restore'));
    await tester.pump();
    await settleForReal(tester, () => shows('Nothing has changed since then'));
    expect(stateIn(vault).pause, isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    // The page looks for the copy again, among real files.
    await settleForReal(tester, () => shows('Undo the restore'));
    await reachAndTap(tester, find.text('Undo the restore'));
    await tester.tap(find.text('Undo the restore').last);
    await tester.pump();
    await settleForReal(tester, () => shows('Restore undone'));
    await settleForReal(tester, () => stateIn(vault).pause != null);
    expect(stateIn(vault).pause, CloudPause.otherPhone);
    expect(find.text('Your backup needs your attention'), findsOneWidget);
  });

  testWidgets('undoing a restore does not wait for Google', (tester) async {
    final (_, vault) = await backedUp(tester);
    final container = containerOf(tester);
    final found = await whilePumping(
      tester,
      container.read(backupStoreProvider).read(),
    );
    var isRestored = false;
    restore(
      container,
      found,
      hasData: true,
    ).then((_) => isRestored = true).ignore();
    await settleForReal(tester, () => isRestored);
    expect(isRestored, isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    google.isStuck = true;
    container.read(cloudProvider.notifier).save().ignore();
    await settleForReal(tester, () => shows('Undo the restore'));
    await reachAndTap(tester, find.text('Undo the restore'));
    await tester.tap(find.text('Undo the restore').last);
    await tester.pump();
    await settleForReal(tester, () => shows('Restore undone'));
    expect(find.text('Restore undone'), findsOneWidget);
    // The page looks again, among real files.
    await settleForReal(
      tester,
      () => find.text('Undo the restore').evaluate().isEmpty,
    );
    expect(find.text('Undo the restore'), findsNothing);
    expect(await vault.names(), isNot(contains(startsWith('safety_'))));
    google.isStuck = false;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });

  for (final hasBackup in [false, true]) {
    testWidgets('erasing leaves an account only with a backup, $hasBackup', (
      tester,
    ) async {
      if (hasBackup) {
        await backedUp(tester);
        await tester.pumpWidget(const SizedBox());
      }
      final account = FakeGoogleAccount();
      await open(tester, memoryDatabase(), MemoryKeyVault(), account: account);
      await openCloud(tester, 'Turn on backup');
      await tapFor(
        tester,
        'Continue with Google',
        hasBackup ? 'Enter your backup password' : 'How should it open?',
      );
      expect(google.people, ['anu']);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await reachAndTap(tester, find.text('Delete everything'));
      await tester.enterText(find.byType(TextField), 'DELETE');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Delete everything'));
      await tester.pump();
      await settleForReal(
        tester,
        () => find.byType(EraseScreen).evaluate().isEmpty,
      );
      expect(find.byType(EraseScreen), findsNothing);
      expect(google.people, hasBackup ? ['anu'] : isEmpty);
      expect(slots(), hasLength(hasBackup ? 1 : 0));
    });
  }

  testWidgets('a slow answer does not keep the page open', (tester) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    await open(tester, db, vault);
    await openMore(tester);
    await reachAndTap(tester, find.text('Backup and files'));
    google.isStuck = true;
    await tester.tap(find.textContaining('Last backup'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WorkingSign), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Backup file'), findsOneWidget);
    google.isStuck = false;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
  });

  testWidgets('password, turning off and deleting', (tester) async {
    final (_, vault) = await backedUp(tester);
    await reachAndTap(tester, find.text('Every week'));
    await settleForReal(tester, () => stateIn(vault).every == CloudEvery.week);
    await reachAndTap(tester, find.text('Change the backup password'));
    for (final field in [0, 1]) {
      await tester.enterText(
        find.byType(TextFormField).at(field),
        'another long password',
      );
    }
    await tester.tap(
      find.widgetWithText(FilledButton, 'Change the backup password'),
    );
    await tester.pump();
    await settleForReal(tester, () => shows('Backup password changed'));

    await reachAndTap(tester, find.text('Turn off on this phone'));
    await tapFor(tester, 'Turn off on this phone', 'Continue with Google');
    expect(await vault.names(), isNot(contains(startsWith('cloud'))));
    expect(slots(), hasLength(1));

    await tapFor(tester, 'Continue with Google', 'Enter your backup password');
    await tester.enterText(find.byType(TextFormField), 'another long password');
    await tapFor(tester, 'Continue', 'already has backups');
    await reachAndTap(tester, find.text('Delete the cloud backup'));
    await tapFor(tester, 'Delete the cloud backup', 'Continue with Google');
    expect(google.records, isEmpty);
    expect(google.seen, contains('accounts:delete'));
  });

  testWidgets('what went wrong further down is said where it can be seen', (
    tester,
  ) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final account = FakeGoogleAccount(null);
    await open(tester, db, vault, account: account);
    await openCloud(tester, 'Last backup');
    await reachAndTap(tester, find.text('Delete the cloud backup'));
    await tapFor(tester, 'Delete the cloud backup', 'was not finished');
    expect(
      find.textContaining('was not finished').hitTestable(),
      findsOneWidget,
    );
    expect(slots(), hasLength(1));
  });

  testWidgets(
    'Welcome asks Google once, and the page stays when nobody is chosen',
    (tester) async {
      final account = FakeGoogleAccount(null);
      var asked = 0;
      account.whileOpen = () async {
        asked++;
        // Google's page lies on top of the app.
        leaveApp(tester);
        await Future<void>.delayed(Duration.zero);
        returnToApp(tester);
      };
      await open(
        tester,
        memoryDatabase(),
        MemoryKeyVault(),
        isSetUp: false,
        account: account,
      );
      expect(asked, 0);
      await tapFor(tester, 'Continue with Google', 'was not finished');
      expect(asked, 1);
      expect(find.byType(CloudScreen), findsOneWidget);
      expect(find.text('Continue with Google').hitTestable(), findsOneWidget);

      // Coming back to the app, or turning the phone, does not ask again.
      leaveApp(tester);
      returnToApp(tester);
      tester.view.physicalSize = tester.view.physicalSize.flipped;
      await tester.pumpAndSettle();
      expect(asked, 1);

      account.next = 'anu';
      await tapFor(tester, 'Continue with Google', 'There is no backup');
      expect(asked, 2);

      // The questions come first, and then the backup begins.
      tester.view.physicalSize = tester.view.physicalSize.flipped;
      await tester.pumpAndSettle();
      await reachAndTap(tester, find.text('Start'));
      for (final button in ['Skip', 'Skip']) {
        await reachAndTap(tester, find.text(button));
      }
      await tester.tap(find.text('Not now'));
      await tester.pump();
      await settleForReal(
        tester,
        () => find.text('How should it open?').evaluate().isNotEmpty,
      );
      expect(find.text('How should it open?'), findsOneWidget);
      expect(asked, 2);
    },
  );

  testWidgets('a sign-in that breaks off is said in sight on a small phone', (
    tester,
  ) async {
    await pumpApp(
      tester,
      DatabaseOpened(memoryDatabase(), isNew: false),
      vault: MemoryKeyVault(),
      safetyFolder: folder,
      textScale: 2,
      size: const Size(320, 640) * 2.625,
      cloud: google.config,
      account: FakeGoogleAccount(null),
    );
    await openCloud(tester, 'Turn on backup');
    await tapFor(tester, 'Continue with Google', 'was not finished');
    final problem = find.textContaining('was not finished');
    expect(problem.hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(problem).dy,
      lessThan(tester.getTopLeft(find.text('Continue with Google')).dy),
    );
  });

  testWidgets('the app does not lock behind the page of Google', (
    tester,
  ) async {
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await quickLock(vault).setPin(
      '246813',
      const LockSettings(useBiometrics: false, delay: Duration.zero),
    );
    final account = FakeGoogleAccount();
    account.whileOpen = () async {
      leaveApp(tester);
      await Future<void>.delayed(Duration.zero);
      returnToApp(tester);
    };
    await open(tester, db, vault, account: account);
    await typePin(tester, '246813');
    await openMore(tester);
    await reachAndTap(tester, find.text('Backup and files'));
    await typePin(tester, '246813');
    await tester.tap(find.text('Turn on backup'));
    await tester.pumpAndSettle();
    await toPassword(tester);
  });

  group('without a backup, the Month screen', () {
    /// A phone that has been in use since [days] ago.
    Future<AppDatabase> usedFor(int days) async {
      final db = memoryDatabase();
      final april = MonthCalendar(const StartDay(1)).containing(testToday);
      await LedgerStore(db)
          .setSalary(6000000, period: april, onlyThisMonth: false);
      // The first bills come before any other question.
      await LedgerStore(db).startMonth(period: april, copy: const []);
      // After a week without an expense it would ask for the balance.
      await LedgerStore(db).addEntry(
        amount: 5000,
        day: testToday,
        calendar: MonthCalendar(const StartDay(1)),
        categoryId: 'builtin-fun',
      );
      await SettingsStore(db).beginBackupReminder(testToday.addDays(-days));
      return db;
    }

    final card = find.byType(NoBackupDecision);

    testWidgets('says so after a week, and only once', (tester) async {
      await open(tester, await usedFor(6), MemoryKeyVault());
      expect(card, findsNothing);
      await tester.pumpWidget(const SizedBox());

      final db = await usedFor(7);
      await open(tester, db, MemoryKeyVault());
      expect(card, findsOneWidget);
      expect(find.text('No backup yet'), findsOneWidget);
      await reachAndTap(
        tester,
        find.descendant(of: card, matching: find.text('Not now')),
      );
      expect(card, findsNothing);
      await tester.pumpWidget(const SizedBox());

      await open(tester, db, MemoryKeyVault());
      expect(card, findsNothing);
    });

    testWidgets('leads to it', (tester) async {
      await open(tester, await usedFor(7), MemoryKeyVault());
      await reachAndTap(tester, find.text('Back up with Google'));
      expect(find.byType(CloudScreen), findsOneWidget);
    });

    testWidgets('is quiet once there is one', (tester) async {
      final db = await usedFor(30);
      final vault = MemoryKeyVault();
      await open(tester, db, vault);
      expect(card, findsOneWidget);
      await turnOn(tester);
      await tester.pumpWidget(const SizedBox());

      await open(tester, db, vault);
      expect(find.text('Left to spend'), findsOneWidget);
      expect(card, findsNothing);
    });

    testWidgets('is quiet in a build that cannot make one', (tester) async {
      final db = await usedFor(30);
      await pumpApp(tester, DatabaseOpened(db, isNew: false));
      expect(card, findsNothing);
    });
  });

  testWidgets('everything fits with very large text', (tester) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    await open(tester, db, vault, textScale: 2);
    await openCloud(tester, 'Last backup');
    expect(find.textContaining('No connection'), findsNothing);
    await reachAndTap(tester, find.text('Change the backup password'));
    expect(tester.takeException(), isNull);
  });

  Future<FakeOpen> toErase(WidgetTester tester, MemoryKeyVault vault) async {
    final app = await pumpApp(
      tester,
      DatabaseOpened(memoryDatabase(), isNew: false),
      vault: vault,
      safetyFolder: folder,
      cloud: google.config,
    );
    await openCloud(tester, 'Turn on backup');
    await tapFor(tester, 'Continue with Google', 'How should it open?');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> tapErase(WidgetTester tester) async {
    expect(find.byType(EraseScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'DELETE');
    await tester.pump();
    google.isStuck = true;
    await tester.tap(find.widgetWithText(FilledButton, 'Delete everything'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> finish(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(seconds: 1));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
    }
  }

  testWidgets('erasing is not left halfway', (tester) async {
    final app = await toErase(tester, MemoryKeyVault());
    await reachAndTap(tester, find.text('Delete everything'));
    await tapErase(tester);
    await tester.binding.handlePopRoute();
    await finish(tester);
    final erasures = app.erasures;
    google.isStuck = false;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
    expect(erasures, 1);
  });

  testWidgets('erasing goes on when the app locks', (tester) async {
    final vault = MemoryKeyVault();
    final app = await toErase(tester, vault);
    await containerOf(tester)
        .read(lockProvider.notifier)
        .setPin(
          '135790',
          settings: const LockSettings(
            useBiometrics: false,
            delay: Duration.zero,
          ),
        );
    await tester.pumpAndSettle();
    await reachAndTap(tester, find.text('Delete everything'));
    await typePin(tester, '135790');
    await tapErase(tester);
    leaveApp(tester);
    await tester.pump();
    returnToApp(tester);
    await finish(tester);
    final erasures = app.erasures;
    google.isStuck = false;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
    expect(erasures, 1);
  });

  testWidgets('an undo is remembered when the app is closed meanwhile', (
    tester,
  ) async {
    await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await open(tester, db, vault);
    await openCloud(tester, 'Turn on backup');
    await tapFor(tester, 'Continue with Google', 'Enter your backup password');
    await tester.enterText(find.byType(TextFormField), password);
    await tapFor(tester, 'Continue', 'already has backups');
    await tester.tap(find.textContaining('2 months'));
    await tester.pump();
    await settleForReal(tester, () => shows('On this phone now'));
    await tester.tap(find.text('Restore'));
    await tester.pump();
    await settleForReal(tester, () => shows('Nothing has changed since then'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    await settleForReal(tester, () => shows('Undo the restore'));
    google.isStuck = true;
    containerOf(tester).read(cloudProvider.notifier).save().ignore();
    await reachAndTap(tester, find.text('Undo the restore'));
    await tester.tap(find.text('Undo the restore').last);
    await tester.pump();
    await settleForReal(tester, () => shows('Restore undone'));
    expect(find.text('Restore undone'), findsOneWidget);
    // The app is swiped away. Nothing in memory goes on.
    final kept = Map.of(vault.secrets);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
    google.isStuck = false;
    final later = MemoryKeyVault()..secrets.addAll(kept);
    await open(tester, db, later);
    await saveNow(tester);
    final (pause, count) = (stateIn(later).pause, slots().length);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 6));
    expect((pause, count), (CloudPause.otherPhone, 1));
  });
}
