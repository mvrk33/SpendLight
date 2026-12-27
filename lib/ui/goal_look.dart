import '../domain/models.dart';
import '../l10n/app_localizations.dart';
import 'goal_art.dart';
import 'icons.dart';

String goalTypeName(Texts texts, GoalType type) => switch (type) {
  GoalType.need => texts.goalNeed,
  GoalType.want => texts.goalWant,
  GoalType.gift => texts.goalGift,
  GoalType.trip => texts.goalTrip,
  GoalType.emergency => texts.goalEmergency,
  GoalType.yearly => texts.goalYearly,
};

AppIcon goalIcon(GoalType type) => switch (type) {
  GoalType.need => AppIcon.wrench,
  GoalType.want => AppIcon.star,
  GoalType.gift => AppIcon.gift,
  GoalType.trip => AppIcon.plane,
  GoalType.emergency => AppIcon.umbrella,
  GoalType.yearly => AppIcon.repeat,
};

/// The icon of one goal. A clear word in its [name] says more than its type, as
/// it does for the picture.
AppIcon goalIconFor(GoalType type, String name) =>
    switch (goalArt(type, name)) {
      GoalArt.phone => AppIcon.phone,
      GoalArt.home => AppIcon.home,
      _ => goalIcon(type),
    };
