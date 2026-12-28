import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/occasion_store.dart';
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
