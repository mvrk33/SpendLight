import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/updates.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/state/updates.dart';

import '../data/updates/fake_github.dart';
import '../data/updates/fake_installer.dart';
import '../data/updates/fake_updates.dart';
import 'pump_app.dart';

final calendar = MonthCalendar(const StartDay(1));
final april = calendar.containing(testToday);

/// What the Month screen may say about updates, in the whole app.
void main() {
  late AppDatabase db;
  late LedgerStore store;
  late SettingsStore settings;
  late FakeInstaller phone;
  late FakeUpdateFeed feed;
  late DateTime now;

  setUp(() async {
    db = memoryDatabase();
    store = LedgerStore(db);
    settings = SettingsStore(db);
    phone = FakeInstaller(Directory.systemTemp.path);
    feed = FakeUpdateFeed([releaseJson('9.0.0')]);
    now = DateTime(2027, 4, 12, 9);
  });

  /// Gives back what the card is, and keeps listening like the page will.
  Future<UpdateCard? Function()> open(
    WidgetTester tester, {
    bool isSetUp = true,
  }) async {
    await pumpApp(
      tester,
      DatabaseOpened(db, isNew: false),
      installer: phone,
      updateFeed: feed,
      updateDownload: FakeUpdateDownload(),
      clock: () => now,
      isSetUp: isSetUp,
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SpendlightApp)),
    );
    final listening = container.listen(updateCardProvider, (_, _) {});
    addTearDown(listening.close);
    await tester.pumpAndSettle();
    return () => container.read(updateCardProvider);
  }

  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SpendlightApp)));

  Future<void> aQuietMonth() async {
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
  }

  testWidgets('a balance check comes first', (tester) async {
    await aQuietMonth();
    await settings.declineCheck(testToday.addDays(-7));
    final card = await open(tester);
    expect(card(), isNull);
  });

  testWidgets('asks once, and No ends it', (tester) async {
    await aQuietMonth();
    final card = await open(tester);
    expect(card(), isA<AskAboutUpdates>());
    final updates = containerOf(tester).read(updatesProvider.notifier);
    await whilePumping(tester, updates.turn(on: false, isCard: true));
    await tester.pumpAndSettle();
    expect(card(), isNull);
    leaveApp(tester);
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(card(), isNull);
    expect(feed.asked, 0);
  });

  testWidgets('after a Yes the new version waits for the next time', (
    tester,
  ) async {
    await aQuietMonth();
    final card = await open(tester);
    final updates = containerOf(tester).read(updatesProvider.notifier);
    await whilePumping(tester, updates.turn(on: true, isCard: true));
    await tester.pumpAndSettle();
    expect(feed.asked, 1);
    // It would stand right under the thumb.
    expect(card(), isNull);

    leaveApp(tester);
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect('${(card()! as UpdateWaiting).release.version}', '9.0.0');

    await whilePumping(tester, updates.notNow());
    leaveApp(tester);
    returnToApp(tester);
    await tester.pumpAndSettle();
    expect(card(), isNull);
  });

  testWidgets('says nothing about a version that was skipped', (tester) async {
    await aQuietMonth();
    await settings.setUpdates(true);
    await settings.changeUpdateMemory(
      (memory) => memory.skipping(AppVersion.tryParse('9.0.0')!),
    );
    final card = await open(tester);
    await whilePumping(
      tester,
      containerOf(tester).read(updatesProvider.notifier).checkNow(),
    );
    await tester.pumpAndSettle();
    expect(card(), isNull);
    expect(containerOf(tester).read(updatesProvider), isA<UpdatesFound>());
  });

  testWidgets('is silent while the month is not set up', (tester) async {
    final card = await open(tester);
    expect(card(), isNull);
  });

  testWidgets('is silent while a question about money waits', (tester) async {
    final march = calendar.before(april);
    await store.setSalary(6000000, period: march, onlyThisMonth: false);
    await store.addFixed(
      period: march,
      calendar: calendar,
      name: 'Rent',
      planned: 3000000,
      categoryId: 'builtin-utilities',
    );
    await aQuietMonth();
    expect(
      (await store.month(april, calendar)).undecidedCarry(testToday),
      isNotNull,
    );
    final card = await open(tester);
    expect(card(), isNull);
  });

  testWidgets('is silent while another month is shown', (tester) async {
    await aQuietMonth();
    final card = await open(tester);
    containerOf(tester).read(monthOffsetProvider.notifier).move(-1);
    await tester.pumpAndSettle();
    expect(card(), isNull);
  });

  testWidgets('is silent during the first start', (tester) async {
    await aQuietMonth();
    // Only the questions themselves have not been answered yet.
    final card = await open(tester);
    final container = containerOf(tester);
    expect(card(), isNotNull);
    container.read(isFirstStartProvider.notifier).begin();
    await tester.pumpAndSettle();
    expect(card(), isNull);
  });

  testWidgets('is silent where there are no updates', (tester) async {
    await aQuietMonth();
    phone.installer = 'com.android.vending';
    final card = await open(tester);
    expect(card(), isNull);
  });

  testWidgets('the end of the first questions counts as the first start', (
    tester,
  ) async {
    await open(tester, isSetUp: false);
    final container = containerOf(tester);
    expect(container.read(needsSetupProvider).value, isTrue);
    await whilePumping(tester, settings.markSetUp());
    container.read(needsSetupProvider.notifier).done();
    expect(container.read(isFirstStartProvider), isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('looks by itself a little after opening, once a day', (
    tester,
  ) async {
    await aQuietMonth();
    await settings.setUpdates(true);
    await open(tester);
    expect(feed.asked, 0);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(feed.asked, 1);

    for (final (hours, times) in [(5, 1), (20, 2)]) {
      now = now.add(Duration(hours: hours));
      leaveApp(tester);
      returnToApp(tester);
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(feed.asked, times);
    }
  });

  testWidgets('never looks by itself without a yes', (tester) async {
    await aQuietMonth();
    await open(tester);
    await tester.pump(const Duration(seconds: 9));
    leaveApp(tester);
    returnToApp(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(feed.asked, 0);
  });
}
