import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/activity_store.dart';
import '../domain/layout_prefs.dart';
import 'providers.dart';

final tabLayoutProvider = StreamProvider<TabLayout>(
  (ref) => ref.watch(settingsStoreProvider).watchTabs(),
);

final monthLayoutProvider = StreamProvider<MonthLayout>(
  (ref) => ref.watch(settingsStoreProvider).watchMonthLayout(),
);

final quickEntryProvider = StreamProvider<QuickEntry>(
  (ref) => ref.watch(settingsStoreProvider).watchQuickEntry(),
);

/// How many rows of the activity list are wanted. Grows while scrolling.
final activityLimitProvider =
    NotifierProvider.autoDispose<ActivityLimitNotifier, int>(
      ActivityLimitNotifier.new,
    );

class ActivityLimitNotifier extends Notifier<int> {
  @override
  int build() => 100;

  void more() => state += 200;
}

final _activityProvider = StreamProvider.autoDispose
    .family<List<ActivityRow>, int>(
      (ref, limit) => ActivityStore(ref.watch(databaseProvider)).watch(limit),
    );

/// Newest first. Keeps the shorter list while a longer one is read. Null only
/// before anything was read.
final activityProvider =
    NotifierProvider.autoDispose<ActivityNotifier, List<ActivityRow>?>(
      ActivityNotifier.new,
    );

class ActivityNotifier extends Notifier<List<ActivityRow>?> {
  @override
  List<ActivityRow>? build() =>
      ref.watch(_activityProvider(ref.watch(activityLimitProvider))).value ??
      stateOrNull;
}
