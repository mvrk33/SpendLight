import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/state/event_counter.dart';
import 'package:spendlight/state/home_widget.dart';
import 'package:spendlight/state/lock.dart';
import 'package:spendlight/state/providers.dart';

import 'app/pump_app.dart';
import 'data/memory_key_vault.dart';

/// The real database on a real file, watched the way screens watch it. Fakes
/// cannot show whether it is truly closed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late MemoryKeyVault vault;
  late ProviderContainer container;
  late FakeHomeWidget homeWidget;
  late FakeEventCounter eventCounter;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('spendlight_close');
    vault = MemoryKeyVault();
    homeWidget = FakeHomeWidget();
    eventCounter = FakeEventCounter();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        databaseHomeProvider.overrideWith(
          (ref) async => DatabaseHome(Directory('${folder.path}/data'), vault),
        ),
        keyVaultProvider.overrideWithValue(vault),
        homeWidgetProvider.overrideWithValue(homeWidget),
        eventCounterProvider.overrideWithValue(eventCounter),
        appLockProvider.overrideWithValue(quickLock(vault)),
      ],
    );
  });
  tearDown(() async {
    container.dispose();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (folder.existsSync()) folder.deleteSync(recursive: true);
  });

  /// Opens the app, looks at a month, then hides that page, which pauses its
  /// streams.
  Future<void> openAndLook() async {
    final opened = await container.read(openResultProvider.future);
    expect(opened, isA<DatabaseOpened>());
    final period = MonthCalendar(const StartDay(1)).containing(testToday);
    final watched = [
      container.listen(monthDataProvider(period), (_, _) {}),
      container.listen(categoriesProvider, (_, _) {}),
      container.listen(hideAmountsProvider, (_, _) {}),
    ];
    await container.read(categoriesProvider.future);
    await container.read(monthDataProvider(period).future);
    for (final subscription in watched) {
      subscription.pause();
    }
  }

  /// Windows refuses to rename a file that is still open.
  bool isClosed() {
    final file = Directory('${folder.path}/data')
        .listSync()
        .whereType<File>()
        .firstWhere((f) => f.path.endsWith('.db'));
    try {
      file.renameSync('${file.path}.x');
      File('${file.path}.x').renameSync(file.path);
      return true;
    } on FileSystemException {
      return false;
    }
  }

  test('erasing finishes while pages are still watching', () async {
    await openAndLook();
    await container
        .read(openResultProvider.notifier)
        .eraseEverything()
        .timeout(const Duration(seconds: 5));
    expect(vault.secrets, isEmpty);
    // Its amounts are kept outside the database.
    expect(homeWidget.cleared, 1);
    expect(eventCounter.cleared, 1);
    expect(Directory('${folder.path}/data').existsSync(), isFalse);
  });

  test('locking really closes the database file', () async {
    await openAndLook();
    await container
        .read(lockProvider.notifier)
        .setPin(
          '135790',
          settings: const LockSettings(
            useBiometrics: false,
            delay: Duration.zero,
          ),
        );
    container.listen(openResultProvider, (_, _) {});
    if (Platform.isWindows) expect(isClosed(), isFalse);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(state);
    }
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      await container.read(openResultProvider.future),
      isA<DatabaseLocked>(),
    );
    await Future<void>.delayed(const Duration(seconds: 1));
    expect(isClosed(), isTrue);

    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(state);
    }
    // And it opens again, with everything still there.
    await container.read(lockProvider.notifier).unlockWithPin('135790');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(
      await container.read(openResultProvider.future),
      isA<DatabaseOpened>(),
    );
  });
}
