import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stores/goal_store.dart';
import '../data/stores/occasion_store.dart';
import '../domain/calendar.dart';
import '../domain/festivals.dart';
import '../domain/models.dart';
import '../domain/note_key.dart';
import '../domain/occasions.dart';
import '../domain/suggestions.dart';
import '../l10n/app_localizations.dart';
import '../ui/festival_look.dart';
import 'goals.dart';
import 'language.dart';
import 'occasions.dart';
import 'providers.dart';
import 'suggestions.dart';

/// The dates of all festivals. They are part of the app and never fetched.
/// Without them everything works as it did before there were any.
final festivalListProvider = FutureProvider<FestivalList>((ref) async {
  try {
    return FestivalList.fromJson(
      jsonDecode(
        await rootBundle.loadString(
          'assets/festivals/festivals.json',
          // It is read once, and kept here.
          cache: false,
        ),
      ),
    );
  } on Object {
    return FestivalList.none;
  }
});

/// In every language, because an occasion may have been named before another one
/// was chosen.
final _festivalNamesProvider = Provider<FestivalNames>((ref) {
  final languages = [for (final l in Texts.supportedLocales) lookupTexts(l)];
  return FestivalNames({
    for (final festival
        in ref.watch(festivalListProvider).value?.festivals ??
            const <Festival>[])
      festival.key: [
        for (final texts in languages) ?festivalName(texts, festival.key),
      ],
  });
});

/// What the user has chosen, null until then.
final _ownGroupsProvider = StreamProvider<Set<FestivalGroup>?>(
  (ref) => ref.watch(settingsStoreProvider).watchFestivalGroups(),
);

/// Whose festivals are listed. Null while loading.
final festivalGroupsProvider = Provider<Set<FestivalGroup>?>((ref) {
  final own = ref.watch(_ownGroupsProvider);
  if (!own.hasValue) return null;
  return own.value ?? usualGroups(ref.watch(appLocaleProvider).languageCode);
});

final _festivalLinksProvider = StreamProvider<Map<String, String>>(
  (ref) => ref.watch(settingsStoreProvider).watchFestivalLinks(),
);

/// Which festival each occasion is, by the ID of the occasion. Null while that
/// is not known.
final festivalMatchesProvider =
    Provider.autoDispose<Map<String, FestivalMatch>?>((ref) {
      final occasions = ref.watch(occasionsProvider).value;
      final links = ref.watch(_festivalLinksProvider).value;
      final list = ref.watch(festivalListProvider).value;
      if (occasions == null || links == null || list == null) return null;
      final names = ref.watch(_festivalNamesProvider);
      return {
        for (final view in occasions)
          view.id: ?matchFestival(
            name: view.name,
            kind: view.row.kind,
            start: view.row.startDay,
            end: view.row.endDay,
            list: list,
            names: names,
            linked: links[view.id],
          ),
      };
    });

/// Whether the app may offer something for festivals.
final wantsFestivalHelpProvider = Provider.autoDispose<bool>(
  (ref) =>
      ref.watch(choicesProvider).value?.wants(SuggestionKind.festivals) ??
      false,
);

/// A day in the list: a festival, something the user has planned, or both.
final class DatedEvent {
  const DatedEvent({
    required this.today,
    this.festival,
    this.date,
    this.occasion,
    this.last,
  }) : assert(date != null || occasion != null);

  final Day today;

  /// Null for a wedding, a trip and the like.
  final Festival? festival;

  /// Null when the list has no date for it.
  final FestivalDate? date;

  /// What the user has planned for it.
  final OccasionView? occasion;

  /// The time before this one, if something was spent on it.
  final OccasionView? last;

  Day get start => occasion?.row.startDay ?? date!.start;

  bool get isOver => occasion?.isOver(today) ?? false;

  /// Where it stands in the list. A festival of which only the year is known
  /// comes after everything of that year, and so does what is over and only
  /// waits to be finished.
  Day get _place => isOver
      ? Day(today.year, 12, 31)
      : occasion == null && date!.certainty == DateCertainty.year
      ? date!.end
      : start;

