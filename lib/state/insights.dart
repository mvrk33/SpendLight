import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/ledger_store.dart';
import '../domain/calendar.dart';
import '../domain/insight_rules.dart';
import '../domain/models.dart';
import 'providers.dart';

/// Whether Insights shows tables instead of charts.
final insightTablesProvider = StreamProvider<bool>(
  (ref) => ref.watch(settingsStoreProvider).watchInsightTables(),
);

/// Six months in the charts.
const insightMonths = 6;

final _dataProvider = StreamProvider.autoDispose.family<InsightsData, Period>((
  ref,
  last,
) {
  final calendar = ref.watch(calendarProvider).value;
  if (calendar == null) return const Stream.empty();
  return ref.watch(ledgerStoreProvider).watchInsights(last, calendar);
});

/// The months in the charts, and the one that was chosen.
final class ShownInsights {
  const ShownInsights({
    required this.data,
    required this.index,
    required this.offset,
  });

  final InsightsData data;

  /// Of the chosen month in [InsightsData.months].
  final int index;

  /// Of the chosen month from the current one. Never above zero.
  final int offset;

  MonthData get month => data.months[index];
  MonthData get before => index == 0 ? data.before : data.months[index - 1];

  bool get canGoBack {
    final oldest = data.oldest;
    return oldest != null && month.period.start > oldest.start;
  }

  bool get canGoForward => offset < 0;
}

/// Null while loading.
final shownInsightsProvider = Provider.autoDispose<ShownInsights?>((ref) {
  final calendar = ref.watch(calendarProvider).value;
  if (calendar == null) return null;
  final now = calendar.containing(ref.watch(todayProvider));
  final latest = ref.watch(_dataProvider(now)).value;
  if (latest == null) return null;
  // No further back than the first month with anything in it. Deleting an entry
  // can make that a later one.
  var first = 0;
  if (latest.oldest case final oldest?) {
    for (var month = now; month.start > oldest.start; first--) {
      month = calendar.before(month);
    }
  }
  final offset = math.max(ref.watch(insightsOffsetProvider), first);
  // The charts stay where they are as long as the chosen month is in them, and
  // never begin before there was anything.
  final end = offset > -insightMonths
      ? 0
      : math.min(0, math.max(offset, first + insightMonths - 1));
  final data = end == 0
      ? latest
      : ref.watch(_dataProvider(calendar.step(now, end))).value;
  if (data == null) return null;
  return ShownInsights(
    data: data,
    index: insightMonths - 1 + offset - end,
    offset: offset,
  );
});

InsightMonth insightMonth(MonthData month, Day today) {
  final expenses = month.entries.where((e) => e.kind != EntryKind.income);
  final bills = month.fixed.where((i) => i.status != FixedStatus.skipped);
  return InsightMonth(
    period: month.period,
    summary: month.summary(today),
    isEmpty:
        month.fixed.isEmpty &&
        expenses.isEmpty &&
        month.goalMoves.isEmpty &&
        month.debtMoves.isEmpty &&
        month.check == null,
    needsSetup: month.needsSetup,
    hasSpending: expenses.any((e) => e.amount > e.fromGoal),
    hasGoalPurchases: expenses.any((e) => e.fromGoal > 0),
    hasUsualBills: bills.any(
      (item) => switch (month.rhythms[item.seriesId]) {
        final rhythm? => rhythm.daysApart <= 31,
        null => true,
      },
    ),
    yearlyBills: {
      for (final item in bills)
        if (month.rhythms[item.seriesId]?.isYearly ?? false) item.seriesId,
    },
  );
}

/// What a category cost in a month.
typedef CategoryMonth = ({Period period, int amount});

/// What a category cost in the last months up to [last], the oldest first and
/// from the first one that has anything. Empty while that is only one.
final categoryMonthsProvider = Provider.autoDispose
    .family<List<CategoryMonth>, ({Period last, String? categoryId})>((
      ref,
      asked,
    ) {
      final data = ref.watch(_dataProvider(asked.last)).value;
      if (data == null) return const [];
      final today = ref.watch(todayProvider);
      final all = [
        for (final month in data.months)
          (
            period: month.period,
            amount: math.max(
              month.summary(today).byCategory[asked.categoryId] ?? 0,
              0,
            ),
          ),
      ];
      final months = all
          .sublist(math.max(all.length - 6, 0))
          .skipWhile((month) => month.amount == 0)
          .toList();
      return months.length < 2 ? const [] : months;
    });
