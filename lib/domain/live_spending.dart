/// What is being spent right now and kept in view by the phone: on a festival or
/// trip that is going on, or while shopping with a limit just for now.
///
/// Only the user starts one, there is never more than one, and it ends by itself
/// with its last day.
library;

import 'calendar.dart';
import 'occasions.dart';

/// What the user wants to keep in view. It holds no amount that was spent, only
/// where to find that.
sealed class LiveChoice {
  const LiveChoice({required this.id, required this.isOnLockScreen});

  /// When it was started, in UTC milliseconds. No other one has the same.
  final int id;

  /// Whether others can read it on the locked phone. Not unless the user said so.
  final bool isOnLockScreen;

  /// Reads what [toStored] wrote. What is damaged is no choice.
  static LiveChoice? fromStored(Object? stored) {
    if (stored is! Map) return null;
    final id = stored['id'];
    final isOnLockScreen = stored['lock'] == true;
    if (id is! int) return null;
    return switch (stored) {
      {'occasion': final String occasionId} => LiveOccasion(
        id: id,
        occasionId: occasionId,
        isOnLockScreen: isOnLockScreen,
      ),
      {'limit': final int limit, 'day': final String day} when limit > 0 =>
        switch (Day.tryParse(day)) {
          final day? => LiveShopping(
            id: id,
            limit: limit,
            day: day,
            isOnLockScreen: isOnLockScreen,
          ),
          null => null,
        },
      _ => null,
    };
  }

  Map<String, Object?> toStored();

  LiveChoice onLockScreen({required bool isShown});
}

final class LiveOccasion extends LiveChoice {
  const LiveOccasion({
    required super.id,
    required this.occasionId,
    super.isOnLockScreen = false,
  });

  final String occasionId;

  @override
  Map<String, Object?> toStored() => {
    'id': id,
    'occasion': occasionId,
    'lock': isOnLockScreen,
  };

  @override
  LiveOccasion onLockScreen({required bool isShown}) =>
      LiveOccasion(id: id, occasionId: occasionId, isOnLockScreen: isShown);
}

final class LiveShopping extends LiveChoice {
  const LiveShopping({
    required super.id,
    required this.limit,
    required this.day,
    super.isOnLockScreen = false,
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
  };

  @override
  LiveShopping onLockScreen({required bool isShown}) =>
      LiveShopping(id: id, limit: limit, day: day, isOnLockScreen: isShown);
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

/// What there is to show. The amounts come from the stores.
final class LiveState {
  const LiveState({
    required this.id,
    required this.name,
    required this.hasBegun,
    required this.spent,
    required this.budget,
    required this.until,
    required this.isOnLockScreen,
  });

  /// Null when [choice] is over.
  static LiveState? shopping(
    LiveShopping choice, {
    required int spent,
    required Day today,
  }) => choice.day != today
      ? null
      : LiveState(
          id: choice.id,
          name: null,
          hasBegun: true,
          spent: spent,
          budget: choice.limit,
          until: choice.day,
          isOnLockScreen: choice.isOnLockScreen,
        );

  /// Null when it cannot be kept in view any more, such as after it was finished
  /// or put off.
  static LiveState? occasion(
    LiveOccasion choice, {
    required String name,
    required Day start,
    required Day? end,
    required bool isDone,
    required int spent,
    required int? budget,
    required Day today,
  }) => !mayKeepInView(start: start, end: end, isDone: isDone, today: today)
      ? null
      : LiveState(
          id: choice.id,
          name: name,
          hasBegun: start <= today,
          spent: spent,
          budget: budget,
          until: end == null || end < start ? start : end,
          isOnLockScreen: choice.isOnLockScreen,
        );

  /// The parts [done] counts in.
  static const whole = 1000;

  final int id;

  /// Null while shopping.
  final String? name;

  /// False on the way there.
  final bool hasBegun;
  final int spent;

  /// Null without one.
  final int? budget;

  /// The last day.
  final Day until;
  final bool isOnLockScreen;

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
