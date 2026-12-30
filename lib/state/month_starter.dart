import 'dart:math';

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
import 'month_hints.dart';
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

/// How many months back unticked bills are still asked about.
const _askedBack = 6;

/// The bills of an earlier month that nobody has ticked, of the oldest such month
/// first. Null while there is nothing to ask.
final oldBillsProvider =
    Provider.autoDispose<({MonthData month, List<FixedItemRow> bills})?>((ref) {
      final seen = ref.watch(oldBillsSeenProvider);
      final now = ref.watch(currentPeriodProvider);
      final earlier = ref.watch(earlierMonthsProvider(now)).value;
      if (!seen.hasValue || earlier == null) return null;
      final months = [
        for (final month in earlier.months)
          if (!month.needsSetup &&
              month.period.end <= now.start &&
              month.period.id.compareTo(seen.value ?? '') > 0)
            month,
      ]..sort((a, b) => a.period.id.compareTo(b.period.id));
      for (final month in months.skip(max(0, months.length - _askedBack))) {
        final open = [
          for (final item in month.fixed)
            if (item.status == FixedStatus.open) item,
        ];
        if (open.isNotEmpty) return (month: month, bills: open);
      }
      return null;
    });

/// The months that were started, the current one last, and how many bills it got.
typedef Begun = ({List<MonthStart> starts, Period period, int added});

final monthStarterProvider = Provider(MonthStarter.new);

/// Starts a new month like the one before, so that there is an amount to spend
/// and a list of bills without doing anything.
class MonthStarter {
  MonthStarter(this._ref);

  final Ref _ref;

  SettingsStore get _settings => _ref.read(settingsStoreProvider);

  Future<void> _last = Future.value();

  /// Null when there is nothing to start. Whoever asks second finds it started.
  Future<Begun?> startIfNew() {
    final begun = _last.then((_) => _startIfNew());
    _last = begun.then((_) {}, onError: (_) {});
    return begun;
  }

  Future<Begun?> _startIfNew() async {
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
    final begun = <MonthStart>[];
    // Months in which nobody opened the app had the same bills. Without them a
    // loan would miss their EMIs.
    if (data.copySources.firstOrNull case final last? when data.needsSetup) {
      var missed = calendar.after(last);
      for (var i = 0; i < _mostMissed && missed.start < period.start; i++) {
        final month = await ledger.month(missed, calendar);
        if (month.needsSetup) {
          // One question at the end is about all that is left by then.
          final left = month.undecidedCarry(today);
          begun.add(
            await _start(
              month,
              calendar,
              incomes,
              carry: left == null ? null : (decidedOn: left, carryIn: left),
            ),
          );
        }
        missed = calendar.after(missed);
      }
    }
    final start = await _start(
      begun.isEmpty ? data : await ledger.month(period, calendar),
      calendar,
      incomes,
    );
    if (start.added > 0) {
      await _settings.changeMonthStarts(
        (now) => (isAuto: now.isAuto, begun: period.id, undone: null),
      );
    }
    return (starts: [...begun, start], period: period, added: start.added);
  }

  static const _mostMissed = 12;

  Future<MonthStart> _start(
    MonthData data,
    MonthCalendar calendar,
    List<MonthlyIncome> incomes, {
    ({int decidedOn, int carryIn})? carry,
  }) async {
    final ledger = _ref.read(ledgerStoreProvider);
    final from = data.copySources.firstOrNull;
    final plan = CopyPlan.of(
      from: !data.needsSetup || from == null
          ? const []
          : await ledger.copySources(from),
      to: data.period,
      calendar: calendar,
      existing: {for (final item in data.fixed) item.seriesId},
    );
    return ledger.startMonth(
      period: data.period,
      copy: [
        for (final row in plan.ready) (row: row, planned: row.source.planned),
      ],
      incomes: incomes,
      carry: carry,
      today: _ref.read(todayProvider),
    );
  }

  /// It must not start again by itself right away.
  Future<void> undo(Begun begun) async {
    await _settings.changeMonthStarts(
      (now) => (isAuto: now.isAuto, begun: null, undone: begun.period.id),
    );
    for (final start in begun.starts.reversed) {
      await _ref.read(ledgerStoreProvider).undoStart(start);
    }
  }

  Future<void> looked() => _settings.changeMonthStarts(
    (now) => (isAuto: now.isAuto, begun: null, undone: now.undone),
  );
}
