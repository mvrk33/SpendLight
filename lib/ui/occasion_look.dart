import '../domain/models.dart';
import '../domain/occasions.dart';
import '../l10n/app_localizations.dart';
import 'icons.dart';

AppIcon occasionIcon(OccasionKind kind) => switch (kind) {
  OccasionKind.festival => AppIcon.fireworks,
  OccasionKind.wedding => AppIcon.rings,
  OccasionKind.party => AppIcon.gift,
  OccasionKind.trip => AppIcon.plane,
  OccasionKind.other => AppIcon.calendar,
};

/// How far away it is, which day of it this is, or how long it is over. [length]
/// is how many days it lasts.
String occasionWhen(Texts texts, OccasionTime time, {required int length}) =>
    switch (time.phase) {
      OccasionPhase.ahead => texts.occasionDaysToGo(time.days),
      OccasionPhase.running =>
        length > 1 ? texts.occasionDayOf(time.days, length) : texts.today,
      OccasionPhase.past => texts.occasionDaysAgo(time.days),
    };