  /// Null where the day is not known, because then no number would be true.
  OccasionTime? get time => switch ((occasion, date)) {
    (final occasion?, _) => occasion.time(today),
    (null, final date?) when date.hasDay => occasionTime(
      start: date.start,
      end: date.end,
      today: today,
    ),
    _ => null,
  };
}

/// The latest time before [start] on which something was spent, of the festival
/// with this [key] or of the same name. It has to be over, or the amount would
/// still grow.
OccasionView? lastTimeOf(
  Iterable<OccasionView> all,
  Map<String, FestivalMatch> matches, {
  required Day start,
  required Day today,
  String? key,
  OccasionView? like,
}) {
  final name = like == null ? '' : noteKey(like.name);
  OccasionView? last;
  for (final view in all) {
    if (view.id == like?.id || view.sum.spent <= 0) continue;
    if (!view.isDone && !view.isOver(today)) continue;
    if (view.row.startDay >= start.addDays(-45)) continue;
    final isSame = key != null
        ? matches[view.id]?.festival.key == key
        : name.isNotEmpty &&
              view.row.kind == like!.row.kind &&
              noteKey(view.name) == name;
    if (!isSame) continue;
    if (last == null || view.row.startDay > last.row.startDay) last = view;
  }
  return last;
}

/// Everything ahead: each date of the festivals that are chosen or planned, and
/// what else the user has planned, by day. Null while loading.
final _eventsAheadProvider = Provider.autoDispose<List<DatedEvent>?>((ref) {
  final list = ref.watch(festivalListProvider).value;
  final groups = ref.watch(festivalGroupsProvider);
  final matches = ref.watch(festivalMatchesProvider);
  final all = ref.watch(occasionsProvider).value;
  if (list == null || groups == null || matches == null || all == null) {
    return null;
  }
  final today = ref.watch(todayProvider);
  final texts = ref.watch(textsProvider);

  // One that is still open comes before one that was finished. Two festivals can
  // be on the same day.
  final planned = <(String, FestivalDate), OccasionView>{};
  for (final view in [
    ...all.where((view) => !view.isDone),
    ...all.where((view) => view.isDone),
  ]) {
    if (matches[view.id] case (:final festival, :final date?)) {
      planned[(festival.key, date)] ??= view;
    }
  }

  final listed = <String>{};
  final events = [
    for (final festival in list.festivals)
      // A newer list may have one that this version cannot name.
      if (festivalName(texts, festival.key) != null)
        for (final date in festival.dates)
          if (date.end >= today)
            if ((
                  planned[(festival.key, date)],
                  lastTimeOf(
                    all,
                    matches,
                    start: date.start,
                    today: today,
                    key: festival.key,
                  ),
                )
                // Also one that nobody chose, once it was paid for.
                case (final view, final last)
                when view != null ||
                    last != null ||
                    festival.groups.intersection(groups).isNotEmpty)
              () {
                if (view != null) listed.add(view.id);
                return DatedEvent(
                  today: today,
                  festival: festival,
                  date: date,
                  occasion: view,
                  last: last,
                );
              }(),
    for (final view in all)
      if (!view.isDone && !listed.contains(view.id))
        DatedEvent(
          today: today,
          festival: matches[view.id]?.festival,
          occasion: view,
        ),
  ];
  return events..sort((a, b) {
    final order = a._place.compareTo(b._place);
    return order != 0 ? order : a.start.compareTo(b.start);
  });
});

/// The years that have something ahead, the current one first. What is over but
/// not finished stands in the first of them.
final eventYearsProvider = Provider.autoDispose<List<int>>(
  (ref) => {
    for (final event in ref.watch(_eventsAheadProvider) ?? const <DatedEvent>[])
      math.max(event.start.year, ref.watch(todayProvider).year),
  }.toList()..sort(),
);

