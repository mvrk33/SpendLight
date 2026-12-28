import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/database_home.dart';
import '../data/home_widget/home_widget.dart';
import '../domain/home_widget_plan.dart';
import '../l10n/app_localizations.dart';
import '../ui/money_format.dart';
import 'goals.dart';
import 'providers.dart';

/// Null where there is none, such as on an iPhone.
final homeWidgetProvider = Provider<HomeWidget?>(
  (ref) => Platform.isAndroid ? const PlatformHomeWidget() : null,
);

/// Whether the user wants amounts on the home screen.
final homeAmountsProvider = StreamProvider<bool>(
  (ref) => ref.watch(settingsStoreProvider).watchHomeAmounts(),
);

/// Asked again whenever the app comes back, because widgets are added and
/// removed outside of it. Null where there are none.
final homeWidgetStatusProvider = FutureProvider<HomeWidgetStatus?>((ref) async {
  final widget = ref.watch(homeWidgetProvider);
  if (widget == null) return null;
  final listener = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(listener.dispose);
  return widget.status();
});

/// Today and the days until the month ends. Null while that is not known. Empty
/// when the Month screen shows no amount either.
final homeWidgetDaysProvider = Provider.autoDispose<List<HomeWidgetDay>?>((
  ref,
) {
  // Otherwise the usual currency would be written down for a moment, or the
  // month would be the wrong one.
  if (!ref.watch(chosenCurrencyProvider).hasValue ||
      !ref.watch(calendarProvider).hasValue) {
    return null;
  }
  final month = ref
      .watch(monthDataProvider(ref.watch(currentPeriodProvider)))
      .value;
  if (month == null) return null;
  if (month.needsSetup || month.salary == null) return const [];
  return planHomeWidget(month.input(), today: ref.watch(todayProvider));
});

/// What may be kept for the widget. Null means that this is not known right now,
/// such as while the app is locked, and that nothing may change.
final homeWidgetPlanProvider = Provider.autoDispose<HomeWidgetPlan?>((ref) {
  if (ref.watch(openResultProvider).value is! DatabaseOpened) return null;
  final needsSetup = ref.watch(needsSetupProvider).value;
  if (needsSetup == null) return null;
  if (needsSetup) return const NothingForHome();
  final isUsed = ref.watch(homeWidgetStatusProvider).value?.isUsed;
  final isWanted = ref.watch(homeAmountsProvider).value;
  final isHidden = ref.watch(hideAmountsProvider).value;
  if (isUsed == null || isWanted == null || isHidden == null) return null;
  if (!isUsed || !isWanted || isHidden) return const NothingForHome();
  final days = ref.watch(homeWidgetDaysProvider);
  return days == null ? null : DaysForHome(days);
});

/// Puts a day into words, the same ones as on the Month screen.
HomeWidgetNote homeWidgetNote(
  Texts texts,
  HomeWidgetDay day,
  MoneyFormat format,
) => HomeWidgetNote(
  day: '${day.day}',
  label: day.isOver ? texts.overPlan : texts.leftToSpend,
  amount: format(day.left.abs()),
  line: day.isOver
      ? ''
      : day.daysLeft == 1
      ? texts.perDayLast
      : texts.perDay(format.roughly(day.perDay), day.daysLeft),
  lit: day.lit,
  isOver: day.isOver,
);
