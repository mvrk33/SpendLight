import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/occasion_store.dart';
import '../domain/calendar.dart';
import 'providers.dart';

final occasionStoreProvider = Provider(
  (ref) => OccasionStore(ref.watch(databaseProvider)),
);

/// Every festival, wedding or trip, the next one first, those that are over
/// after them, and finished ones last.
final occasionsProvider = StreamProvider.autoDispose<List<OccasionView>>(
  (ref) => ref.watch(occasionStoreProvider).watch(ref.watch(todayProvider)),
);

/// What was spent on one of them, newest first.
final occasionExpensesProvider = StreamProvider.autoDispose
    .family<List<OccasionExpense>, String>(
      (ref, id) => ref.watch(occasionStoreProvider).watchExpenses(id),
    );

/// Expenses that can still join one.
final freeExpensesProvider = StreamProvider.autoDispose<List<OccasionExpense>>(
  (ref) => ref.watch(occasionStoreProvider).watchFree(),
);

/// How many months there are to save up for something on [start], from the
/// current one to the one before it. Zero when it is this month or over.
int monthsToSave(MonthCalendar calendar, Period now, Day start) =>
    start < now.end
    ? 0
    : calendar.stepsBetween(now, calendar.containing(start));

/// The day by which the money for something on [start] should be there: the last
/// one of the month before, so that its own month has nothing left to carry.
Day savedBy(MonthCalendar calendar, Day start) =>
    calendar.before(calendar.containing(start)).lastDay;

/// Whether to save up for something on [start] a little each month: it is far
/// away, or it comes so rarely that it costs more than usual.
bool isWorthSavingEarly(
  MonthCalendar calendar,
  Period now,
  Day start, {
  bool isRare = false,
}) => monthsToSave(calendar, now, start) >= (isRare ? 1 : 2);
