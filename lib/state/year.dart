import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/year_store.dart';
import '../domain/year_review.dart';
import 'insights.dart';
import 'providers.dart';

final yearStoreProvider = Provider(
  (ref) => YearStore(ref.watch(databaseProvider)),
);

/// Everything the page about a year says.
final class ShownYear {
  const ShownYear({
    required this.data,
    required this.review,
    required this.dearer,
    required this.goals,
  });

  final YearData data;
  final YearReview review;
  final List<DearerBill> dearer;
  final List<FinishedGoal> goals;

  int get year => data.year;

  /// The user's own order of categories.
  List<String> get order => [
    for (final category
        in data.categories.values.toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
      category.id,
  ];
}

/// A year, or without one the year to begin with.
final yearProvider = StreamProvider.autoDispose.family<ShownYear, int?>((
  ref,
  year,
) {
  final calendar = ref.watch(calendarProvider).value;
  if (calendar == null) return const Stream.empty();
  final today = ref.watch(todayProvider);
  return ref.watch(yearStoreProvider).watch(year, calendar, today).map((data) {
    return ShownYear(
      data: data,
      review: YearReview.of(
        year: data.year,
        months: [for (final month in data.months) insightMonth(month, today)],
        before: [for (final month in data.before) insightMonth(month, today)],
        today: today,
        firstLogged: data.firstLogged,
        yearlyBills: data.yearlyBills,
      ),
      dearer: dearerBills(data.paidBills, data.year),
      goals: finishedGoals(data.goals, data.year),
    );
  });
});
