/// A festival, a wedding or the like: one budget with its own list of costs.
///
/// Nothing here changes what is left to spend. An occasion only groups expenses
/// that already count in their own months.
library;

import 'calendar.dart';
import 'models.dart';
import 'note_key.dart';

/// Which occasion an expense is for, and which of its costs. Both are null for
/// an ordinary expense.
typedef OccasionPlace = ({String? id, String? costId});

const nowhere = (id: null, costId: null);

/// One cost of an occasion, with what was really paid for it.
final class OccasionCost {
  const OccasionCost({
    required this.planned,
    required this.spent,
    this.isSettled = false,
  });

  /// Zero as long as no amount was planned.
  final int planned;

  /// After money that came back. What a goal paid is in it as well.
  final int spent;

  /// Nothing more will be paid for it.
  final bool isSettled;

  /// What is probably still to be paid.
  int get open => isSettled || spent >= planned ? 0 : planned - spent;

  int get over => planned > 0 && spent > planned ? spent - planned : 0;

  /// Only known once it is settled. Until then the rest is still open.
  int get under => isSettled && spent < planned ? planned - spent : 0;

  OccasionCost get settled =>
      OccasionCost(planned: planned, spent: spent, isSettled: true);
}

/// An occasion as a whole.
final class OccasionSum {
  const OccasionSum({
    required this.budget,
    required this.costs,
    required this.other,
  });

  /// Null when none was chosen.
  final int? budget;
  final List<OccasionCost> costs;

  /// Spent on it without being one of its [costs].
  final int other;

  int get planned => costs.fold(0, (sum, cost) => sum + cost.planned);
  int get spent => costs.fold(other, (sum, cost) => sum + cost.spent);
  int get open => costs.fold(0, (sum, cost) => sum + cost.open);

  /// What it costs in the end, if the rest costs what was planned.
  int get expected => spent + open;

  /// What the budget has left after [expected]. Below zero when it is not
  /// enough, and null without a budget.
  int? get spare => switch (budget) {
    final budget? => budget - expected,
    null => null,
  };
}

enum OccasionPhase { ahead, running, past }

/// Where an occasion stands on a day. [days] is how many are still to go, which
/// day of it this is, or how many have passed since the last one.
typedef OccasionTime = ({OccasionPhase phase, int days});

OccasionTime occasionTime({
  required Day start,
  required Day? end,
  required Day today,
}) {
  final last = end == null || end < start ? start : end;
  return today < start
      ? (phase: OccasionPhase.ahead, days: start.daysSince(today))
      : today > last
      ? (phase: OccasionPhase.past, days: today.daysSince(last))
      : (phase: OccasionPhase.running, days: today.daysSince(start) + 1);
}

/// Whether an expense of these days may well be for it, so that the page for an
/// expense asks. A wedding is paid for long before, and the last bills of
/// anything come a little later.
bool isOccasionNear({
  required OccasionKind kind,
  required Day start,
  required Day? end,
  required Day today,
}) {
  final (:phase, :days) = occasionTime(start: start, end: end, today: today);
  return switch (phase) {
    OccasionPhase.ahead =>
      days <=
          switch (kind) {
            OccasionKind.wedding => 180,
            OccasionKind.trip => 60,
            _ => 30,
          },
    OccasionPhase.running => true,
    OccasionPhase.past => days <= 14,
  };
}

/// An earlier occasion, and what was paid for each of its costs, by name.
typedef PastOccasion = ({
  String name,
  OccasionKind kind,
  Day start,
  List<({String name, int paid})> costs,
});

/// What the costs of an occasion came to the last time, by [nameKey] of their
/// names. It is always looked up and never stored, so that a later correction
/// counts here too. The last time is the latest earlier occasion of the same
/// name, whatever year is in it. Empty when there is none.
Map<String, int> paidLastTime({
  required String name,
  required OccasionKind kind,
  required Day start,
  required Iterable<PastOccasion> others,
}) {
  final key = noteKey(name);
  if (key.isEmpty) return const {};
  PastOccasion? last;
  for (final other in others) {
    if (other.kind != kind || other.start >= start) continue;
    if (noteKey(other.name) != key) continue;
    if (last == null || other.start > last.start) last = other;
  }
  final paid = <String, int>{};
  for (final cost in last?.costs ?? const <({String name, int paid})>[]) {
    final cleaned = nameKey(cost.name);
    if (cost.paid <= 0 || cleaned.isEmpty) continue;
    paid[cleaned] = (paid[cleaned] ?? 0) + cost.paid;
  }
  return paid;
}

final _year = RegExp(r'(?<!\d)[12]\d{3}(?!\d)');

/// The years that are named in [name], such as 2027 in "Diwali 2027".
Set<int> yearsIn(String name) => {
  for (final match in _year.allMatches(name)) int.parse(match[0]!),
};

