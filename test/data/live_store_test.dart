import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/backup/backup_store.dart';
import 'package:spendlight/data/db/app_database.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/data/stores/occasion_store.dart';
import 'package:spendlight/data/stores/settings_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/domain/models.dart';
import 'package:spendlight/domain/live_spending.dart';

final calendar = MonthCalendar(const StartDay(1));
final today = Day(2027, 4, 12);

void main() {
  late AppDatabase db;
  late LedgerStore ledger;
  late SettingsStore settings;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    ledger = LedgerStore(db);
    settings = SettingsStore(db);
  });
  tearDown(() => db.close());

  /// Added at the moment [at], in milliseconds.
  Future<String> spend(int amount, {required int at, Day? day}) async {
    final id = await ledger.addEntry(
      amount: amount,
      day: day ?? today,
      calendar: calendar,
      categoryId: 'builtin-other',
    );
    await (db.update(db.entries)..where((e) => e.id.equals(id))).write(
      EntriesCompanion(createdAt: Value(at)),
    );
    return id;
  }

  Future<int> spent() => ledger.watchSpentSince(1000, on: today).first;

  test('only what is added from now on counts, for today', () async {
    expect(await spent(), 0);
    await spend(50000, at: 999);
    final bread = await spend(4000, at: 1000);
    final milk = await spend(3000, at: 5000);
    // A purchase of yesterday that was forgotten.
    await spend(9000, at: 5000, day: today.addDays(-1));
    expect(await spent(), 7000);
    await ledger.saveMoneyBack(
      expenseId: milk,
      amount: 1000,
      day: today,
      calendar: calendar,
    );
    expect(await spent(), 6000);
    final undo = await ledger.deleteEntry(bread);
    expect(await spent(), 2000);
    await ledger.restoreEntries(undo);
    expect(await spent(), 6000);
  });

  test('of a shared bill only the own part counts', () async {
    await ledger.addEntry(
      amount: 30000,
      day: today,
      calendar: calendar,
      categoryId: 'builtin-other',
      owed: const [(name: 'Anu', kind: DebtMoveKind.lent, amount: 30000)],
    );
    expect(await spent(), 30000);
  });

  test('those that are named are the ones that count', () async {
    final store = OccasionStore(db);
    Future<List<int>> named() async => [
      for (final one in await store.watchAddedSince(1000, on: today).first)
        one.entry.amount,
    ];
    expect(await named(), isEmpty);
    await spend(50000, at: 999);
    await spend(4000, at: 1000);
    final milk = await spend(3000, at: 5000);
    await spend(9000, at: 5000, day: today.addDays(-1));
    expect(await named(), [3000, 4000]);
    await ledger.deleteEntry(milk);
    expect(await named(), [4000]);
  });

  test('ending one leaves a newer one alone', () async {
    await settings.setLive(const LiveOccasion(id: 2, occasionId: 'goa'));
    await settings.endLive(1);
    expect((await settings.live())?.id, 2);
    await settings.changeLive(isOnLockScreen: true);
    expect((await settings.live())?.isOnLockScreen, isTrue);
    expect((await settings.live())?.hasDetails, isFalse);
    await settings.changeLive(hasDetails: true);
    final both = await settings.live();
    expect((both?.isOnLockScreen, both?.hasDetails), (true, true));
    await settings.endLive(2);
    expect(await settings.live(), isNull);
    await settings.changeLive(isOnLockScreen: true);
    expect(await settings.live(), isNull);
  });

  test('it is in no backup, and ends with a restore', () async {
    await settings.markSetUp();
    await settings.setLive(const LiveOccasion(id: 2, occasionId: 'goa'));
    final backup = await BackupStore(db).read();
    expect(
      backup.tables['settings']!.map((row) => row['key']),
      isNot(contains('live')),
    );
    await BackupStore(db).replaceWith(backup);
    expect(await settings.live(), isNull);
  });
}
