import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../data/stores/ledger_store.dart';
import '../../data/stores/occasion_store.dart';
import '../../domain/calendar.dart';
import '../../domain/festivals.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/festivals.dart';
import '../../state/goals.dart';
import '../../state/occasions.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/festival_look.dart';
import '../../ui/goal_look.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/limit_bar.dart';
import '../../ui/list_row.dart';
import '../../ui/money_card.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/offer_card.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'occasion_texts.dart';

/// Saves up for something that is far away, a little each month until the month
/// before it. The amount comes from the budget of the user, and the money goes
/// into an ordinary goal.
class EarlyScreen extends ConsumerStatefulWidget {
  const EarlyScreen({required this.occasionId, super.key});

  final String occasionId;

  @override
  ConsumerState<EarlyScreen> createState() => _EarlyScreenState();
}

/// What the event needs, by its own budget or plan and else by its goal. [saved]
/// is what is there for it.
typedef _Need = ({int target, int saved, int missing});

/// What each month has to bring. [rest] is what is still missing of it now.
typedef _Pace = ({int monthly, int rest, int months, Period until});

class _EarlyScreenState extends ConsumerState<EarlyScreen> {
  var _isBusy = false;

  String get _path => '/occasions/item/${widget.occasionId}';

  /// A goal can be for more than this event, or for a budget of before. Null
  /// when nobody has said an amount.
  _Need? _needOf(OccasionView view, GoalView? goal, int kept) =>
      switch (stillNeeded(view)) {
        final needed? => (
          target: needed,
          saved: goal == null ? 0 : kept,
          missing: goal == null ? needed : needed - kept,
        ),
        null when goal != null => (
          target: goal.goal.target,
          saved: goal.saved,
          missing: goal.missing,
        ),
        null => null,
      };

  /// Null without anything to work it out from.
  _Pace? _paceOf(
    OccasionView view,
    GoalView? goal,
    _Need? need, {
    required bool isShared,
    required List<GoalView> goals,
    required MonthData data,
    required MonthCalendar calendar,
    required MoneyFormat format,
  }) {
    final now = data.period;
    final start = view.row.startDay;
    if (need == null || need.target <= 0) return null;
    final ofGoal = goal?.goal.date;
    final ready = [
      // The day of the goal counts, unless it is for something later.
      if (ofGoal != null && (ofGoal <= start || stillNeeded(view) == null))
        ofGoal,
      savedBy(calendar, start),
      start,
    ].where((day) => day >= now.start).firstOrNull;
    if (ready == null) return null;
    final moved = goal == null ? 0 : math.max(goal.setAsideNow, 0);
    // This month may have brought it for another one.
    final done = isShared ? math.min(moved, need.saved) : moved;
    final share = shareIfPlanned(
      PlannedGoal(
        id: goal?.goal.id ?? '',
        missing: need.missing + done,
        date: ready,
        // What a goal for more gets each month says nothing about this event.
        monthly: goal != null && goal.missing <= need.missing
            ? goal.goal.monthly
            : null,
        setAsideNow: done,
      ),
      goals,
      data,
      calendar,
      data.summary(ref.read(todayProvider)),
      exponent: format.exponent,
    );
    final until = calendar.containing(ready);
    return (
      monthly: share.needed,
      rest: math.max(math.min(share.needed - done, need.missing), 0),
      months: calendar.stepsBetween(now, until) + 1,
      until: until,
    );
  }

