/// What is being spent right now and kept in view by the phone: on a festival or
/// trip that is going on, or while shopping with a limit just for now.
///
/// Only the user starts one, there is never more than one, and it ends by itself
/// with its last day.
library;

import 'calendar.dart';
import 'models.dart';
import 'occasions.dart';

/// What the user wants to keep in view. It holds no amount that was spent, only
/// where to find that.
sealed class LiveChoice {
  const LiveChoice({
    required this.id,
    required this.isOnLockScreen,
    required this.hasDetails,
  });

  /// When it was started, in UTC milliseconds. No other one has the same.
  final int id;

  /// Whether others can read it on the locked phone. Not unless the user said so.
  final bool isOnLockScreen;

  /// Whether it also names the last expenses. Not unless the user said so.
  final bool hasDetails;

  /// Reads what [toStored] wrote. What is damaged is no choice.
  static LiveChoice? fromStored(Object? stored) {
    if (stored is! Map) return null;
    final id = stored['id'];
    final isOnLockScreen = stored['lock'] == true;
    final hasDetails = stored['details'] == true;
    if (id is! int) return null;
    return switch (stored) {
      {'occasion': final String occasionId} => LiveOccasion(
        id: id,
        occasionId: occasionId,
        isOnLockScreen: isOnLockScreen,
        hasDetails: hasDetails,
      ),
      {'limit': final int limit, 'day': final String day} when limit > 0 =>
        switch (Day.tryParse(day)) {
          final day? => LiveShopping(
            id: id,
            limit: limit,
            day: day,
            isOnLockScreen: isOnLockScreen,
            hasDetails: hasDetails,
          ),
          null => null,
        },
      _ => null,
    };
  }

  Map<String, Object?> toStored();

  /// The same one, with another answer to one of the questions.
  LiveChoice changed({bool? isOnLockScreen, bool? hasDetails});
}

final class LiveOccasion extends LiveChoice {
  const LiveOccasion({
    required super.id,
    required this.occasionId,
    super.isOnLockScreen = false,
    super.hasDetails = false,
  });

  final String occasionId;

  @override
  Map<String, Object?> toStored() => {
    'id': id,
    'occasion': occasionId,
    'lock': isOnLockScreen,
    'details': hasDetails,
  };

  @override
  LiveOccasion changed({bool? isOnLockScreen, bool? hasDetails}) =>
      LiveOccasion(
        id: id,
        occasionId: occasionId,
        isOnLockScreen: isOnLockScreen ?? this.isOnLockScreen,
        hasDetails: hasDetails ?? this.hasDetails,
      );
}

final class LiveShopping extends LiveChoice {
  const LiveShopping({
    required super.id,
    required this.limit,
    required this.day,
    super.isOnLockScreen = false,
    super.hasDetails = false,
  });

  final int limit;

  /// It is over with this day.
  final Day day;

  @override
  Map<String, Object?> toStored() => {
    'id': id,
    'limit': limit,
    'day': '$day',
    'lock': isOnLockScreen,
    'details': hasDetails,
  };

  @override
  LiveShopping changed({bool? isOnLockScreen, bool? hasDetails}) =>
      LiveShopping(
        id: id,
        limit: limit,
        day: day,
        isOnLockScreen: isOnLockScreen ?? this.isOnLockScreen,
        hasDetails: hasDetails ?? this.hasDetails,
      );
}

/// How long before its first day an occasion can be started, for the way there.
const liveDaysAhead = 2;

/// Whether an occasion can be kept in view: while it is going on, or shortly
/// before. Never for days until something that is still far away.
bool mayKeepInView({
  required Day start,
  required Day? end,
  required bool isDone,
  required Day today,
}) {
  if (isDone) return false;
  final (:phase, :days) = occasionTime(start: start, end: end, today: today);
  return switch (phase) {
    OccasionPhase.ahead => days <= liveDaysAhead,
    OccasionPhase.running => true,
    OccasionPhase.past => false,
  };
}