final eventsOfYearProvider = Provider.autoDispose
    .family<List<DatedEvent>?, int>((ref, year) {
      final events = ref.watch(_eventsAheadProvider);
      if (events == null) return null;
      final now = ref.watch(todayProvider).year;
      return [
        for (final event in events)
          if (math.max(event.start.year, now) == year) event,
      ];
    });

/// What is really set aside for each open occasion, by its ID: money in its
/// goal, and never more than the occasion still needs. What a goal holds is
/// shared out to those it saves for in the order of their days, so that none of
/// it is there twice. One without any amount gets what is left after that.
final keptForProvider = Provider.autoDispose<Map<String, int>>((ref) {
  final today = ref.watch(todayProvider);
  final goals = {
    for (final view
        in ref.watch(goalsProvider(ref.watch(currentPeriodProvider))).value ??
            const <GoalView>[])
      view.goal.id: view.balance,
  };
  final kept = <String, int>{};
  // In the order of their days.
  final open = [
    for (final view
        in ref.watch(occasionsProvider).value ?? const <OccasionView>[])
      if (!view.isDone && !view.isOver(today))
        (view: view, needed: stillNeeded(view)),
  ];
  for (final (:view, :needed) in [
    ...open.where((one) => one.needed != null),
    ...open.where((one) => one.needed == null),
  ]) {
    final balance = goals[view.goalId] ?? 0;
    final amount = needed == null ? balance : math.min(balance, needed);
    if (amount <= 0) continue;
    kept[view.id] = amount;
    goals[view.goalId!] = balance - amount;
  }
  return kept;
});

/// Whether all that the planned festivals of a month still need is set aside.
/// False as long as one of them has no amount, because then nobody knows.
final areFestivalsKeptProvider = Provider.autoDispose.family<bool, Period>((
  ref,
  period,
) {
  final kept = ref.watch(keptForProvider);
  final planned = [
    for (final event in ref.watch(festivalsOfMonthProvider(period)))
      ?event.occasion,
  ];
  return planned.any((view) => kept.containsKey(view.id)) &&
      planned.every(
        (view) => switch (stillNeeded(view)) {
          final needed? => (kept[view.id] ?? 0) >= needed,
          null => false,
        },
      );
});

/// What an occasion still costs by its budget, or by what was planned. Null
/// when the user has said neither.
int? stillNeeded(OccasionView view) {
  final OccasionSum(:budget, :planned, :spent, :open) = view.sum;
  if (budget != null) return math.max(budget - spent, 0);
  return planned > 0 ? open : null;
}

/// The festivals of a month: what is planned, and what is offered because it was
/// paid for the last time or because the user chose whose festivals to see. A
/// month that is over has none.
final festivalsOfMonthProvider = Provider.autoDispose
    .family<List<DatedEvent>, Period>((ref, period) {
      final events = ref.watch(_eventsAheadProvider) ?? const <DatedEvent>[];
      final offers = ref.watch(wantsFestivalHelpProvider);
      final hasChosen = ref.watch(_ownGroupsProvider).value != null;
      const most = 3;

      bool isIn(DatedEvent event) {
        final view = event.occasion;
        if (view == null && !event.date!.hasDay) return false;
        final end = view == null
            ? event.date!.end
            : view.row.endDay ?? view.row.startDay;
        return event.start < period.end && end >= period.start;
      }

      int? rank(DatedEvent event) {
        if (event.occasion case final view?) {
          return !view.isDone &&
                  !view.isOver(event.today) &&
                  (event.festival != null ||
                      view.row.kind == OccasionKind.festival)
              ? 0
              : null;
        }
        if (!offers) return null;
        if (event.last != null) return 1;
        // Nobody who never asked for festivals is shown any.
        // What began long ago is no news either.
        return hasChosen &&
                event.festival!.weight >= 3 &&
                event.start >= period.start
            ? 2
            : null;
      }

      final ranked = [
        for (final event in events)
          if (isIn(event))
            if (rank(event) case final rank?) (rank: rank, event: event),
      ];
      final chosen = [
        for (var rank = 0; rank < 3; rank++)
          for (final one in ranked)
            if (one.rank == rank) one.event,
      ].take(math.max(most, ranked.where((one) => one.rank == 0).length));
      return chosen.toList()..sort((a, b) => a._place.compareTo(b._place));
    });

