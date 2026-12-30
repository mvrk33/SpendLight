import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/calendar.dart';
import '../../domain/festivals.dart';
import '../../domain/models.dart';
import '../../domain/occasions.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/dates.dart';
import '../../ui/festival_look.dart';
import '../../ui/money_format.dart';

String starterName(Texts texts, Starter starter) => switch (starter) {
  Starter.diwali => texts.occasionDiwali,
  Starter.eid => texts.occasionEid,
  Starter.christmas => texts.occasionChristmas,
  Starter.durgaPuja => texts.occasionDurgaPuja,
  Starter.onam => texts.occasionOnam,
  Starter.pongal => texts.occasionPongal,
  Starter.wedding => texts.occasionWedding,
  Starter.housewarming => texts.occasionHousewarming,
  Starter.birthday => texts.occasionBirthday,
  Starter.trip => texts.occasionTrip,
  Starter.other => texts.occasionOther,
};

/// What an occasion of [kind] with this [name] usually needs: "Diwali 2027" is
/// Diwali. Null when the name does not say which festival or party it is. It is
/// looked for in each of [languages].
Starter? starterFor(OccasionKind? kind, String name, List<Texts> languages) {
  final starters = Starter.values.where((starter) => starter.kind == kind);
  if (starters.length < 2) return starters.firstOrNull;
  final lower = name.toLowerCase();
  return starters
      .where(
        (starter) => languages.any(
          (texts) => lower.contains(starterName(texts, starter).toLowerCase()),
        ),
      )
      .firstOrNull;
}

String starterCostName(Texts texts, StarterCost cost) => switch (cost) {
  StarterCost.clothes => texts.costClothes,
  StarterCost.sweets => texts.costSweets,
  StarterCost.gifts => texts.costGifts,
  StarterCost.lights => texts.costLights,
  StarterCost.decorations => texts.costDecorations,
  StarterCost.flowers => texts.costFlowers,
  StarterCost.pujaItems => texts.costPujaItems,
  StarterCost.crackers => texts.costCrackers,
  StarterCost.cleaning => texts.costCleaning,
  StarterCost.helpers => texts.costHelpers,
  StarterCost.travel => texts.costTravel,
  StarterCost.feast => texts.costFeast,
  StarterCost.eidi => texts.costEidi,
  StarterCost.charity => texts.costCharity,
  StarterCost.tree => texts.costTree,
  StarterCost.cake => texts.costCake,
  StarterCost.pandal => texts.costPandal,
  StarterCost.eatingOut => texts.costEatingOut,
  StarterCost.potAndRice => texts.costPotAndRice,
  StarterCost.hall => texts.costHall,
  StarterCost.catering => texts.costCatering,
  StarterCost.jewellery => texts.costJewellery,
  StarterCost.photos => texts.costPhotos,
  StarterCost.invitations => texts.costInvitations,
  StarterCost.priest => texts.costPriest,
  StarterCost.music => texts.costMusic,
  StarterCost.makeUp => texts.costMakeUp,
  StarterCost.guestStay => texts.costGuestStay,
  StarterCost.returnGifts => texts.costReturnGifts,
  StarterCost.furniture => texts.costFurniture,
  StarterCost.tickets => texts.costTickets,
  StarterCost.stay => texts.costStay,
  StarterCost.localTravel => texts.costLocalTravel,
  StarterCost.sights => texts.costSights,
  StarterCost.souvenirs => texts.costSouvenirs,
};

/// The days of an occasion, with the year only once.
String occasionDates(BuildContext context, Day start, Day? end) => end == null
    ? fullDate(context, start)
    : '${start.year == end.year ? shortDate(context, start) : fullDate(context, start)}'
          ' – ${fullDate(context, end)}';

/// What stands below a cost: what is still open, or how it went. The [amount]
/// beside it is what was paid, or as long as nothing was, what is planned. Null
/// when there is neither.
({String details, int? amount}) costLine(
  Texts texts,
  OccasionCost cost,
  MoneyFormat format, {
  int? lastTime,
}) {
  final last = lastTime == null
      ? null
      : texts.occasionCostLast(format(lastTime));
  if (cost.spent == 0 && !cost.isSettled) {
    return cost.planned == 0
        ? (details: last ?? texts.occasionCostNoAmount, amount: null)
        : (
            details: [texts.occasionCostPlan, ?last].join(', '),
            amount: cost.planned,
          );
  }
  return (
    details: cost.spent == 0
        ? texts.occasionCostNothing
        : cost.open > 0
        ? texts.occasionCostOpen(format(cost.open))
        : cost.over > 0
        ? texts.occasionCostOver(format(cost.over))
        : cost.under > 0
        ? texts.occasionCostUnder(format(cost.under))
        : cost.planned == 0
        ? texts.occasionCostPaid
        : texts.occasionCostExact,
    amount: cost.spent,
  );
}

/// How the budget will do, or did once everything is over. Null without one.
({String text, String amount})? budgetLine(
  Texts texts,
  OccasionView view,
  MoneyFormat format,
) {
  final spare = view.sum.spare;
  if (spare == null) return null;
  final amount = format(spare.abs());
  return (
    text: view.isDone
        ? finalLine(texts, spare, amount)
        : view.sum.open == 0
        ? spare >= 0
              ? texts.occasionSpare(amount)
              : texts.occasionIsOver(amount)
        : spare > 0
        ? texts.occasionWillSpare(amount)
        : spare < 0
        ? texts.occasionWillOver(amount)
        : texts.occasionWillFit,
    amount: amount,
  );
}

/// How far from the budget it ended. [amount] is the size of [spare].
String finalLine(Texts texts, int spare, String amount) => spare > 0
    ? texts.occasionUnder(amount)
    : spare < 0
    ? texts.occasionIsOver(amount)
    : texts.occasionExact;

/// How certain the day of a festival is.
String dayNote(BuildContext context, Festival festival, FestivalDate date) {
  final texts = Texts.of(context);
  return switch (date.certainty) {
    DateCertainty.official => texts.festivalDayKnown,
    DateCertainty.expected => texts.festivalDayExpected,
    DateCertainty.month || DateCertainty.year => texts.festivalDayOpen(
      festivalDay(context, festival, date),
    ),
  };
}
