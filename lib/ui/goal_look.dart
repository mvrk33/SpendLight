import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../l10n/app_localizations.dart';

String goalTypeName(Texts texts, GoalType type) => switch (type) {
  GoalType.need => texts.goalNeed,
  GoalType.want => texts.goalWant,
  GoalType.gift => texts.goalGift,
  GoalType.trip => texts.goalTrip,
  GoalType.emergency => texts.goalEmergency,
  GoalType.yearly => texts.goalYearly,
};

IconData goalIcon(GoalType type) => switch (type) {
  GoalType.need => Icons.home_repair_service_outlined,
  GoalType.want => Icons.star_outline,
  GoalType.gift => Icons.card_giftcard_outlined,
  GoalType.trip => Icons.flight_outlined,
  GoalType.emergency => Icons.umbrella_outlined,
  GoalType.yearly => Icons.event_repeat_outlined,
};