/// The time before an occasion, for the offer to plan the same again.
final lastTimeProvider = Provider.autoDispose.family<OccasionView?, String>((
  ref,
  id,
) {
  final all = ref.watch(occasionsProvider).value;
  final matches = ref.watch(festivalMatchesProvider);
  final view = all?.where((o) => o.id == id).firstOrNull;
  return view == null || matches == null
      ? null
      : lastTimeOf(
          all!,
          matches,
          start: view.row.startDay,
          today: ref.watch(todayProvider),
          key: matches[id]?.festival.key,
          like: view,
        );
});

/// The better day for an occasion, if the app may offer it and it was not turned
/// down.
final betterDateProvider = Provider.autoDispose.family<FestivalDate?, String>((
  ref,
  id,
) {
  final choices = ref.watch(choicesProvider).value;
  if (!(choices?.wants(SuggestionKind.festivals) ?? false)) return null;
  final view = ref
      .watch(occasionsProvider)
      .value
      ?.where((o) => o.id == id)
      .firstOrNull;
  if (view == null || view.isDone) return null;
  final today = ref.watch(todayProvider);
  if (view.isOver(today)) return null;
  final date = betterDate(
    ref.watch(festivalMatchesProvider)?[id],
    start: view.row.startDay,
    end: view.row.endDay,
    today: today,
  );
  return date == null ||
          choices!.saidNo(SuggestionKind.festivals, _moveOf(id, date))
      ? null
      : date;
});

/// Another date later is another question.
String _moveOf(String id, FestivalDate date) => '$id ${date.start}';

/// The next time of an occasion, to be filled into a form.
typedef NextTime = ({
  String name,
  Day start,
  Day? end,
  Festival? festival,

  /// Null when the list does not know when it is.
  FestivalDate? date,
});

/// One line of what was paid the last time.
typedef AgainLine = NewCost;

final festivalActionsProvider = Provider(FestivalActions.new);

class FestivalActions {
  FestivalActions(this._ref);

  final Ref _ref;

  OccasionStore get _occasions => _ref.read(occasionStoreProvider);
  GoalStore get _goals => _ref.read(goalStoreProvider);

  Future<T> _whole<T>(Future<T> Function() change) =>
      _ref.read(databaseProvider).transaction(change);

  Future<Map<String, FestivalMatch>> _matches(List<OccasionView> all) async {
    final links = _ref.read(settingsStoreProvider).festivalLinks();
    final list = await _ref.read(festivalListProvider.future);
    final names = _ref.read(_festivalNamesProvider);
    final known = await links;
    return {
      for (final view in all)
        view.id: ?matchFestival(
          name: view.name,
          kind: view.row.kind,
          start: view.row.startDay,
          end: view.row.endDay,
          list: list,
          names: names,
          linked: known[view.id],
        ),
    };
  }

  /// The ID of what is planned already for the festival after [view]. Null when
  /// nothing is, or when the list does not know its day.
  Future<String?> plannedAfter(OccasionView view) async {
    final (:festival, :date, name: _, start: _, end: _) = await nextLike(view);
    if (festival == null || date == null) return null;
    final all = await _occasions.all();
    final matches = await _matches(all);
    final there = all.where(
      (other) =>
          other.id != view.id &&
          matches[other.id]?.festival.key == festival.key &&
          matches[other.id]?.date == date,
    );
    return (there.where((view) => !view.isDone).firstOrNull ??
            there.firstOrNull)
        ?.id;
  }

