import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/db/app_database.dart';
import '../data/home_widget/home_widget.dart';
import '../domain/home_widget_plan.dart';
import '../domain/suggestions.dart';
import '../domain/usual_expenses.dart';
import '../l10n/app_localizations.dart';
import '../ui/category_look.dart';
import '../ui/money_format.dart';
import 'category_look_of.dart';
import 'goals.dart';
import 'providers.dart';
import 'suggestions.dart';

/// Null where there is none, such as on an iPhone.
final homeWidgetProvider = Provider<HomeWidget?>(
  (ref) => Platform.isAndroid ? const PlatformHomeWidget() : null,
);

/// Whether the user wants amounts on the home screen.
final homeAmountsProvider = StreamProvider<bool>(
  (ref) => ref.watch(settingsStoreProvider).watchHomeAmounts(),
);

/// Whether it may also offer what the user buys often.
final homeUsualProvider = StreamProvider<bool>(
  (ref) => ref.watch(settingsStoreProvider).watchHomeUsual(),
);

typedef HomeUsual = ({UsualExpense usual, CategoryRow category});

/// Those with an amount of their own, the likeliest first. Null while that is not
/// known, and empty when they are not wanted.
final homeUsualsProvider = Provider.autoDispose<List<HomeUsual>?>((ref) {
  final isWanted = ref.watch(homeUsualProvider).value;
  if (isWanted == null) return null;
  if (!isWanted) return const [];
  final history = ref.watch(historyProvider).value;
  final choices = ref.watch(choicesProvider).value;
  final rows = ref.watch(categoriesProvider).value;
  if (history == null || choices == null || rows == null) return null;
  // Turned off under Suggestions counts here too.
  if (!choices.wants(SuggestionKind.usual)) return const [];
  final categories = suggestedCategories(rows);
  final today = ref.watch(todayProvider);
  final now = ref.read(clockProvider)();
  return [
    for (final usual in usualExpenses(
      history,
      today: today,
      day: today,
      minute: now.hour * 60 + now.minute,
      offered: {...categories.keys},
      isHidden: (key) => choices.saidNo(SuggestionKind.usual, key),
    ))
      if (usual.amount != null)
        (usual: usual, category: categories[usual.categoryId]!),
  ].take(3).toList();
});

/// Puts one into words.
HomeWidgetUsual homeWidgetUsual(
  Texts texts,
  HomeUsual one,
  MoneyFormat format,
) {
  final (:usual, :category) = one;
  final look = category.look;
  final name = usual.label.isNotEmpty
      ? usual.label
      : categoryName(texts, name: look.name, builtIn: look.builtIn);
  // Many type it small. The expense gets the note as the user writes it.
  final first = name.characters.first;
  return HomeWidgetUsual(
    key: usual.key,
    label: '${first.toUpperCase()}${name.substring(first.length)}',
    text: format(usual.amount!),
    note: usual.label,
    amount: usual.amount!,
    categoryId: category.id,
    icon: categoryIcon(icon: look.icon, builtIn: look.builtIn).name,
  );
}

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
  final mayTell = ref.watch(mayTellPhoneProvider);
  if (mayTell == null) return null;
  if (!mayTell) return const NothingForHome();
  // While it is asked for again, the old answer may be wrong.
  final status = ref.watch(homeWidgetStatusProvider);
  final isUsed = status.isLoading ? null : status.value?.isUsed;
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
      : texts.perDay(format.roughly(day.perDay), day.perDayFor),
  lit: day.lit,
  isOver: day.isOver,
);
