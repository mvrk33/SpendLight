import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/stores/ledger_store.dart';
import '../data/stores/settings_store.dart';
import '../domain/calendar.dart';
import '../domain/copy_plan.dart';
import '../domain/models.dart';
import '../domain/card_due.dart';
import '../domain/monthly_income.dart';
import 'goals.dart';
import 'providers.dart';

final monthlyIncomesProvider = StreamProvider<List<MonthlyIncome>>(
  (ref) => ref.watch(settingsStoreProvider).watchMonthlyIncomes(),
);

final monthStartsProvider = StreamProvider<MonthStarts>(
  (ref) => ref.watch(settingsStoreProvider).watchMonthStarts(),
);

final cardDuesProvider = StreamProvider<Map<String, CardDue>>(
  (ref) => ref.watch(settingsStoreProvider).watchCardDues(),
);

final oldBillsSeenProvider = StreamProvider<String?>(
  (ref) => ref.watch(settingsStoreProvider).watchOldBillsSeen(),
);

/// Whether the due of a card has to be entered: a bill that was copied from the
/// month before only holds what was due then.
bool needsDue(MonthData data, FixedItemRow item, Map<String, CardDue>? dues) =>
    dues != null &&
    item.status == FixedStatus.open &&
    item.batchId != null &&
    data.categories[item.categoryId]?.builtIn == 'cardBill' &&
    !dues.containsKey(item.id);

/// The bills of the month before that nobody has ticked, and that are due by
/// now. Null while there is nothing to ask.
final oldBillsProvider =
    Provider<({MonthData month, List<FixedItemRow> bills})?>((ref) {
      final calendar = ref.watch(calendarProvider).value;
      final seen = ref.watch(oldBillsSeenProvider);
      if (calendar == null || !seen.hasValue) return null;
      final before = calendar.before(ref.watch(currentPeriodProvider));
      if (seen.value == before.id) return null;
      final data = ref.watch(monthDataProvider(before)).value;
      if (data == null || data.needsSetup) return null;
      final open = [
        for (final item in data.fixed)
          if (item.status == FixedStatus.open) item,
      ];
      return open.isEmpty ? null : (month: data, bills: open);
    });

final monthStarterProvider = Provider(MonthStarter.new);

/// Starts a new month like the one before, so that there is an amount to spend
/// and a list of bills without doing anything.
class MonthStarter {
  MonthStarter(this._ref);

  final Ref _ref;

  SettingsStore get _settings => _ref.read(settingsStoreProvider);

  Future<void> _last = Future.value();

  /// Null when there is nothing to start. Whoever asks second finds it started.
  Future<({MonthStart start, Period period})?> startIfNew() {
    final begun = _last.then((_) => _startIfNew());
    _last = begun.then((_) {}, onError: (_) {});
    return begun;
  }

  Future<({MonthStart start, Period period})?> _startIfNew() async {
    final starts = await _settings.monthStarts();
    if (!starts.isAuto) return null;
    final today = _ref.read(todayProvider);
    final calendar = await _settings.calendar();
    final period = calendar.containing(today);
    if (starts.undone == period.id) return null;
    final ledger = _ref.read(ledgerStoreProvider);
    final data = await ledger.month(period, calendar);
    final incomes = await _settings.monthlyIncomes();
    if (data.isSetUp || (!data.needsSetup && incomes.isEmpty)) return null;
    final from = data.copySources.firstOrNull;
    final plan = CopyPlan.of(
      from: !data.needsSetup || from == null
          ? const []
          : await ledger.copySources(from),
      to: period,
      calendar: calendar,
      existing: {for (final item in data.fixed) item.seriesId},
    );
    final start = await ledger.startMonth(
      period: period,
      copy: [
        for (final row in plan.ready) (row: row, planned: row.source.planned),
      ],
      incomes: incomes,
      today: today,
    );
    if (start.added > 0) {
      await _settings.changeMonthStarts(
        (now) => (isAuto: now.isAuto, begun: period.id, undone: null),
      );
    }
    return (start: start, period: period);
  }

  /// It must not start again by itself right away.
  Future<void> undo(MonthStart start, Period period) async {
    await _settings.changeMonthStarts(
      (now) => (isAuto: now.isAuto, begun: null, undone: period.id),
    );
    await _ref.read(ledgerStoreProvider).undoStart(start);
  }

  Future<void> looked() => _settings.changeMonthStarts(
    (now) => (isAuto: now.isAuto, begun: null, undone: now.undone),
  );
}