/// The next occasion after one that started on [start]: a year later, and then
/// as many more as it takes to be ahead again. Festivals move, so this is only
/// a day to begin with, unless [festival] knows the right one: the day it is on
/// next, and the day the festival was on then, see `dayLike`.
({Day start, Day? end, String name}) nextOccasion({
  required String name,
  required Day start,
  required Day? end,
  required Day today,
  ({Day day, Day was})? festival,
}) {
  var years = 1;
  while (Day.clamped(start.year + years, start.month, start.day) < today) {
    years++;
  }
  var next = Day.clamped(start.year + years, start.month, start.day);
  if (festival != null) {
    // Some come twice in a year, and then the year stays.
    years = festival.day.year - festival.was.year;
    next = festival.day;
  }
  // "New Year 2027" begins in 2026, and a trip can end in the next year.
  final named = {start.year, start.year + 1};
  return (
    start: next,
    // As many days as before, also across a leap day.
    end: end == null ? null : next.addDays(end.daysSince(start)),
    // "Diwali 2026" becomes "Diwali 2027".
    name: name.replaceAllMapped(_year, (match) {
      final year = int.parse(match[0]!);
      return '${named.contains(year) ? year + years : year}';
    }),
  );
}

/// Costs that many occasions have, each with the built-in category it usually
/// belongs to. Only names to begin with: the app never makes up an amount.
enum StarterCost {
  clothes('shopping'),
  sweets('groceries'),
  gifts('gifts'),
  lights('home'),
  decorations('home'),
  flowers('home'),
  pujaItems('family'),
  crackers('fun'),
  cleaning('home'),
  helpers('gifts'),
  travel('transport'),
  feast('groceries'),
  eidi('gifts'),
  charity('gifts'),
  tree('home'),
  cake('eatingOut'),
  pandal('family'),
  eatingOut('eatingOut'),
  potAndRice('groceries'),
  hall('family'),
  catering('eatingOut'),
  jewellery('shopping'),
  photos('fun'),
  invitations('family'),
  priest('family'),
  music('fun'),
  makeUp('shopping'),
  guestStay('family'),
  returnGifts('gifts'),
  furniture('home'),
  tickets('transport'),
  stay('fun'),
  localTravel('transport'),
  sights('fun'),
  souvenirs('shopping');

  const StarterCost(this._category);

  final String _category;

  String get categoryId => 'builtin-$_category';
}

/// Occasions to begin with, and what they usually need.
enum Starter {
  diwali(OccasionKind.festival, [
    StarterCost.clothes,
    StarterCost.sweets,
    StarterCost.gifts,
    StarterCost.lights,
    StarterCost.pujaItems,
    StarterCost.crackers,
    StarterCost.cleaning,
    StarterCost.helpers,
    StarterCost.travel,
  ]),
  eid(OccasionKind.festival, [
    StarterCost.clothes,
    StarterCost.feast,
    StarterCost.sweets,
    StarterCost.eidi,
    StarterCost.charity,
    StarterCost.gifts,
    StarterCost.travel,
  ]),
  christmas(OccasionKind.festival, [
    StarterCost.gifts,
    StarterCost.tree,
    StarterCost.cake,
    StarterCost.feast,
    StarterCost.clothes,
    StarterCost.charity,
    StarterCost.travel,
  ]),
  durgaPuja(OccasionKind.festival, [
    StarterCost.clothes,
    StarterCost.pandal,
    StarterCost.eatingOut,
    StarterCost.sweets,
    StarterCost.gifts,
    StarterCost.travel,
  ]),
  onam(OccasionKind.festival, [
    StarterCost.clothes,
    StarterCost.feast,
    StarterCost.flowers,
    StarterCost.gifts,
    StarterCost.travel,
  ]),
  pongal(OccasionKind.festival, [
    StarterCost.potAndRice,
    StarterCost.clothes,
    StarterCost.flowers,
    StarterCost.pujaItems,
    StarterCost.gifts,
    StarterCost.travel,
  ]),
  wedding(OccasionKind.wedding, [
    StarterCost.hall,
    StarterCost.catering,
    StarterCost.clothes,
    StarterCost.jewellery,
    StarterCost.decorations,
    StarterCost.photos,
    StarterCost.invitations,
    StarterCost.priest,
    StarterCost.music,
    StarterCost.makeUp,
    StarterCost.guestStay,
    StarterCost.gifts,
  ]),
  housewarming(OccasionKind.party, [
    StarterCost.priest,
    StarterCost.pujaItems,
    StarterCost.catering,
    StarterCost.decorations,
    StarterCost.invitations,
    StarterCost.returnGifts,
    StarterCost.furniture,
  ]),
  birthday(OccasionKind.party, [
    StarterCost.cake,
    StarterCost.catering,
    StarterCost.decorations,
    StarterCost.gifts,
    StarterCost.returnGifts,
    StarterCost.hall,
  ]),
  trip(OccasionKind.trip, [
    StarterCost.tickets,
    StarterCost.stay,
    StarterCost.eatingOut,
    StarterCost.localTravel,
    StarterCost.sights,
    StarterCost.souvenirs,
  ]),
  other(OccasionKind.other, []);

  const Starter(this.kind, this.costs);

  final OccasionKind kind;
  final List<StarterCost> costs;
}