  /// The time before [view], also when it had another name of the same festival.
  /// Null when nothing was spent on it.
  Future<OccasionView?> lastTime(OccasionView view) async {
    final today = _ref.read(todayProvider);
    final all = await _occasions.all();
    final matches = await _matches(all);
    return lastTimeOf(
      all,
      matches,
      start: view.row.startDay,
      today: today,
      key: matches[view.id]?.festival.key,
      like: view,
    );
  }

  /// When something like [view] comes next. [date] says which time of the
  /// festival is meant.
  Future<NextTime> nextLike(OccasionView view, {FestivalDate? date}) async {
    final today = _ref.read(todayProvider);
    final links = _ref.read(settingsStoreProvider).festivalLinks();
    final list = await _ref.read(festivalListProvider.future);
    final row = view.row;
    final match = matchFestival(
      name: row.name,
      kind: row.kind,
      start: row.startDay,
      end: row.endDay,
      list: list,
      names: _ref.read(_festivalNamesProvider),
      linked: (await links)[row.id],
    );
    final next = date ?? nextFestival(match, start: row.startDay, today: today);
    final found = nextOccasion(
      name: row.name,
      start: row.startDay,
      end: row.endDay,
      today: today,
      festival: next == null
          ? null
          : dayLike(
              next,
              before: match?.date,
              start: row.startDay,
              end: row.endDay,
            ),
    );
    return (
      name: found.name,
      start: found.start,
      end: found.end,
      festival: match?.festival,
      date: next,
    );
  }

  /// Makes an occasion with [add], and remembers which festival it is.
  Future<String> add(Festival? festival, Future<String> Function() add) =>
      festival == null
      ? add()
      : _ref.read(settingsStoreProvider).linkFestival(festival.key, add);

  /// Plans [lines] for one that is there already. A cost of the same name gets
  /// the amount, unless it has one. The others are added.
  Future<Undo> planInto(
    OccasionView view,
    List<AgainLine> lines, {
    required int? budget,
  }) async {
    final store = _occasions;
    final free = [...view.costs];
    final added = <String>[];
    final changed = <CostView>[];
    await _whole(() async {
      for (final line in lines) {
        final there = free
            .where((cost) => nameKey(cost.name) == nameKey(line.name))
            .firstOrNull;
        if (there == null) {
          added.add(await store.addCost(view.id, line));
          continue;
        }
        free.remove(there);
        if (there.row.planned > 0 || line.planned == 0) continue;
        changed.add(there);
        await store.updateCost(there.id, (
          name: there.name,
          categoryId: there.row.categoryId,
          planned: line.planned,
        ));
      }
      if (view.row.budget == null && budget != null) {
        await _write(view, budget: budget);
      }
    });
    return () => _whole(() async {
      for (final id in added) {
        await store.deleteCost(id);
      }
      for (final cost in changed) {
        await store.updateCost(cost.id, (
          name: cost.name,
          categoryId: cost.row.categoryId,
          planned: cost.row.planned,
        ));
      }
      await _write(view, budget: view.row.budget);
    });
  }

  Future<void> _write(OccasionView view, {required int? budget}) =>
      _occasions.update(
        view.id,
        name: view.name,
        kind: view.row.kind,
        start: view.row.startDay,
        end: view.row.endDay,
        budget: budget,
      );

  /// Moves an occasion to the day of [date] after a tap. It keeps its length, and
  /// a goal that was to be ready for the old day is ready for the new one.
  Future<Undo> move(OccasionView view, FestivalDate date) async {
    final row = view.row;
    final calendar = await _ref.read(settingsStoreProvider).calendar();
    final goal = await _goalOf(view);
    final ready = switch (goal?.goal.date) {
      final day? when day == row.startDay => date.start,
      final day? when day == savedBy(calendar, row.startDay) => savedBy(
        calendar,
        date.start,
      ),
      _ => null,
    };
    Future<void> write(Day start, Day? end) => _occasions.update(
      row.id,
      name: row.name,
      kind: row.kind,
      start: start,
      end: end,
      budget: row.budget,
    );
    await _whole(() async {
      await write(
        date.start,
        row.endDay == null
            ? null
            : date.start.addDays(row.endDay!.daysSince(row.startDay)),
      );
      if (ready != null) await _goals.setDate(goal!.goal.id, ready);
    });
    return () => _whole(() async {
      await write(row.startDay, row.endDay);
      if (ready != null) await _goals.setDate(goal!.goal.id, goal.goal.date);
    });
  }