/// An expense, or a cost that still has to be paid. Without a [name] it is known
/// by its category: [categoryName], or else the built-in one. All of them can be
/// missing.
typedef LiveExpense = ({
  String name,
  String? categoryName,
  String? builtIn,
  String? icon,
  int amount,
});

/// Up to three expenses, the latest first, and the next cost of an occasion.
/// Empty unless the user wants them in view.
typedef LiveDetails = ({List<LiveExpense> latest, LiveExpense? next});

const noLiveDetails = (latest: <LiveExpense>[], next: null);

/// How many of the last expenses there is room for.
const liveLatest = 3;

/// What there is to show. The amounts come from the stores.
final class LiveState {
  const LiveState({
    required this.id,
    required this.name,
    required this.kind,
    required this.hasBegun,
    required this.spent,
    required this.budget,
    required this.until,
    required this.isOnLockScreen,
    this.details = noLiveDetails,
  });

  /// Null when [choice] is over.
  static LiveState? shopping(
    LiveShopping choice, {
    required int spent,
    required Day today,
    LiveDetails details = noLiveDetails,
  }) => choice.day != today
      ? null
      : LiveState(
          id: choice.id,
          name: null,
          kind: null,
          hasBegun: true,
          spent: spent,
          budget: choice.limit,
          until: choice.day,
          isOnLockScreen: choice.isOnLockScreen,
          details: choice.hasDetails ? details : noLiveDetails,
        );

  /// Null when it cannot be kept in view any more, such as after it was finished
  /// or put off.
  static LiveState? occasion(
    LiveOccasion choice, {
    required String name,
    required OccasionKind kind,
    required Day start,
    required Day? end,
    required bool isDone,
    required int spent,
    required int? budget,
    required Day today,
    LiveDetails details = noLiveDetails,
  }) => !mayKeepInView(start: start, end: end, isDone: isDone, today: today)
      ? null
      : LiveState(
          id: choice.id,
          name: name,
          kind: kind,
          hasBegun: start <= today,
          spent: spent,
          budget: budget,
          until: end == null || end < start ? start : end,
          isOnLockScreen: choice.isOnLockScreen,
          details: choice.hasDetails ? details : noLiveDetails,
        );

  /// The parts [done] counts in.
  static const whole = 1000;

  final int id;

  /// Null while shopping.
  final String? name;

  /// Null while shopping.
  final OccasionKind? kind;

  /// False on the way there.
  final bool hasBegun;
  final int spent;

  /// Null without one.
  final int? budget;

  /// The last day.
  final Day until;
  final bool isOnLockScreen;
  final LiveDetails details;

  /// What is left of the budget. Below zero when more was spent, and null
  /// without a budget.
  int? get left => switch (budget) {
    final budget? when budget > 0 => budget - spent,
    _ => null,
  };

  bool get isOver => (left ?? 0) < 0;

  /// Where the budget ends in a bar of [whole] that is full because more was
  /// spent. Null while it is not.
  int? get limit =>
      isOver ? (budget! * whole ~/ spent).clamp(1, whole - 1) : null;

  /// How much of the budget is spent, out of [whole]. Null without one.
  int? get done => switch (budget) {
    final budget? when budget > 0 =>
      spent <= 0
          ? 0
          : spent >= budget
          ? whole
          : spent * whole ~/ budget,
    _ => null,
  };
}

/// What the phone may keep in view. Null, in place of one of these, means that
/// this is not known right now and that nothing may change.
sealed class LivePlan {
  const LivePlan();
}

/// Nothing. With an [overId] when that one is over, so that it never comes back.
final class NothingLive extends LivePlan {
  const NothingLive([this.overId]);

  final int? overId;
}

final class LiveNow extends LivePlan {
  const LiveNow(this.state);

  final LiveState state;
}
