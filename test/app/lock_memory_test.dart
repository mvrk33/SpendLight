import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/app/app.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/security/app_lock.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/features/lock/lock_screen.dart';
import 'package:spendlight/state/home_widget.dart';
import 'package:spendlight/state/language.dart';
import 'package:spendlight/state/lock.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/state/suggestions.dart';
import 'package:spendlight/ui/nav_bar.dart';

import '../data/memory_key_vault.dart';
import 'pump_app.dart';

/// Opens the same database again and counts how often it was closed.
class _Home extends FakeHome {
  _Home(this.db);

  final _Database db;

  @override
  Future<OpenResult> open() async => DatabaseOpened(db, isNew: false);
}

class _Database extends AppDatabase {
  _Database(super.executor);

  int closed = 0;

  @override
  Future<void> close() async => closed++;

  Future<void> reallyClose() => super.close();
}

/// Nothing is drawn while an app is out of sight, and pages only go when a
/// frame is drawn. What they showed must not wait for that.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final month = MonthCalendar(const StartDay(1)).containing(testToday);

  for (final delay in [Duration.zero, const Duration(minutes: 1)]) {
    testWidgets('locking after $delay out of sight forgets everything', (
      tester,
    ) async {
      final db = _Database(memoryDatabase().executor);
      addTearDown(db.reallyClose);
      await SettingsStore(db).markSetUp();
      // The widget looks at the month as well.
      await SettingsStore(db).setHomeAmounts(true);
      final store = LedgerStore(db);
      await store.setSalary(6000000, period: month, onlyThisMonth: false);
      await store.addEntry(
        amount: 2000,
        day: testToday,
        calendar: MonthCalendar(const StartDay(1)),
        note: 'Chai',
      );
      final vault = MemoryKeyVault();
      await quickLock(vault)
          .setPin('135790', LockSettings(useBiometrics: false, delay: delay));
      tester.view
        ..physicalSize = const Size(1080, 2400)
        ..devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: [
            databaseHomeProvider.overrideWith((ref) async => _Home(db)),
            keyVaultProvider.overrideWithValue(vault),
            appLockProvider.overrideWithValue(quickLock(vault)),
            deviceAuthProvider.overrideWithValue(FakeDevice()),
            reminderSchedulerProvider.overrideWithValue(FakeReminders()),
            homeWidgetProvider.overrideWithValue(
              FakeHomeWidget()..isUsed = true,
            ),
            todayProvider.overrideWith(FixedToday.new),
            deviceLocaleProvider.overrideWithValue(const Locale('en', 'IN')),
            languageStoreProvider.overrideWithValue(FakeLanguage()),
          ],
          child: const SpendlightApp(),
        ),
      );
      await tester.pumpAndSettle();
      await typePin(tester, '135790');
      final container = ProviderScope.containerOf(
        tester.element(find.byType(NavBar)),
      );
      expect(container.read(monthDataProvider(month).exists), isTrue);
      expect(db.closed, 0);

      leaveApp(tester);
      expect(SchedulerBinding.instance.framesEnabled, isFalse);
      // Only time goes by. No frame is asked for from here on.
      await tester.binding.delayed(delay + const Duration(milliseconds: 1));
      expect(db.closed, 1);
      expect(container.read(monthDataProvider(month).exists), isFalse);
      expect(container.read(historyProvider.exists), isFalse);
      expect(find.byType(NavBar), findsNothing);
      expect(find.byType(LockScreen), findsOneWidget);

      returnToApp(tester);
      await tester.pumpAndSettle();
      await typePin(tester, '135790');
      expect(find.byType(NavBar), findsOneWidget);
      expect(container.read(monthDataProvider(month).exists), isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 10));
    });
  }
}
