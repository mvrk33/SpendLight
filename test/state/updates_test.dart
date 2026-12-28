import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/backup/cloud/cloud_api.dart';
import 'package:spendlight/data/backup/cloud/cloud_backup.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/data/updates/update_http.dart';
import 'package:spendlight/domain/updates.dart';
import 'package:spendlight/state/cloud.dart';
import 'package:spendlight/state/lock.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/state/suggestions.dart';
import 'package:spendlight/state/updates.dart';

import '../app/pump_app.dart';
import '../data/memory_key_vault.dart';
import '../data/updates/fake_github.dart';
import '../data/updates/fake_installer.dart';

/// The real parts together, with a server on this computer and a made-up phone.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  // Flutter replaces every connection in tests by one that fails.
  HttpOverrides.global = null;

  final app = someApp();
  late FakeGitHub github;
  late Directory folder;
  late FakeInstaller phone;
  late AppDatabase db;
  late SettingsStore settings;
  late DateTime now;

  setUp(() async {
    github = await FakeGitHub.start();
    github
      ..lists([releaseJson('1.2.0', app: app)])
      ..offers(app);
    folder = await Directory.systemTemp.createTemp('spendlight_update');
    phone = FakeInstaller(folder.path);
    db = memoryDatabase();
    settings = SettingsStore(db);
    now = DateTime(2027, 4, 12, 9);
  });
  tearDown(() async {
    await db.close();
    await github.stop();
    await folder.delete(recursive: true);
  });

  /// The app right after it was started. [connect] opens connections.
  Future<ProviderContainer> start({
    OpenConnection? connect,
    String version = '1.1.0',
    String from = '',
    bool hasInstaller = true,
  }) async {
    final secrets = MemoryKeyVault();
    final opened = await openedDatabase(database: db);
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        openResultProvider.overrideWith(() => FakeOpen(opened)),
        databaseHomeProvider.overrideWith((ref) async => FakeHome()),
        keyVaultProvider.overrideWithValue(secrets),
        appLockProvider.overrideWithValue(quickLock(secrets)),
        clockProvider.overrideWithValue(() => now),
        updateInstallerProvider.overrideWithValue(hasInstaller ? phone : null),
        updateConnectionProvider.overrideWithValue(connect ?? github.open),
        updatesFromProvider.overrideWithValue(from),
        runningVersionProvider.overrideWithValue(AppVersion.tryParse(version)!),
      ],
    );
    addTearDown(container.dispose);
    container
      ..listen(updatesProvider, (_, _) {})
      ..listen(needsSetupProvider, (_, _) {});
    await container.read(openResultProvider.future);
    await container.read(needsSetupProvider.future);
    await pumpEventQueue(times: 50);
    // Deleting old files takes its time.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return container;
  }

  UpdatesNotifier updates(ProviderContainer container) =>
      container.read(updatesProvider.notifier);
  UpdatesState stateOf(ProviderContainer container) =>
      container.read(updatesProvider);

  /// Every kind of state that [action] goes through.
  Future<List<Type>> steps(
    ProviderContainer container,
    Future<void> Function() action,
  ) async {
    final seen = <Type>[];
    final listening = container.listen(updatesProvider, (_, next) {
      if (seen.lastOrNull != next.runtimeType) seen.add(next.runtimeType);
    });
    await action();
    listening.close();
    return seen;
  }

  group('without a yes', () {
    test('nothing is asked of the internet', () async {
      for (final answer in [null, false]) {
        if (answer != null) await settings.setUpdates(answer);
        final container = await start(connect: noConnection);
        await updates(container).lookIfDue();
        now = now.add(const Duration(days: 30));
        await updates(container).lookIfDue();
        expect(stateOf(container), isA<UpdatesIdle>(), reason: '$answer');
      }
      expect((await settings.updateMemory()).triedAt, isNull);
    });

    test('"Check now" still looks, because that is asking for it', () async {
      final container = await start();
      await updates(container).checkNow();
      expect(stateOf(container), isA<UpdatesFound>());
      expect(await settings.updates(), isNull);
    });

    test('nor after restoring a backup from when it was a yes', () async {
      await settings.setUpdates(true);
      final snapshot = await BackupStore(db).read();
      await settings.setUpdates(false);
      final container = await start(connect: noConnection);
      await BackupStore(db).replaceWith(snapshot);
      await updates(container).lookIfDue();
      expect((await settings.updateMemory()).triedAt, isNull);
      expect(await settings.updates(), isFalse);
    });

    test('turning it on looks at once, and off never', () async {
      final container = await start();
      await updates(container).turn(on: false);
      expect(github.connected, isEmpty);
      await updates(container).turn(on: true);
      expect(github.connected, hasLength(1));
      expect(await settings.updates(), isTrue);
    });
  });

  group('this copy has no updates', () {
    Future<void> expectOff({String from = '', bool hasInstaller = true}) async {
      await settings.setUpdates(true);
      final container = await start(
        connect: noConnection,
        from: from,
        hasInstaller: hasInstaller,
      );
      await updates(container).lookIfDue();
      await updates(container).checkNow();
      await updates(container).update();
      expect(stateOf(container), isA<UpdatesOff>());
    }

    test('on an iPhone', () => expectOff(hasInstaller: false));
    test('from Google Play', () {
      phone.installer = 'com.android.vending';
      return expectOff();
    });
    test('built for Google Play', () {
      phone.isForPlay = true;
      return expectOff();
    });
    test('for checks', () {
      phone.package = '$appPackage.check';
      return expectOff();
    });
    test('for checks with an address that is not allowed', () {
      phone.package = '$appPackage.check';
      return expectOff(from: 'http://example.com/feed');
    });
  });

  test('the copy for checks asks the address it was given', () async {
    phone.package = '$appPackage.check';
    github.lists(const []);
    github.answers['10.0.2.2'] = github.answers[FakeGitHub.api]!;
    final container = await start(from: 'http://10.0.2.2:8000/feed');
    await updates(container).checkNow();
    expect('${github.connected.single}', 'http://10.0.2.2:8000/feed');
    expect(stateOf(container), isA<UpdatesIdle>());
  });

  group('looking by itself', () {
    setUp(() => settings.setUpdates(true));

    test('happens once a day', () async {
      final container = await start();
      await updates(container).lookIfDue();
      expect(stateOf(container).release!.version, AppVersion.tryParse('1.2.0'));
      expect((await settings.updateMemory()).lookedAt, now);
      now = now.add(const Duration(hours: 23));
      await updates(container).lookIfDue();
      expect(github.seen, hasLength(1));
      now = now.add(const Duration(hours: 1));
      await updates(container).lookIfDue();
      expect(github.seen, hasLength(2));
    });

    test('says nothing when it fails, and waits some hours', () async {
      github.isUnreachable = true;
      final container = await start();
      await updates(container).lookIfDue();
      expect(stateOf(container), isA<UpdatesIdle>());
      expect((await settings.updateMemory()).lookedAt, isNull);
      now = now.add(const Duration(hours: 3));
      await updates(container).lookIfDue();
      expect(github.connected, hasLength(2));
      now = now.add(const Duration(hours: 1));
      github.isUnreachable = false;
      await updates(container).lookIfDue();
      expect(stateOf(container), isA<UpdatesFound>());
    });

    test('goes on after the clock was set back', () async {
      final container = await start();
      await updates(container).lookIfDue();
      now = DateTime(2025);
      await updates(container).lookIfDue();
      expect(github.seen, hasLength(2));
      await updates(container).lookIfDue();
      expect(github.seen, hasLength(2));
    });

    test('does not happen while the app is locked', () async {
      final container = await start(connect: noConnection);
      (container.read(openResultProvider.notifier) as FakeOpen).showLocked();
      await updates(container).lookIfDue();
      expect(stateOf(container), isA<UpdatesIdle>());
    });

    test('does not happen during the first start', () async {
      // As if something had brought the yes along.
      final container = await start(connect: noConnection);
      await db.customStatement("DELETE FROM settings WHERE key = 'setUp'");
      container.invalidate(needsSetupProvider);
      expect(await container.read(needsSetupProvider.future), isTrue);
      await updates(container).lookIfDue();
      expect(stateOf(container), isA<UpdatesIdle>());
    });

    test('stops when it is turned off meanwhile', () async {
      github.answers[FakeGitHub.list] = (_) => Completer<void>().future;
      final container = await start();
      final looking = updates(container).lookIfDue();
      while (github.seen.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      await updates(container).turn(on: false);
      await looking;
      expect(stateOf(container), isA<UpdatesIdle>());
    });

    test('tells how it went when the user asks meanwhile', () async {
      final gate = Completer<void>();
      github.says(FakeGitHub.api, '', status: 500);
      github.answers[FakeGitHub.list] = (request) async {
        await gate.future;
        request.response.statusCode = 500;
        await request.response.close();
      };
      final container = await start();
      final looking = updates(container).lookIfDue();
      while (stateOf(container) is! UpdatesLooking) {
        await pumpEventQueue();
      }
      await updates(container).checkNow();
      gate.complete();
      await looking;
      expect(stateOf(container), isA<UpdatesFailed>());
      expect(github.seen, hasLength(2));
    });
  });

  group('"Check now"', () {
    test('says plainly what went wrong', () async {
      final container = await start();
      for (final (prepare, expected) in <(void Function(), UpdateProblem)>[
        (() => github.isUnreachable = true, UpdateProblem.offline),
        (
          () {
            github
              ..isUnreachable = false
              ..says(FakeGitHub.list, '', status: 404)
              ..says(FakeGitHub.api, '{}', status: 403);
          },
          UpdateProblem.tooOften,
        ),
        (() => github.says(FakeGitHub.api, '{}'), UpdateProblem.unexpected),
      ]) {
        prepare();
        await updates(container).checkNow();
        final state = stateOf(container) as UpdatesFailed;
        expect(state.problem, expected);
      }
      expect((await settings.updateMemory()).lookedAt, isNull);
    });

    test('says when there is nothing for this phone', () async {
      phone.abis = ['riscv64'];
      final container = await start();
      await updates(container).checkNow();
      final state = stateOf(container) as UpdatesIdle;
      expect('${state.passedOver}', '1.2.0');
    });

    group('does not forget that there is nothing for this phone', () {
      String? passedOver(ProviderContainer container) =>
          switch (stateOf(container)) {
            UpdatesIdle(:final passedOver?) => '$passedOver',
            _ => null,
          };

      setUp(() async {
        phone.abis = ['riscv64'];
        await settings.setUpdates(true);
        await updates(await start()).lookIfDue();
        now = now.add(const Duration(days: 1));
      });

      test('after a restart, until that version is installed', () async {
        final same = await start(connect: noConnection);
        expect(passedOver(same), '1.2.0');
        final updated = await start(connect: noConnection, version: '1.2.0');
        expect(stateOf(updated), isA<UpdatesIdle>());
        expect(passedOver(updated), isNull);
      });

      test('when a look by itself fails', () async {
        github.isUnreachable = true;
        final container = await start();
        await updates(container).lookIfDue();
        // Once before, and now at both addresses.
        expect(github.connected, hasLength(3));
        expect(passedOver(container), '1.2.0');

        // Also when the user was told of a failure before.
        await updates(container).checkNow();
        expect(stateOf(container), isA<UpdatesFailed>());
        now = now.add(const Duration(days: 1));
        await updates(container).lookIfDue();
        expect(passedOver(container), '1.2.0');
      });

      test('when a look is stopped', () async {
        github.answers[FakeGitHub.list] = (_) => Completer<void>().future;
        final container = await start();
        final looking = updates(container).lookIfDue();
        while (github.seen.length < 2) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
        await updates(container).turn(on: false);
        await looking;
        expect(passedOver(container), '1.2.0');
      });

      test('but does once GitHub has nothing newer', () async {
        github.lists(const []);
        final container = await start();
        await updates(container).lookIfDue();
        expect(passedOver(container), isNull);
        expect((await settings.updateMemory()).passedOver, isNull);
      });
    });

    test('keeps what was found when the next look fails', () async {
      final container = await start();
      await updates(container).checkNow();
      github.isUnreachable = true;
      await updates(container).checkNow();
      expect(stateOf(container), isA<UpdatesFailed>());
      expect('${stateOf(container).release!.version}', '1.2.0');
    });

    test('forgets a release that was taken back', () async {
      final container = await start();
      await updates(container).checkNow();
      github.lists(const []);
      await updates(container).checkNow();
      expect(stateOf(container), isA<UpdatesIdle>());
      expect((await settings.updateMemory()).found, isNull);
    });
  });

  group('after a restart', () {
    test('a release that was found is still there', () async {
      final first = await start();
      await updates(first).checkNow();
      final second = await start(connect: noConnection);
      expect('${stateOf(second).release!.version}', '1.2.0');
    });

    test('it is gone once it was installed', () async {
      final first = await start();
      await updates(first).checkNow();
      final second = await start(connect: noConnection, version: '1.2.0');
      expect(stateOf(second), isA<UpdatesIdle>());
    });

    test('old files are deleted', () async {
      for (final name in ['update.apk', 'update.part']) {
        await File('${folder.path}/$name').writeAsBytes(app);
      }
      await start(connect: noConnection);
      expect(folder.listSync(), isEmpty);
    });
  });

  group('installing', () {
    Future<ProviderContainer> found() async {
      final container = await start();
      await updates(container).checkNow();
      return container;
    }

    test('downloads, checks and asks Android', () async {
      final container = await found();
      final received = <int>[];
      container.listen(updatesProvider, (_, next) {
        if (next is UpdatesDownloading) received.add(next.received);
      });
      phone.calls.clear();
      phone.whileInstalling = () async {
        expect(stateOf(container), isA<UpdatesInstalling>());
        expect(
          await File('${folder.path}/update.apk').readAsBytes(),
          Uint8List.fromList(app),
        );
      };
      expect(await steps(container, updates(container).update), [
        UpdatesDownloading,
        UpdatesChecking,
        UpdatesInstalling,
        UpdatesFound,
      ]);
      expect(phone.calls, ['info', 'check', 'install ${sha256Of(app)}']);
      expect(received.first, 0);
      expect(received.last, app.length);
      expect(received.length, lessThanOrEqualTo(101));
    });

    test('does not download again after "Cancel"', () async {
      final container = await found();
      await updates(container).update();
      expect((stateOf(container) as UpdatesFound).isDownloaded, isTrue);
      final before = github.seen.length;
      expect(await steps(container, updates(container).update), [
        UpdatesChecking,
        UpdatesInstalling,
        UpdatesFound,
      ]);
      expect(github.seen, hasLength(before));
    });

    test('first has to be allowed, and goes on after that', () async {
      phone.canInstall = false;
      final container = await found();
      await updates(container).update();
      expect(stateOf(container), isA<UpdatesNeedPermission>());
      // Nothing is loaded for somebody who may not want this.
      expect(github.seen, hasLength(1));

      phone.allows = false;
      await updates(container).allow();
      expect(stateOf(container), isA<UpdatesNeedPermission>());
      updates(container).leavePermission();
      expect(stateOf(container), isA<UpdatesFound>());

      await updates(container).update();
      phone.allows = true;
      await updates(container).allow();
      expect(phone.calls.last, startsWith('install'));
    });

    test('a look by itself does not disturb that question', () async {
      phone.canInstall = false;
      await settings.setUpdates(true);
      final container = await found();
      await updates(container).update();
      now = now.add(const Duration(days: 2));
      await updates(container).lookIfDue();
      expect(stateOf(container), isA<UpdatesNeedPermission>());
    });

    test('can be cancelled, and leaves nothing', () async {
      final container = await found();
      github.stopsAfter(
        Uint8List.sublistView(app, 0, 50000),
        length: app.length,
      );
      final updating = updates(container).update();
      while (switch (stateOf(container)) {
        UpdatesDownloading(:final received) => received == 0,
        _ => true,
      }) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      updates(container).cancel();
      await updating;
      expect((stateOf(container) as UpdatesFound).isDownloaded, isFalse);
      expect(folder.listSync(), isEmpty);
      expect(phone.calls, isNot(contains('check')));
    });

    test('never hands over a file with a wrong checksum', () async {
      final container = await found();
      github.offers(Uint8List.fromList([...app]..[7] ^= 1));
      await updates(container).update();
      final state = stateOf(container) as UpdatesFailed;
      expect(state.problem, UpdateProblem.wrongFile);
      expect(folder.listSync(), isEmpty);
      expect(phone.calls, isNot(contains('check')));
    });

    test('stops at what the phone says about the file', () async {
      final container = await found();
      for (final (code, expected) in [
        ('otherApp', UpdateProblem.wrongFile),
        ('otherKey', UpdateProblem.wrongFile),
        ('unreadable', UpdateProblem.wrongFile),
        ('notNewer', UpdateProblem.incompatible),
      ]) {
        phone.checkCode = code;
        await updates(container).update();
        final state = stateOf(container) as UpdatesFailed;
        expect(state.problem, expected, reason: code);
        expect(folder.listSync(), isEmpty, reason: code);
      }
      expect(phone.calls.where((call) => call.startsWith('install')), isEmpty);
    });

    test('says why Android did not install it', () async {
      final container = await found();
      for (final (code, expected) in [
        ('blocked', UpdateProblem.blocked),
        ('conflict', UpdateProblem.conflict),
        ('storage', UpdateProblem.noRoom),
        ('incompatible', UpdateProblem.incompatible),
        ('invalid', UpdateProblem.wrongFile),
        ('wrongFile', UpdateProblem.wrongFile),
        ('busy', UpdateProblem.stillInstalling),
        ('', UpdateProblem.unexpected),
      ]) {
        phone.installCode = code;
        await updates(container).update();
        final state = stateOf(container) as UpdatesFailed;
        expect(state.problem, expected, reason: code);
        expect(state.release, isNotNull);
      }
    });

    test('survives a fault of the phone', () async {
      final container = await found();
      phone.error = Exception('a private path');
      await updates(container).update();
      final state = stateOf(container) as UpdatesFailed;
      expect(state.problem, UpdateProblem.unexpected);
    });

    test('goes on loading while the app is locked, but asks nothing', () async {
      final container = await found();
      final open = container.read(openResultProvider.notifier) as FakeOpen;
      final gate = Completer<void>();
      final offer = github.answers[FakeGitHub.files]!;
      github.answers[FakeGitHub.files] = (request) async {
        await gate.future;
        await offer(request);
      };
      final updating = updates(container).update();
      while (github.seen.length < 3) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      open.showLocked();
      gate.complete();
      await updating;
      expect((stateOf(container) as UpdatesFound).isDownloaded, isTrue);
      expect(phone.calls, contains('check'));
      expect(phone.calls.where((call) => call.startsWith('install')), isEmpty);
    });

    test('waits for a tap when the app is out of sight', () async {
      final container = await found();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      addTearDown(
        () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
      );
      await updates(container).update();
      expect((stateOf(container) as UpdatesFound).isDownloaded, isTrue);
      expect(phone.calls.where((call) => call.startsWith('install')), isEmpty);
    });

    test('waits for a tap when the user has left the page', () async {
      final container = await found();
      await updates(container).update(isOnPage: () => false);
      expect((stateOf(container) as UpdatesFound).isDownloaded, isTrue);
      phone.canInstall = false;
      await updates(container).update();
      await updates(container).allow(isOnPage: () => false);
      expect((stateOf(container) as UpdatesFound).isDownloaded, isTrue);
      expect(phone.calls.where((call) => call.startsWith('install')), isEmpty);
    });

    test('starts only once for two quick taps', () async {
      final container = await found();
      await Future.wait([
        updates(container).update(),
        updates(container).update(),
      ]);
      expect(phone.calls.where((call) => call == 'check'), hasLength(1));
    });

    test('is no reason to touch the database', () async {
      final container = await found();
      phone.whileInstalling = () async {
        expect(container.read(openResultProvider).value, isA<DatabaseOpened>());
        expect(await settings.isSetUp(), isTrue);
      };
      await updates(container).update();
      expect(phone.calls.last, startsWith('install'));
    });
  });

  test('answers on the card keep the place free for a while', () async {
    final container = await start();
    container.listen(hasAnsweredProvider, (_, _) {});
    await updates(container).checkNow();
    await updates(container).notNow();
    expect(container.read(hasAnsweredProvider), isTrue);
    final version = AppVersion.tryParse('1.2.0')!;
    expect((await settings.updateMemory()).mayOffer(version, now), isFalse);
    await updates(container).skip();
    expect((await settings.updateMemory()).skipped, version);
    // The page still offers it.
    expect(stateOf(container), isA<UpdatesFound>());
  });

  test('a backup has the choice, but not what only this phone knows', () async {
    await settings.setUpdates(true);
    final container = await start();
    await updates(container).checkNow();
    final snapshot = await BackupStore(db).read();
    final keys = [for (final row in snapshot.tables['settings']!) row['key']];
    expect(keys, contains('updates'));
    expect(keys, isNot(contains('updateMemory')));
  });

  group('a backup before the update', () {
    Future<bool> offers(CloudView view) async {
      final container = ProviderContainer(
        overrides: [
          cloudProvider.overrideWith(() => _Cloud(view)),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(container.dispose);
      container.listen(offersBackupFirstProvider, (_, _) {});
      await container.read(cloudProvider.future);
      return container.read(offersBackupFirstProvider);
    }

    CloudState saved(DateTime? at) => CloudState(
      session: const CloudSession(uid: 'a', email: 'b', refreshToken: 'c'),
      lastAt: at,
    );

    test('is offered when the last one is old', () async {
      final old = now.subtract(const Duration(days: 7));
      expect(await offers(CloudView(state: saved(old), hasKey: true)), isTrue);
      expect(await offers(CloudView(state: saved(null), hasKey: true)), isTrue);
    });

    test('is not offered when it is recent, or nobody can know', () async {
      final late = now.subtract(const Duration(days: 6));
      expect(
        await offers(CloudView(state: saved(late), hasKey: true)),
        isFalse,
      );
      expect(await offers(const CloudView()), isFalse);
    });
  });
}

class _Cloud extends CloudNotifier {
  _Cloud(this.view);

  final CloudView view;

  @override
  Future<CloudView> build() async => view;
}
