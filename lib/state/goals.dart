import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/goal_store.dart';
import '../data/stores/ledger_store.dart';
import '../domain/calendar.dart';
import '../domain/goal_plan.dart';
import '../domain/money.dart';
import '../domain/month_rules.dart';
import '../ui/goal_field.dart';
import 'providers.dart';

final goalStoreProvider = Provider(
  (ref) => GoalStore(ref.watch(databaseProvider)),
);

/// The month today is in, whichever one is on the Month screen.
final currentPeriodProvider = Provider<Period>((ref) {
  final calendar =
      ref.watch(calendarProvider).value ?? MonthCalendar(const StartDay(1));
  return calendar.containing(ref.watch(todayProvider));
});

/// Every goal, most important first, as of a month.
final goalsProvider = StreamProvider.autoDispose.family<List<GoalView>, Period>(
  (ref, period) => ref.watch(goalStoreProvider).watch(period),
);

/// How the monthly amount is shared out in a month. Null while loading.
final goalPlanProvider = Provider.autoDispose.family<GoalPlan?, Period>((
  ref,
  period,
) {
  final goals = ref.watch(goalsProvider(period)).value;
  final data = ref.watch(monthDataProvider(period)).value;
  final calendar = ref.watch(calendarProvider).value;
  if (goals == null || data == null || calendar == null) return null;
  return planGoals(
    plannedGoals(goals),
    data,
    calendar,
    data.summary(ref.watch(todayProvider)),
    exponent: ref.watch(moneyFormatProvider).exponent,
  );
});

/// The goals that take part in planning. [extra] is about to be set aside.
List<PlannedGoal> plannedGoals(
  List<GoalView> goals, {
  Map<String, int> extra = const {},
}) => [
  for (final view in goals)
    if (view.isActive)
      switch ((view.planned, extra[view.goal.id])) {
        (final planned, null) => planned,
        (final planned, final more?) => PlannedGoal(
          id: planned.id,
          missing: planned.missing,
          date: planned.date,
          monthly: planned.monthly,
          setAsideNow: planned.setAsideNow + more,
        ),
      },
];

GoalPlan planGoals(
  List<PlannedGoal> goals,
  MonthData data,
  MonthCalendar calendar,
  MonthSummary summary, {
  required int exponent,
}) => GoalPlan.of(
  goals,
  amount: data.goalAmount ?? 0,
  now: data.period,
  calendar: calendar,
  // Bills come first.
  most: summary.moneyIn - summary.fixed,
  free: summary.moneyIn - summary.fixed - summary.goals,
  step: pow10(exponent),
);

/// What a goal would get if it were [planned] like this. Shared out together with
/// all the others, so that nothing is promised that the list then does not show.
/// A new one comes last.
GoalShare shareIfPlanned(
  PlannedGoal planned,
  List<GoalView> goals,
  MonthData data,
  MonthCalendar calendar,
  MonthSummary summary, {
  required int exponent,
}) {
  final others = plannedGoals(goals);
  return planGoals(
    others.any((g) => g.id == planned.id)
        ? [for (final g in others) g.id == planned.id ? planned : g]
        : [...others, planned],
    data,
    calendar,
    summary,
    exponent: exponent,
  ).shares.firstWhere((s) => s.id == planned.id);
}

/// Goals that can pay for something. [current] is offered with the [used]
/// amount it already pays, and [back] returns to whichever goal pays. It and [chosen] stay even when they are empty.
List<GoalChoice> payingGoals(
  List<GoalView> goals, {
  String? current,
  String? chosen,
  int used = 0,
  int back = 0,
}) => [
  for (final view in goals)
    if (view.balance > 0 || view.goal.id == current || view.goal.id == chosen)
      (
        id: view.goal.id,
        name: view.goal.name,
        available: view.balance + back + (view.goal.id == current ? used : 0),
      ),
];

/// Goals that money can go to, most important first. [chosen] always stays.
List<GoalChoice> openGoals(List<GoalView> goals, {String? chosen}) => [
  for (final view in goals)
    if ((view.isActive && view.missing > 0) || view.goal.id == chosen)
      (id: view.goal.id, name: view.goal.name, available: view.missing),
];
