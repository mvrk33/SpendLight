import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/features/month/month_screen.dart';
import 'package:spendlight/features/files/cloud_screen.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/backup/cloud/cloud_api.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/backup/sealed_box.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/state/cloud.dart';
import 'package:spendlight/ui/page_start.dart';

import '../data/cloud/fake_google.dart';
import '../data/memory_key_vault.dart';
import '../data/sample_data.dart';
import 'pump_app.dart';

const password = 'seven quiet lamps';

/// Not what stands on the keys in any order, so that it is allowed.
const pin = '4071';
const otherPin = '8302';

void main() {
  late FakeGoogle google;
  late Directory folder;

  setUp(() async {
    HttpOverrides.global = null;
    google = await FakeGoogle.start();
    folder = Directory.systemTemp.createTempSync('spendlight_pin');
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
    Size size = const Size(1080, 2400),
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: !isSetUp),
    vault: vault,
    safetyFolder: folder,
    isSetUp: isSetUp,
    textScale: textScale,
    size: size,
    cloud: google.config,
  );

  bool isIdle() => find.byType(WorkingSign).evaluate().isEmpty;
  bool shows(String text) =>
      find.textContaining(text).evaluate().isNotEmpty && isIdle();

  Future<void> waitFor(WidgetTester tester, String text) async {
    await settleForReal(tester, () => shows(text));
    expect(find.textContaining(text), findsWidgets);
  }

  Future<void> tapFor(WidgetTester tester, String text, String until) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pump();
    await waitFor(tester, until);
  }

  Future<void> openCloud(WidgetTester tester) async {
    await openMore(tester);
    await tester.ensureVisible(find.text('Google backup'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Google backup'));
    // The page asks Google as soon as it is there.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await settleForReal(tester, isIdle);
  }

  /// Types it without waiting for what the page does then.
  Future<void> type(WidgetTester tester, String digits) async {
    for (final digit in digits.split('')) {
      final key = find.widgetWithText(InkWell, digit);
      await tester.ensureVisible(key);
      await tester.tap(key);
      await tester.pump();
    }
  }

  Future<void> choosePin(
    WidgetTester tester,
    String digits,
    String until,
  ) async {
    await typePin(tester, digits);
    expect(find.text('Enter it once more'), findsOneWidget);
    await type(tester, digits);
    await waitFor(tester, until);
  }

  Future<(AppDatabase, MemoryKeyVault)> backedUp(WidgetTester tester) async {
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await whilePumping(tester, fillSample(db));
    await open(tester, db, vault);
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'How should it open?');
    await reachAndTap(tester, find.text('Continue'));
    await choosePin(tester, pin, 'Last backup');
    return (db, vault);
  }

  CloudGuard guardIn(MemoryKeyVault vault) => CloudState.fromStored(
    jsonDecode(utf8.decode(vault.secrets[CloudBackup.stateName]!)),
  ).guard;

  /// Another phone, without its pages.
  Future<CloudBackup> other(WidgetTester tester) async {
    final backup = CloudBackup(
      google.config,
      MemoryKeyVault(),
      cost: const PasswordCost(memoryKib: 64, passes: 1),
    );
    addTearDown(backup.close);
    await tester.runAsync(() => backup.signIn('anu'));
    return backup;
  }

  testWidgets('a PIN is the first choice, and turns the backup on', (
    tester,
  ) async {
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await whilePumping(tester, fillSample(db));
    await open(tester, db, vault);
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'How should it open?');
    // Said before the choice.
    expect(find.textContaining('could in theory open it'), findsOneWidget);
    expect(
      find.textContaining('Update Spendlight on your other phones'),
      findsOneWidget,
    );
    await expectAccessible(tester);
    await reachAndTap(tester, find.text('Continue'));
    await expectAccessible(tester);
    await typePin(tester, '1987');
    expect(find.textContaining('easy to guess'), findsOneWidget);
    await choosePin(tester, pin, 'Last backup');
    expect(guardIn(vault).hasPin, isTrue);
    expect(find.text('Change PIN'), findsOneWidget);
    expect(find.text('Backup PIN'), findsOneWidget);
    expect(vault.secrets.keys, isNot(contains('cloud_pin_note')));
    await expectAccessible(tester);
  });

  testWidgets('after the first questions and the PIN comes the app', (
    tester,
  ) async {
    final vault = MemoryKeyVault();
    await open(tester, memoryDatabase(), vault, isSetUp: false);
    await tapFor(tester, 'Continue with Google', 'No backup here yet');
    // In the middle of the page, not at its top.
    expect(
      tester.getCenter(find.text('No backup here yet')).dy,
      greaterThan(
        tester.view.physicalSize.height / tester.view.devicePixelRatio * 0.3,
      ),
    );
    await expectAccessible(tester);
    await reachAndTap(tester, find.text('Start'));
    for (final button in ['Skip', 'Skip']) {
      await reachAndTap(tester, find.text(button));
      await tester.pumpAndSettle();
    }
    await tapFor(tester, 'Not now', 'How should it open?');
    await reachAndTap(tester, find.text('Continue'));
    await choosePin(tester, pin, 'Backup is on');
    await tester.pumpAndSettle();
    expect(find.byType(CloudScreen), findsNothing);
    expect(find.byType(MonthScreen), findsOneWidget);
    expect(guardIn(vault).hasPin, isTrue);
  });

  testWidgets('with the old rules only a password is offered', (tester) async {
    google.knowsPins = false;
    final db = memoryDatabase();
    await whilePumping(tester, fillSample(db));
    await open(tester, db, MemoryKeyVault());
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'Choose a backup password');
    for (final field in [0, 1]) {
      await tester.enterText(find.byType(TextFormField).at(field), password);
    }
    await tapFor(tester, 'Turn on backup', 'Last backup');
    await tapFor(tester, 'How it opens', 'Only a password is possible');
  });

  testWidgets('back from the password leads to the choice', (tester) async {
    await open(tester, memoryDatabase(), MemoryKeyVault());
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'How should it open?');
    await reachAndTap(tester, find.text('Password'));
    await tapFor(tester, 'Continue', 'Choose a backup password');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('How should it open?'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('How should it open?'), findsNothing);
  });

  testWidgets('a new phone gets everything back with the digits', (
    tester,
  ) async {
    final (old, _) = await backedUp(tester);
    final expected = await whilePumping(tester, totals(old));
    await tester.pumpWidget(const SizedBox());

    final db = memoryDatabase();
    await open(tester, db, MemoryKeyVault(), isSetUp: false);
    await tapFor(tester, 'Continue with Google', 'Your backup PIN');
    expect(find.text('anu@example.com'), findsOneWidget);
    expect(find.textContaining('The 4 digits'), findsOneWidget);
    await expectAccessible(tester);
    await type(tester, '1111');
    await waitFor(tester, 'Wrong PIN. 9 tries left before a pause');
    await type(tester, pin);
    await waitFor(tester, '2 months');
    await tester.tap(find.textContaining('2 months'));
    await tester.pump();
    await waitFor(tester, 'In this backup');
    await tapFor(tester, 'Restore', 'Backup restored');
    expect(await whilePumping(tester, totals(db)), expected);
  });

  testWidgets('waiting after wrong PINs is said in words', (tester) async {
    await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final another = await other(tester);
    for (var i = 0; i < 9; i++) {
      await tester.runAsync(() => another.unlockWithPin('1111'));
    }
    await open(tester, memoryDatabase(), MemoryKeyVault());
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'Your backup PIN');
    await type(tester, '1111');
    await waitFor(tester, 'Try again in 24 hours');
    google.now = google.now.add(const Duration(hours: 22, minutes: 30));
    await type(tester, pin);
    await waitFor(tester, 'Try again in 2 hours');
    google.now = google.now.add(const Duration(hours: 2));
    await type(tester, pin);
    await waitFor(tester, 'already has backups');
  });

  testWidgets('another phone that is just opening it is waited for', (
    tester,
  ) async {
    await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    await open(tester, memoryDatabase(), MemoryKeyVault());
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'Your backup PIN');
    // Its answer was right, and then its connection broke.
    final another = await other(tester);
    await tester.runAsync(() async {
      google.afterCommit = () => google.losesReads = 3;
      await expectLater(
        another.unlockWithPin(pin),
        throwsA(isA<CloudException>()),
      );
    });
    google.now = google.now.add(const Duration(seconds: 117));
    for (var time = 1; time <= 3; time++) {
      await type(tester, pin);
      await waitFor(tester, 'Another phone');
      if (time == 3) break;
      expect(find.textContaining('Wait 0:0'), findsOneWidget);
      // No key can be pressed meanwhile. The wait is over by itself.
      for (
        var i = 0;
        i < 300 && find.textContaining('Wait 0:0').evaluate().isNotEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 20));
      }
      expect(find.textContaining('Another phone'), findsNothing);
    }
    expect(find.textContaining('keeps trying'), findsOneWidget);
    await tester.pump(const Duration(minutes: 3));
    expect(find.textContaining('keeps trying'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a forgotten PIN is replaced after three days', (tester) async {
    await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await open(tester, db, vault);
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'Your backup PIN');
    await tapFor(tester, 'Forgot PIN?', 'You have no phone with it');
    expect(
      find.textContaining('Settings, Google backup, Change PIN'),
      findsOneWidget,
    );
    await expectAccessible(tester);
    await tapFor(tester, 'Ask for a new PIN', 'You asked for a new PIN');
    expect(find.text('Choose a new PIN'), findsNothing);
    expect(find.text('Ask for a new PIN'), findsNothing);
    await tester.pageBack();
    await tester.pump();
    await waitFor(tester, 'Your backup PIN');
    await tester.pumpWidget(const SizedBox());

    // Three days later, with the app opened again.
    google.now = google.now.add(const Duration(days: 3));
    await open(tester, db, vault);
    await openCloud(tester);
    await waitFor(tester, 'Your backup PIN');
    await tapFor(tester, 'You asked for a new PIN', 'The 3 days are over');
    await tester.tap(find.text('Choose a new PIN'));
    await tester.pump();
    // The page below is still busy while it asks.
    await settleForReal(
      tester,
      () => find.text('Is this your backup?').evaluate().isNotEmpty,
    );
    expect(find.textContaining('2 months'), findsOneWidget);
    await expectAccessible(tester);
    await tester.tap(find.text('Yes, it is mine'));
    await tester.pumpAndSettle();
    await choosePin(tester, otherPin, 'already has backups');
    expect(guardIn(vault).hasPin, isTrue);

    final third = await other(tester);
    final answer = await tester.runAsync(() => third.unlockWithPin(otherPin));
    expect(answer, isA<RightPin>());
  });

  testWidgets('what is not theirs is not kept', (tester) async {
    await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await open(tester, db, vault);
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'Your backup PIN');
    await tapFor(tester, 'Forgot PIN?', 'You have no phone with it');
    await tapFor(tester, 'Ask for a new PIN', 'You asked for a new PIN');
    google.now = google.now.add(const Duration(days: 3));
    await tester.pageBack();
    await tester.pump();
    await waitFor(tester, 'Your backup PIN');
    await tapFor(tester, 'You asked for a new PIN', 'The 3 days are over');
    await tester.tap(find.text('Choose a new PIN'));
    await tester.pump();
    await settleForReal(
      tester,
      () => find.text('Is this your backup?').evaluate().isNotEmpty,
    );
    await tester.tap(find.text('No, it is not'));
    await tester.pump();
    await waitFor(tester, 'The 3 days are over');
    expect(vault.secrets.keys, isNot(contains(CloudBackup.keyName)));
    // It can be deleted from here, as with a forgotten password.
    await reachAndTap(tester, find.text('Delete the cloud backup'));
    await tapFor(tester, 'Delete the cloud backup', 'Continue with Google');
    expect(google.records, isEmpty);
  });

  testWidgets('a phone with the backup says so and stops it', (tester) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final another = await other(tester);
    await tester.runAsync(() async {
      await another.unlockWithPin('1111');
      await another.askForReset();
    });
    await quickLock(vault).setPin(
      '135790',
      const LockSettings(useBiometrics: false, delay: Duration(minutes: 1)),
    );
    await open(tester, db, vault);
    await typePin(tester, '135790');
    // By itself, some seconds after the app was opened.
    await tester.pump(const Duration(seconds: 9));
    await waitFor(tester, 'Your backup needs your attention');
    await tester.tap(find.text('Your backup needs your attention'));
    await tester.pumpAndSettle();
    await type(tester, '135790');
    await waitFor(tester, 'Somebody asked for a new backup PIN');
    expect(find.text('1 wrong PIN was entered'), findsOneWidget);
    await expectAccessible(tester);
    await reachAndTap(tester, find.text('Stop it'));
    await type(tester, '135790');
    await waitFor(tester, 'Stopped');
    expect(find.text('Somebody asked for a new backup PIN'), findsNothing);
    final way = await tester.runAsync(another.way);
    expect(way!.reset.state, PinResetState.stopped);
  });

  testWidgets('it changes between a PIN and a password', (tester) async {
    final (_, vault) = await backedUp(tester);
    await reachAndTap(tester, find.text('Change PIN'));
    await choosePin(tester, otherPin, 'Backup PIN set');
    await reachAndTap(tester, find.text('How it opens'));
    await reachAndTap(tester, find.text('Password'));
    await reachAndTap(tester, find.text('Continue'));
    for (final field in [0, 1]) {
      await tester.enterText(find.byType(TextFormField).at(field), password);
    }
    await tapFor(tester, 'Change the backup password', 'password changed');
    expect(guardIn(vault).lock, isEmpty);
    expect(find.text('Change PIN'), findsNothing);
    await tester.pumpAndSettle();
    await tapFor(tester, 'How it opens', 'How should it open?');
    await reachAndTap(tester, find.text('4-digit PIN'));
    await reachAndTap(tester, find.text('Continue'));
    await choosePin(tester, pin, 'Backup PIN set');
    expect(guardIn(vault).hasPin, isTrue);
  });

  testWidgets('a change on another phone is asked about', (tester) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    final another = await other(tester);
    await tester.runAsync(() async {
      await another.unlockWithPin(pin);
      await another.changePassword(password);
    });
    await open(tester, db, vault);
    await openCloud(tester);
    await waitFor(tester, 'The backup opens in another way now');
    await tapFor(tester, 'Yes, that was me', 'Change the backup password');
    expect(find.text('The backup opens in another way now'), findsNothing);
    expect(guardIn(vault).other, isNull);
  });

  testWidgets('a lock of somebody else is taken away after a question', (
    tester,
  ) async {
    final (db, vault) = await backedUp(tester);
    await tester.pumpWidget(const SizedBox());
    // The proof is not that of the key.
    final lock = google.records.keys.singleWhere(
      (name) => RegExp(r'locks/[0-9a-f]+$').hasMatch(name),
    );
    google.records[lock] = (
      fields: {
        ...google.records[lock]!.fields,
        'proof': {'stringValue': 'a' * 64},
      },
      version: 'x',
    );
    await open(tester, db, vault);
    await openCloud(tester);
    await reachAndTap(tester, find.text('Change PIN'));
    await typePin(tester, otherPin);
    await type(tester, otherPin);
    // The page behind the question is still at work.
    for (
      var i = 0;
      i < 200 && find.textContaining('without the key').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Take the other lock away').last);
    await tester.pump();
    await waitFor(tester, 'Backup PIN set');
    final another = await other(tester);
    final answer = await tester.runAsync(() => another.unlockWithPin(otherPin));
    expect(answer, isA<RightPin>());
  });

  testWidgets('a PIN that could not be checked is checked later', (
    tester,
  ) async {
    final (_, vault) = await backedUp(tester);
    await reachAndTap(tester, find.text('Change PIN'));
    google.afterCommit = () => google.losesReads = 3;
    await typePin(tester, otherPin);
    await type(tester, otherPin);
    await waitFor(tester, 'Your new PIN is not checked yet');
    expect(vault.secrets.keys, contains('cloud_pin_note'));
    google.losesReads = 0;
    await tapFor(tester, 'Check now', 'Last backup');
    expect(find.text('Your new PIN is not checked yet'), findsNothing);
    expect(vault.secrets.keys, isNot(contains('cloud_pin_note')));
  });

  testWidgets('it all fits on a small phone with large text', (tester) async {
    const small = Size(840, 1680);
    final db = memoryDatabase();
    final vault = MemoryKeyVault();
    await open(tester, db, vault, textScale: 2, size: small);
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'How should it open?');
    await reachAndTap(tester, find.text('Continue'));
    expect(tester.takeException(), isNull);
    await typePin(tester, pin);
    await type(tester, pin);
    await waitFor(tester, 'Last backup');
    final another = await other(tester);
    await tester.runAsync(another.askForReset);
    await ProviderScope.containerOf(tester.element(find.byType(SpendlightApp)))
        .read(cloudProvider.notifier)
        .watch()
        .ignoreAnd(tester);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await open(
      tester,
      memoryDatabase(),
      MemoryKeyVault(),
      textScale: 2,
      size: small,
    );
    await openCloud(tester);
    await tapFor(tester, 'Continue with Google', 'Your backup PIN');
    await tapFor(tester, 'Forgot PIN?', 'You have no phone with it');
    await tapFor(tester, 'Ask for a new PIN', 'already waiting');
    expect(tester.takeException(), isNull);
    await expectAccessible(tester);
  });
}

extension on Future<void> {
  Future<void> ignoreAnd(WidgetTester tester) async {
    var isDone = false;
    unawaited(whenComplete(() => isDone = true));
    await settleForReal(tester, () => isDone);
  }
}
