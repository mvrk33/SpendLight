import '../domain/models.dart';
import '../l10n/app_localizations.dart';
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
