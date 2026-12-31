import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/backup/cloud/cloud_config.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/home_widget/home_widget.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/about.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/updates.dart';
import 'package:spendlight/features/settings/update_card.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/state/updates.dart';

import 'package:spendlight/ui/suggestion_card.dart';

import '../data/memory_key_vault.dart';
import '../data/updates/fake_github.dart';
import '../data/updates/fake_installer.dart';
import '../data/updates/fake_updates.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

const waiting = 'Version 9.0.0 is here';
const found = 'Spendlight 9.0.0';
const justNow = 'JUST UPDATED';
const pin = '135790';

/// Nothing answers there.
const _cloud = CloudConfig(
  projectId: 'demo',
  apiKey: 'key',
  webClientId: 'web',
  auth: 'http://localhost:9',
  token: 'http://localhost:9',
  firestore: 'http://localhost:9',
);

/// The large card about a new version: when it comes by itself, and how it goes
/// from the offer to the install.
void main() {
  late AppDatabase db;
  late SettingsStore settings;
  late LedgerStore store;
  late FakeInstaller phone;
  late FakeUpdateDownload download;
  late FakeUpdateFeed feed;
  late FakeReminders reminders;
  late FakeHomeWidget homeWidget;
  late MemoryKeyVault vault;
  late DateTime now;
  CloudConfig? cloud;

  Map<String, Object?> release(String version, {String? notes}) => releaseJson(
    version,
    changeAsset: (asset) => asset['size'] = 24868490,
    change: (release) => release['body'] =
        notes ?? '## New\n- **One thing.** It is better.\n- Another',
  );

  /// As if the app had found [version] before it was closed.
  Future<void> remember(String version, {String? notes}) =>
      settings.changeUpdateMemory(
        (_) => UpdateMemory(
          lookedAt: now,
          triedAt: now,
          found: release(version, notes: notes),
        ),
      );

  /// Something that was paid three months in a row, so that Month asks whether
  /// it is a bill. That can stay there for weeks.
  Future<void> suggest() async {
    for (final month in [2, 3, 4]) {
      await store.addEntry(
        amount: 245000,
        day: Day(2027, month, 3),
        calendar: calendar,
        categoryId: 'builtin-groceries',
        note: 'Monthly shop',
      );
    }
    final data = await store.month(april, calendar);
    if (data.undecidedCarry(testToday) case final left?) {
      await store.decideCarry(
        april,
        decidedOn: left,
        carryIn: 0,
        today: testToday,
      );
    }
  }

  setUp(() async {
    db = memoryDatabase();
    settings = SettingsStore(db);
    store = LedgerStore(db);
    phone = FakeInstaller(
      Directory.systemTemp.createTempSync('spendlight_updates').path,
    );
    download = FakeUpdateDownload();
    // What was remembered has to do.
    feed = FakeUpdateFeed()..problem = UpdateProblem.offline;
    reminders = FakeReminders();
    homeWidget = FakeHomeWidget();
    vault = MemoryKeyVault();
    cloud = null;
    now = DateTime(2027, 4, 12, 9);
    await store.setSalary(6000000, period: april, onlyThisMonth: false);
    await store.addFixed(
      period: april,
      calendar: calendar,
      name: 'Rent',
      planned: 3000000,
      categoryId: 'builtin-utilities',
    );
    // Nothing was added for days, which is a question of its own.
    await settings.declineCheck(testToday);
    await settings.setUpdates(true);
    await remember('9.0.0');
  });
  tearDown(() => Directory(phone.folder).deleteSync(recursive: true));

  Future<void> open(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(1080, 2400),
    bool isSetUp = true,
  }) => pumpApp(
    tester,
    DatabaseOpened(db, isNew: false),
    installer: phone,
    updateFeed: feed,
    updateDownload: download,
    reminders: reminders,
    homeWidget: homeWidget,
    clock: () => now,
    vault: vault,
    cloud: cloud,
    textScale: textScale,
    size: size,
    isSetUp: isSetUp,
  );

  final card = find.byType(UpdateCardScreen);

  /// Long enough for the card to come, and to be ready for a tap.
  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 750));
      await tester.pumpAndSettle();
    }
  }

  Future<void> openCard(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(1080, 2400),
  }) async {
    await open(tester, textScale: textScale, size: size);
    await wait(tester);
    expect(card, findsOneWidget);
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SpendlightApp)));

  UpdatesState stateOf(WidgetTester tester) =>
      containerOf(tester).read(updatesProvider);

  GoRouter routerOf(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(Scaffold, skipOffstage: false).first),
  );

  Iterable<String> installs() =>
      phone.calls.where((call) => call.startsWith('install'));

  void reopen(WidgetTester tester) {
    leaveApp(tester);
    returnToApp(tester);
  }

  final version = AppVersion.tryParse('9.0.0')!;

  group('by itself', () {
    testWidgets('it comes once for each version', (tester) async {
      await openCard(tester);
      expect(find.text('NEW VERSION'), findsOneWidget);
      expect(find.text(found), findsOneWidget);
      expect(find.text('You have $appVersion · 25\u00A0MB'), findsOneWidget);
      expect(find.text('One thing. It is better.'), findsOneWidget);
      expect(download.fetched, 0);

      // Closed without an answer. The small card on the page goes on.
      await tester.tapAt(const Offset(10, 60));
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(find.text(waiting), findsOneWidget);
      reopen(tester);
      await wait(tester);
      expect(card, findsNothing);

      // Nor when the app is started again, but for the next one it does.
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await wait(tester);
      expect(card, findsNothing);
      await tester.pumpWidget(const SizedBox());
      await settings.changeUpdateMemory(
        (memory) => UpdateMemory(
          lookedAt: now,
          triedAt: now,
          offered: memory.offered,
          found: release('9.1.0'),
        ),
      );
      await open(tester);
      await wait(tester);
      expect(find.text('Spendlight 9.1.0'), findsOneWidget);
    });

    testWidgets('ignores what was tapped right as it came', (tester) async {
      await open(tester);
      await tester.pump(const Duration(milliseconds: 710));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(card, findsOneWidget);
      await tester.tap(find.text('Update now'), warnIfMissed: false);
      await tester.tapAt(const Offset(10, 60));
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
      expect(stateOf(tester), isA<UpdatesFound>());
      expect(phone.calls.where((call) => call != 'info'), isEmpty);
      await wait(tester);
      await tester.tap(find.text('Not now').hitTestable());
      await tester.pumpAndSettle();
      expect(card, findsNothing);
    });

    for (final (answer, days) in [('Not now', 7), ('Skip this version', 0)]) {
      testWidgets('"$answer" counts as on the small card', (tester) async {
        await openCard(tester);
        await tester.tap(find.text(answer).hitTestable());
        await tester.pumpAndSettle();
        expect(card, findsNothing);
        expect(find.text(waiting), findsNothing);
        final memory = await whilePumping(tester, settings.updateMemory());
        expect(memory.mayOffer(version, now), isFalse);
        final later = now.add(const Duration(days: 8));
        expect(memory.mayOffer(version, later), days > 0);
        // From then on it is the small one that asks.
        now = later;
        await tester.pumpWidget(const SizedBox());
        await open(tester);
        await wait(tester);
        expect(card, findsNothing);
        expect(find.text(waiting), days > 0 ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('it comes after unlocking', (tester) async {
      await quickLock(vault).setPin(
        pin,
        const LockSettings(useBiometrics: false, delay: Duration.zero),
      );
      await open(tester);
      await wait(tester);
      expect(card, findsNothing);
      await typePin(tester, pin);
      await wait(tester);
      expect(card, findsOneWidget);
    });

    testWidgets('it comes when an open app is returned to', (tester) async {
      await open(tester);
      // Beside everything that does something.
      await tester.tapAt(const Offset(3, 300));
      await wait(tester);
      expect(card, findsNothing);
      reopen(tester);
      await wait(tester);
      expect(card, findsOneWidget);
    });

    Future<void> expectNone(WidgetTester tester) async {
      await open(tester);
      await wait(tester);
      expect(card, findsNothing);
    }

    testWidgets('not after a while', (tester) async {
      await settings.changeUpdateMemory((_) => const UpdateMemory());
      await open(tester);
      await tester.pump(const Duration(seconds: 7));
      await whilePumping(tester, remember('9.0.0'));
      containerOf(tester).invalidate(updatesProvider);
      await wait(tester);
      expect(stateOf(tester), isA<UpdatesFound>());
      expect(find.text(waiting), findsOneWidget);
      expect(card, findsNothing);
    });

    testWidgets('not without a yes', (tester) async {
      await settings.setUpdates(false);
      await expectNone(tester);
    });

    testWidgets('not beside the question whether to look', (tester) async {
      await db.customStatement("DELETE FROM settings WHERE key = 'updates'");
      await expectNone(tester);
      expect(find.text('May Spendlight look for updates?'), findsOneWidget);
    });

    testWidgets('not while a decision about money waits', (tester) async {
      await settings.declineCheck(testToday.addDays(-7));
      await expectNone(tester);
    });

    testWidgets('a suggestion does not hold it back', (tester) async {
      await suggest();
      await openCard(tester);
      expect(find.text('NEW VERSION'), findsOneWidget);
      expect(find.byType(SuggestionCard), findsOneWidget);
    });

    testWidgets('not for a skipped version', (tester) async {
      await settings.changeUpdateMemory((memory) => memory.skipping(version));
      await expectNone(tester);
    });

    testWidgets('not during the first questions', (tester) async {
      await db.delete(db.fixedItems).go();
      await db.delete(db.salaryRates).go();
      await db.delete(db.budgetMonths).go();
      await open(tester, isSetUp: false);
      await wait(tester);
      expect(card, findsNothing);
    });

    testWidgets('not right after the first questions', (tester) async {
      await open(tester);
      containerOf(tester).read(isFirstStartProvider.notifier).begin();
      await wait(tester);
      expect(card, findsNothing);
    });

    testWidgets('not when the widget or a shortcut asked for something', (
      tester,
    ) async {
      homeWidget.asked = AskedPage.add;
      await expectNone(tester);
      expect(routerOf(tester).state.uri.path, '/entry/new');
      routerOf(tester).pop();
      await tester.pumpAndSettle();
      await wait(tester);
      expect(card, findsNothing);
    });

    testWidgets('not when a reminder was tapped', (tester) async {
      reminders.tap = april.id;
      await expectNone(tester);
    });

    testWidgets('not over another page or a sheet', (tester) async {
      for (final path in ['/entry/new', '/settings', '/salary']) {
        await open(tester);
        unawaited(routerOf(tester).push(path));
        await wait(tester);
        expect(card, findsNothing, reason: path);
        // Nor on it, or as soon as it has gone.
        reopen(tester);
        await wait(tester);
        expect(card, findsNothing, reason: path);
        routerOf(tester).pop();
        await wait(tester);
        expect(card, findsNothing, reason: path);
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('not on another page of the bar', (tester) async {
      await open(tester);
      routerOf(tester).go('/tab/plan');
      await wait(tester);
      expect(card, findsNothing);
    });

    testWidgets('not when the Month page is opened later', (tester) async {
      await quickLock(vault).setPin(
        pin,
        const LockSettings(useBiometrics: false, delay: Duration.zero),
      );
      await open(tester);
      await typePin(tester, pin);
      await tester.tap(find.text('Plan').last);
      await tester.pumpAndSettle();
      // The app opens again where it was left.
      reopen(tester);
      await tester.pumpAndSettle();
      await typePin(tester, pin);
      await wait(tester);
      expect(routerOf(tester).state.uri.path, '/tab/plan');
      await tester.tap(find.text('Home').last);
      await wait(tester);
      expect(routerOf(tester).state.uri.path, '/month');
      expect(find.text(waiting), findsOneWidget);
      expect(card, findsNothing);
    });

    testWidgets('not when the bar was touched first', (tester) async {
      await open(tester);
      await tester.tap(find.text('Home').last);
      await wait(tester);
      expect(card, findsNothing);
    });

    testWidgets('not where something else brings the updates', (tester) async {
      phone.isForPlay = true;
      await remember(appVersion);
      await expectNone(tester);
      // Not even when its path is opened.
      for (final path in ['/update', '/updated']) {
        unawaited(routerOf(tester).push(path));
        await wait(tester);
        expect(card, path == '/update' ? findsNothing : findsOneWidget);
      }
    });
  });

  group('from the offer to the install', () {
    testWidgets('the card stays, and only its end changes', (tester) async {
      phone.canInstall = false;
      download.gate = Completer();
      final answer = Completer<void>();
      phone.whileInstalling = () => answer.future;
      await openCard(tester);
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      expect(find.text('Your phone has to allow this first'), findsOneWidget);
      await tester.tap(find.text('Open phone settings'));
      await tester.pumpAndSettle();
      expect(find.text('12 of 25\u00A0MB'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      download.gate!.complete();
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Installing version 9.0.0'), findsOneWidget);
      expect(installs(), hasLength(1));
      answer.complete();
      await tester.pumpAndSettle();
      // The question of the phone was closed without a yes.
      expect(find.text('Ready to install'), findsOneWidget);
      expect(find.text('Install'), findsOneWidget);
      expect(find.text(found), findsOneWidget);
      expect(find.text('One thing. It is better.'), findsOneWidget);
    });

    testWidgets('a look that goes on does not hold it up', (tester) async {
      feed
        ..problem = null
        ..gate = Completer();
      await openCard(tester);
      now = now.add(const Duration(days: 2));
      final container = containerOf(tester);
      container.read(updatesProvider.notifier).lookIfDue().ignore();
      await tester.pumpAndSettle();
      expect(stateOf(tester), isA<UpdatesLooking>());
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      expect(download.fetched, 1);
      expect(installs(), hasLength(1));
      expect(find.text('Ready to install'), findsOneWidget);

      // Nor when it is there already.
      now = now.add(const Duration(days: 2));
      container.read(updatesProvider.notifier).lookIfDue().ignore();
      await tester.pumpAndSettle();
      expect(stateOf(tester), isA<UpdatesLooking>());
      expect(find.text('Ready to install'), findsOneWidget);
      await tester.tap(find.text('Install'));
      await tester.pumpAndSettle();
      expect(download.fetched, 1);
      expect(installs(), hasLength(2));
    });

    testWidgets('a tap never gets another version than it was for', (
      tester,
    ) async {
      feed
        ..problem = null
        ..isDeaf = true
        ..releases = [release('9.1.0')]
        ..gate = Completer();
      await openCard(tester);
      now = now.add(const Duration(days: 2));
      containerOf(tester).read(updatesProvider.notifier).lookIfDue().ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Update now'));
      feed.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Spendlight 9.1.0'), findsOneWidget);
      expect(download.fetched, 0);
    });

    testWidgets('Cancel stops the download and leaves the offer', (
      tester,
    ) async {
      download.gate = Completer();
      await openCard(tester);
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Update now'), findsOneWidget);
      expect(stateOf(tester).isDownloaded, isFalse);
      expect(card, findsOneWidget);
    });

    testWidgets('closing it stops nothing, and nothing asks elsewhere', (
      tester,
    ) async {
      download.gate = Completer();
      await openCard(tester);
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      // The button of the phone.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(stateOf(tester), isA<UpdatesDownloading>());
      // The page about updates shows it as well.
      unawaited(routerOf(tester).push('/settings/updates'));
      await tester.pumpAndSettle();
      expect(find.text('12 of 25\u00A0MB'), findsOneWidget);
      routerOf(tester).pop();
      await tester.pumpAndSettle();
      download.gate!.complete();
      await tester.pumpAndSettle();
      expect(stateOf(tester).isDownloaded, isTrue);
      expect(installs(), isEmpty);

      await reachAndTap(tester, find.text('What is new'));
      await wait(tester);
      expect(find.text('Ready to install'), findsOneWidget);
      await tester.tap(find.text('Install'));
      await tester.pumpAndSettle();
      expect(installs(), hasLength(1));
      expect(download.fetched, 1);
    });

    testWidgets('the phone also asks over the page about updates', (
      tester,
    ) async {
      download.gate = Completer();
      await openCard(tester);
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      unawaited(routerOf(tester).push('/settings/updates'));
      await tester.pumpAndSettle();
      download.gate!.complete();
      await tester.pumpAndSettle();
      expect(installs(), hasLength(1));
    });

    testWidgets('a lock hides it, and the download goes on', (tester) async {
      await quickLock(vault).setPin(
        pin,
        const LockSettings(useBiometrics: false, delay: Duration.zero),
      );
      download.gate = Completer();
      await open(tester);
      await typePin(tester, pin);
      await wait(tester);
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      reopen(tester);
      await tester.pumpAndSettle();
      expect(find.text(found), findsNothing);
      download.gate!.complete();
      await tester.pumpAndSettle();
      expect(installs(), isEmpty);
      await typePin(tester, pin);
      await wait(tester);
      expect(find.text('Ready to install'), findsOneWidget);
      expect(card, findsOneWidget);
    });

    testWidgets('a problem can be tried again or put off', (tester) async {
      download.problem = UpdateProblem.offline;
      await openCard(tester);
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      expect(
        find.text('No connection. Check the internet and try again.'),
        findsOneWidget,
      );
      expect(find.text('More on GitHub'), findsWidgets);
      expect(find.text('Not now').hitTestable(), findsOneWidget);
      download.problem = null;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(installs(), hasLength(1));
      expect(find.text('Ready to install'), findsOneWidget);
    });

    testWidgets('a problem is in sight, however large the text is', (
      tester,
    ) async {
      phone.installCode = 'conflict';
      for (final textScale in [1.0, 2.0]) {
        await settings.changeUpdateMemory((_) => const UpdateMemory());
        await remember('9.0.0');
        await openCard(
          tester,
          textScale: textScale,
          size: const Size(840, 1680),
        );
        await reachAndTap(tester, find.text('Update now'));
        await wait(tester);
        expect(
          tester.getRect(find.textContaining('does not go with')).top,
          inInclusiveRange(0, 640),
          reason: '$textScale',
        );
        // With what can be done about it, where there is room for both.
        if (textScale == 1) {
          expect(find.text('Try again').hitTestable(), findsOneWidget);
          expect(find.text('Not now').hitTestable(), findsOneWidget);
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a backup is offered first when the last one is old', (
      tester,
    ) async {
      cloud = _cloud;
      vault.secrets[CloudBackup.keyName] = Uint8List(40);
      vault.secrets[CloudBackup.stateName] = utf8.encode(
        jsonEncode({
          'uid': 'anu',
          'email': 'anu@example.com',
          'refresh': 'r',
          'every': 'week',
          'lastId': 'a',
          'lastAt': '2027-04-01T04:00:00.000Z',
        }),
      );
      await openCard(tester);
      expect(find.text('Update now'), findsOneWidget);
      await tester.tap(find.text('Save a backup first'));
      await tester.pumpAndSettle();
      expect(routerOf(tester).state.uri.path, '/files/cloud');
      routerOf(tester).pop();
      await tester.pumpAndSettle();
      expect(card, findsOneWidget);
    });
  });

  group('after an update', () {
    testWidgets('it tells once what is new, without a connection', (
      tester,
    ) async {
      await remember(appVersion);
      await openCard(tester);
      expect(find.text(justNow), findsOneWidget);
      expect(find.text('Spendlight $appVersion'), findsOneWidget);
      expect(find.text('Here is what changed'), findsOneWidget);
      expect(find.text('One thing. It is better.'), findsOneWidget);
      expect(find.text('Update now'), findsNothing);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(card, findsNothing);

      reopen(tester);
      await wait(tester);
      expect(card, findsNothing);
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await wait(tester);
      expect(card, findsNothing);
    });

    testWidgets('a newer version does not take it away while it is read', (
      tester,
    ) async {
      await remember(appVersion);
      feed
        ..problem = null
        ..releases = [release('9.0.0')];
      await openCard(tester);
      now = now.add(const Duration(days: 2));
      await whilePumping(
        tester,
        containerOf(tester).read(updatesProvider.notifier).lookIfDue(),
      );
      await wait(tester);
      expect(stateOf(tester).release?.version, version);
      expect(find.text(justNow), findsOneWidget);
      expect(find.text('One thing. It is better.'), findsOneWidget);
    });

    testWidgets('a lock while it is open does not take it away', (
      tester,
    ) async {
      await remember(appVersion);
      await quickLock(vault).setPin(
        pin,
        const LockSettings(useBiometrics: false, delay: Duration.zero),
      );
      await open(tester);
      await typePin(tester, pin);
      await wait(tester);
      expect(find.text(justNow), findsOneWidget);
      reopen(tester);
      await tester.pumpAndSettle();
      expect(find.text(justNow), findsNothing);
      await typePin(tester, pin);
      await wait(tester);
      expect(find.text(justNow), findsOneWidget);
    });

    testWidgets('also when looking for updates is off', (tester) async {
      await remember(appVersion);
      await settings.setUpdates(false);
      await openCard(tester);
      expect(find.text(justNow), findsOneWidget);
    });

    Future<void> expectNone(WidgetTester tester) async {
      await open(tester);
      await wait(tester);
      expect(find.text(justNow), findsNothing);
      expect(card, findsNothing);
    }

    testWidgets('not when nothing is known about it', (tester) async {
      await remember(appVersion, notes: '');
      await expectNone(tester);
    });

    testWidgets('not when another version was installed by hand', (
      tester,
    ) async {
      await remember('1.0.0');
      await expectNone(tester);
    });

    testWidgets('not on a new phone', (tester) async {
      await settings.changeUpdateMemory((_) => const UpdateMemory());
      await expectNone(tester);
    });

    testWidgets('it needs no answer about looking for updates', (tester) async {
      await remember(appVersion);
      await db.customStatement("DELETE FROM settings WHERE key = 'updates'");
      await openCard(tester);
      expect(find.text(justNow), findsOneWidget);
      expect(feed.asked, 0);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      // That question still comes, on its own.
      expect(find.text('May Spendlight look for updates?'), findsOneWidget);
    });

    testWidgets('a suggestion does not hold it back', (tester) async {
      await remember(appVersion);
      await suggest();
      await openCard(tester);
      expect(find.text(justNow), findsOneWidget);
      expect(find.byType(SuggestionCard), findsOneWidget);
    });

    testWidgets('not while a decision about money waits', (tester) async {
      await remember(appVersion);
      await settings.declineCheck(testToday.addDays(-7));
      await expectNone(tester);
      // It comes when there is room for it.
      await whilePumping(tester, settings.declineCheck(testToday));
      reopen(tester);
      await wait(tester);
      expect(find.text(justNow), findsOneWidget);
    });
  });

  group('for everybody', () {
    testWidgets('it only fades where less movement is asked for', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await openCard(tester);
      expect(
        find.ancestor(of: card, matching: find.byType(ScaleTransition)),
        findsNothing,
      );
      expect(
        find.descendant(of: card, matching: find.byType(AnimatedSize)),
        findsNothing,
      );
      await tester.tap(find.text('Update now'));
      await tester.pumpAndSettle();
      expect(find.text('Ready to install'), findsOneWidget);
      await tester.tap(find.text('Not now').hitTestable());
      await tester.pumpAndSettle();
      expect(card, findsNothing);
    });

    final long = [
      '## New',
      for (var i = 0; i < 12; i++)
        '- **Thing $i.** A sentence that says what it is good for, at length.',
    ].join('\n');

    for (final (textScale, size) in [
      (1.0, const Size(1080, 2400)),
      (1.0, const Size(840, 1680)),
      (2.0, const Size(840, 1680)),
      // On its side, where no line is half in the fade at the end.
      (1.0, const Size(2100, 900)),
    ]) {
      testWidgets('at $textScale on $size', (tester) async {
        final semantics = tester.ensureSemantics();
        await openCard(tester, textScale: textScale, size: size);
        expect(
          tester.getSemantics(find.bySemanticsLabel(waiting).last),
          isSemantics(scopesRoute: true, namesRoute: true),
        );
        await expectAccessible(tester);
        await reachAndTap(tester, find.text('Update now'));
        phone.canInstall = false;
        await expectAccessible(tester);
        semantics.dispose();
      });

      testWidgets('long notes at $textScale on $size', (tester) async {
        await remember('9.0.0', notes: long);
        await openCard(tester, textScale: textScale, size: size);
        final button = find.text('Update now');
        if (textScale == 1 && size.height > size.width) {
          // Only the notes scroll.
          final place = tester.getCenter(button);
          await tester.drag(
            find.textContaining('Thing 1.'),
            const Offset(0, -150),
          );
          await tester.pumpAndSettle();
          expect(tester.getCenter(button), place);
          expect(tester.getRect(find.text(found)).top, greaterThan(0));
        } else {
          expect(button.hitTestable(), findsNothing);
          await reachAndTap(tester, button);
          expect(installs(), hasLength(1));
        }
      });
    }
  });
}
