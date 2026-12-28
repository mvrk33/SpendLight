import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/backup/cloud/cloud_config.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/about.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/updates.dart';
import 'package:spendlight/features/settings/update_card.dart';
import 'package:spendlight/features/settings/update_parts.dart';
import 'package:spendlight/features/settings/updates_screen.dart';
import 'package:spendlight/l10n/app_localizations_en.dart';
import 'package:spendlight/state/updates.dart';
import 'package:spendlight/ui/buttons.dart';
import 'package:spendlight/ui/list_row.dart';

import '../data/memory_key_vault.dart';
import '../data/updates/fake_github.dart';
import '../data/updates/fake_installer.dart';
import '../data/updates/fake_updates.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// Nothing answers there.
const _cloud = CloudConfig(
  projectId: 'demo',
  apiKey: 'key',
  webClientId: 'web',
  auth: 'http://localhost:9',
  token: 'http://localhost:9',
  firestore: 'http://localhost:9',
);

const question = 'May Spendlight look for updates?';
const waiting = 'Version 9.0.0 is here';

/// The same on the page and on the large card.
const found = 'Spendlight 9.0.0';

/// What people see of updates: the card on the Month screen and the page.
void main() {
  late AppDatabase db;
  late SettingsStore settings;
  late FakeInstaller phone;
  late FakeUpdateFeed feed;
  late FakeUpdateDownload download;
  late DateTime now;

  /// With the Google backup turned on, where that matters.
  MemoryKeyVault? vault;

  Map<String, Object?> release({String? notes}) => releaseJson(
    '9.0.0',
    changeAsset: (asset) => asset['size'] = 24868490,
    change: (release) => release['body'] = notes ?? release['body'],
  );

  setUp(() async {
    db = memoryDatabase();
    settings = SettingsStore(db);
    phone = FakeInstaller(
      Directory.systemTemp.createTempSync('spendlight_updates').path,
    );
    feed = FakeUpdateFeed([release()]);
    download = FakeUpdateDownload();
    vault = null;
    now = DateTime(2027, 4, 12, 9);
    final store = LedgerStore(db);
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
  });
  tearDown(() => Directory(phone.folder).deleteSync(recursive: true));

  Future<void> open(WidgetTester tester, {double textScale = 1, Size? size}) =>
      pumpApp(
        tester,
        DatabaseOpened(db, isNew: false),
        installer: phone,
        updateFeed: feed,
        updateDownload: download,
        clock: () => now,
        vault: vault,
        cloud: vault == null ? null : _cloud,
        textScale: textScale,
        size: size ?? const Size(1080, 2400),
      );

  Future<void> openPage(
    WidgetTester tester, {
    double textScale = 1,
    Size? size,
  }) async {
    await open(tester, textScale: textScale, size: size);
    unawaited(
      GoRouter.of(tester.element(find.byType(Scaffold).first))
          .push('/settings/updates'),
    );
    await tester.pumpAndSettle();
  }

  UpdatesState stateOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SpendlightApp)))
          .read(updatesProvider);

  Future<void> tap(WidgetTester tester, String text) =>
      reachAndTap(tester, find.text(text));

  /// Without waiting, for a page on which something keeps turning.
  Future<void> tapOnly(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).hitTestable());
    await tester.pump();
    await tester.pump();
  }

  /// Long enough for the look that comes a little after opening.
  Future<void> waitForLook(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  }

  group('the card on the Month screen', () {
    testWidgets('says what happens before it asks, and Yes looks', (
      tester,
    ) async {
      await open(tester);
      expect(find.text(question), findsOneWidget);
      expect(find.textContaining('asks GitHub'), findsOneWidget);
      expect(find.textContaining('internet address'), findsOneWidget);
      expect(feed.asked, 0);

      await tester.pump(const Duration(milliseconds: 310));
      await tap(tester, 'Yes');
      expect(find.text(question), findsNothing);
      expect(
        find.text('You can change this in Settings, under Updates.'),
        findsOneWidget,
      );
      expect(await whilePumping(tester, settings.updates()), isTrue);
      expect(feed.asked, 1);
      // Not right where the finger just was.
      expect(find.text(waiting), findsNothing);
    });

    testWidgets('No is the end of it', (tester) async {
      await open(tester);
      await tester.pump(const Duration(milliseconds: 310));
      await tap(tester, 'No');
      expect(await whilePumping(tester, settings.updates()), isFalse);
      leaveApp(tester);
      returnToApp(tester);
      await waitForLook(tester);
      expect(find.text(question), findsNothing);
      expect(feed.asked, 0);
    });

    testWidgets('leads to what is new', (tester) async {
      await settings.setUpdates(true);
      await open(tester);
      expect(find.text(waiting), findsNothing);
      await waitForLook(tester);
      expect(find.text(waiting), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 310));
      await tap(tester, 'What is new');
      expect(find.byType(UpdateCardScreen), findsOneWidget);
      expect(find.text(found), findsOneWidget);
      expect(find.text('One thing'), findsOneWidget);
    });

    for (final (answer, days) in [('Not now', 7), ('Skip this version', 0)]) {
      testWidgets('"$answer" hides it', (tester) async {
        await settings.setUpdates(true);
        await open(tester);
        await waitForLook(tester);
        await tester.pump(const Duration(milliseconds: 310));
        await tap(tester, answer);
        expect(find.text(waiting), findsNothing);
        final memory = await whilePumping(tester, settings.updateMemory());
        final version = AppVersion.tryParse('9.0.0')!;
        expect(memory.mayOffer(version, now), isFalse);
        expect(
          memory.mayOffer(version, now.add(const Duration(days: 8))),
          days > 0,
        );
      });
    }

    testWidgets('never comes under a finger, and not too fast', (tester) async {
      await settings.setUpdates(true);
      await open(tester);
      final finger = await tester.startGesture(const Offset(200, 600));
      await waitForLook(tester);
      expect(stateOf(tester), isA<UpdatesFound>());
      expect(find.text(waiting), findsNothing);
      await finger.up();
      await tester.pump();
      expect(find.text(waiting), findsOneWidget);
      // This tap was meant for what stood there before.
      await tester.tap(find.text('Not now'));
      await tester.pump();
      expect(find.text(waiting), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('can be read and used by everybody', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);
      expect(find.text('Yes').hitTestable(), findsOneWidget);
      await expectAccessible(tester);
      semantics.dispose();
    });
  });

  group('the page', () {
    testWidgets('looks when asked to, also with the switch off', (
      tester,
    ) async {
      feed.releases = <Object?>[];
      await openPage(tester);
      expect(find.text('Version $appVersion'), findsOneWidget);
      expect(tester.widget<SwitchRow>(find.byType(SwitchRow)).isOn, isFalse);
      expect(feed.asked, 0);
      await tap(tester, 'Check now');
      expect(feed.asked, 1);
      expect(find.text('You have the newest version'), findsOneWidget);
      expect(find.textContaining('Last looked: Today, 9:00'), findsOneWidget);
      expect(await whilePumping(tester, settings.updates()), isNull);
    });

    testWidgets('the switch ends the question and looks', (tester) async {
      await openPage(tester);
      await tap(tester, 'Look for updates');
      expect(await whilePumping(tester, settings.updates()), isTrue);
      expect(feed.asked, 1);
      expect(find.text(found), findsOneWidget);
      await tap(tester, 'Look for updates');
      expect(await whilePumping(tester, settings.updates()), isFalse);
    });

    testWidgets('says the size before anything is downloaded', (tester) async {
      await openPage(tester);
      await tap(tester, 'Check now');
      expect(
        find.textContaining('You have $appVersion · 25\u00A0MB'),
        findsOneWidget,
      );
      expect(find.textContaining('Your data stays'), findsOneWidget);
      expect(download.fetched, 0);
    });

    testWidgets('goes on by itself once the phone allows it', (tester) async {
      phone
        ..canInstall = false
        ..allows = false;
      await openPage(tester);
      await tap(tester, 'Check now');
      await tap(tester, 'Update now');
      expect(find.text('Your phone has to allow this first'), findsOneWidget);
      expect(download.fetched, 0);

      // Back without having allowed it.
      await tap(tester, 'Open phone settings');
      expect(find.text('Your phone has to allow this first'), findsOneWidget);
      phone.allows = true;
      await tap(tester, 'Open phone settings');
      expect(phone.calls.last, startsWith('install '));
      // Android's question was closed without a yes. That is no problem.
      expect(find.text('Ready to install'), findsOneWidget);
      await tap(tester, 'Install');
      expect(download.fetched, 1);
    });

    testWidgets('shows how far the download is, and stops it', (tester) async {
      final semantics = tester.ensureSemantics();
      download.gate = Completer();
      await openPage(tester);
      await tap(tester, 'Check now');
      await tap(tester, 'Update now');
      expect(find.text('12 of 25\u00A0MB'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, closeTo(0.5, 0.01));
      expect(
        tester.getSemantics(find.bySemanticsLabel('50 percent downloaded')),
        isSemantics(isLiveRegion: true),
      );
      // Seen at once, but only read out at the next quarter.
      for (final (received, words, percent) in [
        (18000000, '18 of 25\u00A0MB', 50),
        (19000000, '19 of 25\u00A0MB', 75),
      ]) {
        download.report!(received);
        await tester.pump();
        expect(find.text(words), findsOneWidget);
        expect(
          find.bySemanticsLabel('$percent percent downloaded'),
          findsOneWidget,
        );
      }
      await expectAccessible(tester);
      await tap(tester, 'Cancel');
      expect(find.text(found), findsOneWidget);
      expect(find.text('Update now'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('asks to install only while it is on the screen', (
      tester,
    ) async {
      Iterable<String> installs() =>
          phone.calls.where((call) => call.startsWith('install'));
      download.gate = Completer();
      await openPage(tester);
      await tap(tester, 'Check now');
      await tap(tester, 'Update now');

      // Another page is on top of it as the download ends.
      final router = GoRouter.of(tester.element(find.byType(UpdatesScreen)));
      unawaited(router.push('/settings/about'));
      await tester.pumpAndSettle();
      download.gate!.complete();
      await tester.pumpAndSettle();
      expect(stateOf(tester).isDownloaded, isTrue);
      expect(installs(), isEmpty);
      router.pop();
      await tester.pumpAndSettle();
      await tap(tester, 'Install');
      expect(installs(), hasLength(1));

      // It is gone before the check ends.
      phone.checking = Completer();
      await tapOnly(tester, 'Install');
      router.pop();
      await tester.pumpAndSettle();
      phone.checking!.complete();
      await tester.pumpAndSettle();
      expect(stateOf(tester).isDownloaded, isTrue);
      expect(installs(), hasLength(1));
    });

    testWidgets('says what it is doing while it checks and installs', (
      tester,
    ) async {
      final answer = Completer<void>();
      phone
        ..checking = Completer()
        ..whileInstalling = () => answer.future;
      await openPage(tester);
      await tap(tester, 'Check now');
      await tapOnly(tester, 'Update now');
      expect(find.text('Checking the file'), findsOneWidget);
      phone.checking!.complete();
      await tester.pump();
      await tester.pump();
      expect(find.text('Installing version 9.0.0'), findsOneWidget);
      // What stood there before has faded away.
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.byType(MainButton), findsNothing);
      answer.complete();
      await tester.pumpAndSettle();
      expect(find.text('Install'), findsOneWidget);
    });

    testWidgets('a look that fails says so and can be repeated', (
      tester,
    ) async {
      feed.problem = UpdateProblem.offline;
      await openPage(tester);
      await tap(tester, 'Check now');
      expect(
        find.text('No connection. Check the internet and try again.'),
        findsOneWidget,
      );
      feed.problem = null;
      await tap(tester, 'Try again');
      expect(find.text(found), findsOneWidget);
    });

    testWidgets('has words for each thing that can go wrong', (tester) async {
      final texts = TextsEn();
      await openPage(tester);
      await tap(tester, 'Check now');
      final seen = <String>{};
      for (final code in [
        'blocked',
        'storage',
        'conflict',
        'busy',
        'failed',
        'notNewer',
        'otherKey',
      ]) {
        phone.installCode = code;
        final isFirst = find.text('Try again').evaluate().isEmpty;
        await tap(tester, isFirst ? 'Update now' : 'Try again');
        final words = updateProblemText(texts, problemOfCode(code));
        expect(find.text(words), findsOneWidget, reason: code);
        seen.add(words);
      }
      expect(seen, hasLength(7));
      // Nothing of a bad file is kept.
      expect(stateOf(tester).isDownloaded, isFalse);
    });

    testWidgets('says when there is no file for this phone', (tester) async {
      phone.abis = ['riscv64'];
      await openPage(tester);
      await tap(tester, 'Check now');
      expect(
        find.text('Version 9.0.0 has no file for this phone'),
        findsOneWidget,
      );
    });

    testWidgets('a skipped version is still there', (tester) async {
      await openPage(tester);
      await tap(tester, 'Check now');
      await tap(tester, 'Skip this version');
      expect(find.text('Skip this version'), findsNothing);
      expect(find.textContaining('You skipped this version'), findsOneWidget);
      expect(find.text('Update now'), findsOneWidget);
    });

    testWidgets('shows notes as plain words and opens only our own page', (
      tester,
    ) async {
      final opened = <Object?>[];
      const channel = MethodChannel('spendlight/device');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'openPage') opened.add(call.arguments);
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      feed.releases = [
        release(
          notes:
              '## New\n- **Bold** [words](https://example.com/bad)\n'
              '## Install it\nNobody needs this here',
        ),
      ];
      await openPage(tester);
      await tap(tester, 'Check now');
      await tap(tester, 'What is new');
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Bold words'), findsOneWidget);
      expect(find.textContaining('Nobody needs'), findsNothing);
      expect(find.textContaining('example.com'), findsNothing);
      await tap(tester, 'Bold words');
      expect(opened, isEmpty);
      await tap(tester, 'More on GitHub');
      expect(opened, ['$sourceUrl/releases/tag/v9.0.0']);
    });

    testWidgets('shows from the start how it went', (tester) async {
      await openPage(tester, textScale: 2, size: const Size(840, 1680));
      await tap(tester, 'Check now');
      phone.installCode = 'blocked';
      await tap(tester, 'Update now');
      await tap(tester, 'Try again');
      // As large as this it does not fit on the screen, but it begins there.
      final problem = find.textContaining('did not install it');
      expect(tester.getTopLeft(problem).dy, inInclusiveRange(60, 480));
    });

    testWidgets('offers a backup first when the last one is old', (
      tester,
    ) async {
      const offer = 'Save a backup first';
      for (final (days, isOffered) in [(2, false), (10, true)]) {
        vault = MemoryKeyVault();
        vault!.secrets[CloudBackup.keyName] = Uint8List(40);
        vault!.secrets[CloudBackup.stateName] = utf8.encode(
          jsonEncode({
            'uid': 'anu',
            'email': 'anu@example.com',
            'refresh': 'r',
            'every': 'week',
            'lastId': 'a',
            'lastAt': now
                .subtract(Duration(days: days))
                .toUtc()
                .toIso8601String(),
          }),
        );
        await openPage(tester);
        await tap(tester, 'Check now');
        expect(find.text(offer), isOffered ? findsOneWidget : findsNothing);
        // Nobody knows about files that were saved.
        expect(
          find.text('There is no Google backup from the last week'),
          isOffered ? findsOneWidget : findsNothing,
        );
        // It is an offer. The way to the update stays open.
        expect(find.text('Update now'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        await settings.changeUpdateMemory((_) => const UpdateMemory());
      }
    });

    for (final (textScale, size) in [
      (1.0, const Size(1080, 2400)),
      (2.0, const Size(840, 1680)),
    ]) {
      testWidgets('can be read and used by everybody at $textScale', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await openPage(tester, textScale: textScale, size: size);
        await expectAccessible(tester);
        await tap(tester, 'Check now');
        await expectAccessible(tester);
        phone.canInstall = false;
        await tap(tester, 'Update now');
        await expectAccessible(tester);
        semantics.dispose();
      });
    }
  });

  group('the settings', () {
    Future<void> openSettings(WidgetTester tester) async {
      await open(tester);
      await openMore(tester);
    }

    testWidgets('show the version or that there is a new one', (tester) async {
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('Updates'), 300);
      await tester.pumpAndSettle();
      expect(find.text('Version $appVersion'), findsOneWidget);
      await tap(tester, 'Updates');
      await tap(tester, 'Check now');
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('New version'), findsOneWidget);
    });

    testWidgets('are silent where something else brings updates', (
      tester,
    ) async {
      phone.isForPlay = true;
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('About Spendlight'), 300);
      expect(find.text('Updates'), findsNothing);
      expect(find.text('Version $appVersion'), findsOneWidget);
    });

    testWidgets('a page that was left open says so too', (tester) async {
      phone.installer = 'com.android.vending';
      await openPage(tester);
      expect(find.textContaining('does not look for updates'), findsOneWidget);
      expect(find.text('Check now'), findsNothing);
    });
  });
}