  /// "Keep my date". Nobody is asked about this day again.
  Future<void> keepDate(OccasionView view, FestivalDate date) {
    final today = _ref.read(todayProvider);
    return _ref
        .read(settingsStoreProvider)
        .changeSuggestions(
          today,
          (choices) => choices.sayingNo(
            SuggestionKind.festivals,
            _moveOf(view.id, date),
            today,
          ),
        );
  }

  /// Sets money aside this month in the goal of an occasion, and makes the goal
  /// first where there is none: for [target], ready on [ready].
  Future<Undo> setAside(
    OccasionView view, {
    required int amount,
    required int target,
    required Day ready,
    int? recordedAt,
  }) async {
    final store = _goals;
    final occasions = _occasions;
    final period = _ref.read(currentPeriodProvider);
    final today = _ref.read(todayProvider);
    final there = await _goalOf(view);
    late String goalId;
    late String move;
    await _whole(() async {
      goalId =
          there?.goal.id ??
          await store.add(
            name: view.name,
            type: switch (view.row.kind) {
              OccasionKind.trip => GoalType.trip,
              OccasionKind.party => GoalType.gift,
              _ => GoalType.want,
            },
            target: math.max(target, amount),
            date: ready,
          );
      if (there == null) await occasions.setGoal(view.id, goalId);
      move = await store.addMove(
        goalId,
        kind: GoalMoveKind.setAside,
        amount: amount,
        period: period,
        day: today,
        recordedAt: recordedAt,
      );
    });
    return () => _whole(() async {
      await store.removeMoves([move]);
      // It stays when it was used for something meanwhile.
      if (there == null && await store.deleteIfUnused(goalId)) {
        await occasions.setGoal(view.id, view.goalId);
      }
    });
  }

  /// Lets a goal save up for [target], after a tap.
  Future<Undo> setGoalTarget(GoalView goal, int target) async {
    await _goals.setTarget(goal.goal.id, target);
    return () => _goals.setTarget(goal.goal.id, goal.goal.target);
  }

  /// The goal that saves for it now. One that was finished does not.
  Future<GoalView?> _goalOf(OccasionView view) async {
    final id = view.goalId;
    if (id == null) return null;
    final goal = await _goals.one(id, _ref.read(currentPeriodProvider));
    return goal?.goal.state == GoalState.done ? null : goal;
  }
}

/// The festival a form is opened for.
///
/// The address of a page is told to the phone, so it holds only a number, see
/// `askedFormsProvider`.
final festivalFormsProvider = Provider((ref) => FestivalForms());

class FestivalForms {
  final _forms = <({Festival festival, FestivalDate date})>[];

  /// The number for the address.
  int add(Festival festival, FestivalDate date) {
    final form = (festival: festival, date: date);
    final there = _forms.indexOf(form);
    if (there >= 0) return there;
    _forms.add(form);
    return _forms.length - 1;
  }

  /// Null for an ordinary form.
  ({Festival festival, FestivalDate date})? operator [](String? number) {
    final index = int.tryParse(number ?? '');
    return index == null || index < 0 || index >= _forms.length
        ? null
        : _forms[index];
  }
}

/// Where a tap on [event] leads: to what is planned, to what was paid the last
/// time, or to an empty form.
String pathOfEvent(WidgetRef ref, DatedEvent event) {
  if (event.occasion case final view?) return '/occasions/item/${view.id}';
  final form = ref
      .read(festivalFormsProvider)
      .add(event.festival!, event.date!);
  return event.last == null
      ? '/occasions/new?festival=$form'
      : '/occasions/again?like=${event.last!.id}&festival=$form';
}