  Future<void> _raise(GoalView goal, int target) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final format = ref.read(moneyFormatProvider);
    try {
      final undo = await ref
          .read(festivalActionsProvider)
          .setGoalTarget(goal, target);
      showUndo(
        messenger,
        texts,
        '${goal.goal.name}: '
        '${texts.ofAmount(format(goal.saved), format(target))}',
        undo,
      );
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _setAside(
    OccasionView view,
    MonthData data,
    MonthCalendar calendar,
    int amount,
  ) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(festivalActionsProvider);
    try {
      final when = await whenGoalMoved(
        context,
        data,
        ref.read(todayProvider),
        GoalMoveKind.setAside,
      );
      if (!when.go) return;
      final undo = await actions.setAside(
        view,
        amount: amount,
        target: stillNeeded(view) ?? amount,
        ready: savedBy(calendar, view.row.startDay),
        recordedAt: when.at,
      );
      showUndo(messenger, texts, texts.goalMoneyAdded, undo);
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final period = ref.watch(currentPeriodProvider);
    final format = ref.watch(moneyFormatProvider);
    final view = ref
        .watch(occasionsProvider)
        .value
        ?.where((o) => o.id == widget.occasionId)
        .firstOrNull;
    final goals = ref.watch(goalsProvider(period)).value;
    final data = ref.watch(monthDataProvider(period)).value;
    final calendar = ref.watch(calendarProvider).value;
    if (view == null || goals == null || data == null || calendar == null) {
      return HeroPage(title: view?.name ?? '', slivers: const []);
    }
    final goal = goals
        .where(
          (g) => g.goal.id == view.goalId && g.goal.state != GoalState.done,
        )
        .firstOrNull;
    final match = ref.watch(festivalMatchesProvider)?[view.id];
    final need = _needOf(view, goal, ref.watch(keptForProvider)[view.id] ?? 0);
    final pace = _paceOf(
      view,
      goal,
      need,
      isShared: (ref.watch(occasionsProvider).value ?? const []).any(
        (o) => o.id != view.id && !o.isDone && o.goalId == goal?.goal.id,
      ),
      goals: goals,
      data: data,
      calendar: calendar,
      format: format,
    );
    final hasOwnNeed = stillNeeded(view) != null;
    final month = shortMonthName(context, period);
    final rest = pace?.rest ?? 0;
    final left = data.summary(ref.watch(todayProvider)).left;

    return HeroPage(
      title: view.name,
      hero: _Hero(
        view: view,
        festival: match?.festival,
        saved: need?.saved ?? 0,
        target: need?.target ?? 0,
        format: format,
      ),
      colour: CardColours.water,
      footer: rest > 0
          ? MainButton(
              texts.earlySetAside(format(rest), month),
              kind: MainButtonKind.setAside,
              height: 56,
              onPressed: _isBusy
                  ? null
                  : () => _setAside(view, data, calendar, rest),
            )
          : null,
      slivers: [
        // Or its own page and the plan for the month would say another amount.
        if (goal != null && need != null && goal.missing < need.missing)
          SliverToBoxAdapter(
            child: OfferCard(
              icon: AppIcon.flag,
              title: texts.earlyGoalLess(format(goal.goal.target)),
              body: texts.earlyGoalLessBody(format(need.target)),
              button: texts.earlyGoalRaise(format(goal.saved + need.missing)),
              onPressed: () => _raise(goal, goal.saved + need.missing),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: SurfaceCard(
              padding: const EdgeInsetsDirectional.fromSTEB(13, 13, 13, 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  if (!hasLargeText(context)) const IconTile(AppIcon.calendar),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MoneyText(
                          need == null
                              ? texts.earlyNoBudget
                              : need.missing == 0
                              ? texts.goalReached
                              : pace == null || pace.monthly == 0
                              ? texts.occasionSaving
                              : texts.earlyMonthly(
                                  format(pace.monthly),
                                  pace.until.label.year == period.label.year
                                      ? shortMonthName(context, pace.until)
                                      : monthNameInShort(context, pace.until),
                                ),
                          style: styles.rowTitle,
                        ),
                        const SizedBox(height: 2),
                        Balanced(
                          child: MoneyText(
                            [
                              if (need == null)
                                texts.earlyNoBudgetBody
                              else if (pace != null) ...[
                                texts.earlyMonths(pace.months),
                                if (match != null && match.festival.isRare)
                                  texts.earlyRare(match.festival.every),
                                if (pace.monthly > 0 && rest == 0)
                                  texts.earlyDone(month),
                              ],
                              if (rest > 0 && data.salary != null)
                                texts.goalLeftAfter(format(left - rest)),
                            ].join(' '),
                            style: styles.bodySoft,
                          ),
                        ),
                        LinkButton(
                          need == null ? texts.earlyBudget : texts.earlyChange,
                          start: 0,
                          onPressed: () => context.push(
                            goal == null || hasOwnNeed
                                ? '$_path/edit'
                                : '/goals/item/${goal.goal.id}/edit',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Section(
            header: SectionHeader(
              title: texts.occasionCosts,
              link: texts.occasionCostAdd,
              linkIcon: AppIcon.plus,
              onLink: () => context.push('$_path/cost/new'),
            ),
            child: GroupedList(
              lineStart: 17,
              children: [
                for (final cost in view.costs)
                  ListRow(
                    key: ValueKey(cost.id),
                    padding: const EdgeInsets.symmetric(horizontal: 17),
                    title: cost.name,
                    details: costLine(
                      texts,
                      cost.sum,
                      format,
                      lastTime: cost.lastTime,
                    ).details,
                    amount: cost.sum.planned > 0
                        ? format(cost.sum.planned)
                        : null,
                    onTap: () => context.push('$_path/cost/${cost.id}'),
                  ),
                if (view.costs.isEmpty)
                  ListRow(
                    padding: const EdgeInsets.symmetric(horizontal: 17),
                    title: texts.occasionCostAdd,
                    details: texts.occasionCostsNone,
                    onTap: () => context.push('$_path/cost/new'),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Section(
            header: SectionHeader(title: texts.occasionSaving),
            child: GroupedList(
              children: [
                if (goal == null)
                  ListRow(
                    leading: const IconTile(
                      AppIcon.flag,
                      tint: MoneyTint.saving,
                    ),
                    title: texts.earlyOtherGoal,
                    details: texts.occasionSaveBody,
                    trailing: const RowArrow(),
                    onTap: () => context.push('$_path/goal'),
                  )
                else
                  ListRow(
                    leading: IconTile(
                      goalIconFor(goal.goal.type, goal.goal.name),
                      tint: MoneyTint.saving,
                    ),
                    title: goal.goal.name,
                    details: texts.ofAmount(
                      format(goal.saved),
                      format(goal.goal.target),
                    ),
                    trailing: const RowArrow(),
                    onTap: () => context.push('/goals/item/${goal.goal.id}'),
                  ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 0),
            child: Balanced(
              child: Text(
                texts.goalNoBank,
                textAlign: TextAlign.center,
                style: styles.rowDetail,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.view,
    required this.festival,
    required this.saved,
    required this.target,
    required this.format,
  });

  final OccasionView view;
  final Festival? festival;
  final int saved;
  final int target;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 2, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            occasionDates(context, view.row.startDay, view.row.endDay),
            style: styles.label,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(texts.earlySaved, style: styles.label),
                      BigAmount(saved, format: format),
                      if (target > 0)
                        MoneyText(
                          // Less than the budget once a part of it is paid.
                          target == view.row.budget
                              ? texts.occasionOfBudget(format(target))
                              : texts.goalOf(format(target)),
                          strong: [format(target)],
                          style: styles.body,
                        ),
                    ],
                  ),
                ),
              ),
              if (festival case final festival? when !hasLargeText(context))
                FestivalPicture(festival, size: 64),
            ],
          ),
          // The bar would give away how much it is.
          if (target > 0 && !format.isHidden) ...[
            const SizedBox(height: 12),
            PatternBar(tint: MoneyTint.saving, share: saved / target),
          ],
        ],
      ),
    );
  }
}
