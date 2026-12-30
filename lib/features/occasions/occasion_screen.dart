import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../data/stores/occasion_store.dart';
import '../../domain/festivals.dart';
import '../../domain/live_spending.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/category_look_of.dart';
import '../../state/festivals.dart';
import '../../state/goals.dart';
import '../../state/live_spending.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/empty_state.dart';
import '../../ui/festival_look.dart';
import '../../ui/goal_look.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/limit_bar.dart';
import '../../ui/list_row.dart';
import '../../ui/log_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/occasion_look.dart';
import '../../ui/offer_card.dart';
import '../../ui/pill.dart';
import '../../ui/section_header.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'occasion_texts.dart';

/// One occasion: its budget, its list of costs, and what was spent on it.
class OccasionScreen extends ConsumerStatefulWidget {
  const OccasionScreen({required this.occasionId, super.key});

  final String occasionId;

  @override
  ConsumerState<OccasionScreen> createState() => _OccasionScreenState();
}

class _OccasionScreenState extends ConsumerState<OccasionScreen> {
  static const _few = 5;

  String get _path => '/occasions/item/${widget.occasionId}';

  var _showsAll = false;
  var _isBusy = false;

  /// One change at a time, so that a double tap does nothing twice.
  Future<void> _once(Future<void> Function() change) async {
    if (_isBusy) return;
    _isBusy = true;
    final messenger = ScaffoldMessenger.of(context);
    final texts = Texts.of(context);
    try {
      await change();
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(texts.saveFailed)));
    } finally {
      _isBusy = false;
    }
  }

  Future<void> _settle(CostView cost, bool isSettled) => _once(() async {
    HapticFeedback.selectionClick();
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(occasionStoreProvider);
    await store.setSettled(cost.id, isSettled: isSettled);
    showUndo(
      messenger,
      texts,
      isSettled
          ? texts.occasionCostSettled(cost.name)
          : texts.occasionCostReopened(cost.name),
      () => store.setSettled(cost.id, isSettled: !isSettled),
    );
  });

  Future<void> _reopen(OccasionView view) => _once(() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(occasionStoreProvider);
    await store.setDone(view.id, isDone: false);
    showUndo(
      messenger,
      texts,
      texts.occasionReopened(view.name),
      () => store.setDone(view.id, isDone: true),
    );
  });

  Future<void> _delete(OccasionView view) => _once(() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(occasionStoreProvider);
    await store.delete(view.id);
    showUndo(
      messenger,
      texts,
      texts.occasionDeleted(view.name),
      () => store.restore(view.id),
    );
    if (mounted) closeSheet(context);
  });

  Future<void> _move(OccasionView view, FestivalDate date) => _once(() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final day = fullDate(context, date.start);
    final undo = await ref.read(festivalActionsProvider).move(view, date);
    showUndo(messenger, texts, texts.festivalMoved(view.name, day), undo);
  });

  Future<void> _keepDate(OccasionView view, FestivalDate date) =>
      _once(() => ref.read(festivalActionsProvider).keepDate(view, date));

  /// With what was paid this time, unless nothing was. The next one of a festival
  /// may be planned already, and then a second one would only split its expenses.
  Future<void> _next(OccasionView view) => _once(() async {
    final there = await ref.read(festivalActionsProvider).plannedAfter(view);
    if (!mounted) return;
    context
        .push(
          there != null
              ? '/occasions/item/$there'
              : view.sum.spent > 0
              ? '/occasions/again?like=${view.id}'
              : '/occasions/new?like=${view.id}',
        )
        .ignore();
  });

  void _spend([CostView? cost]) => context.push(
    '/entry/new?occasion=${widget.occasionId}'
    '${cost == null ? '' : '&cost=${cost.id}'}',
  );

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final all = ref.watch(occasionsProvider);
    final view = all.value?.where((o) => o.id == widget.occasionId).firstOrNull;
    if (view == null) {
      return HeroPage(
        title: texts.occasionsTitle,
        slivers: [
          if (all.hasError && !all.hasValue)
            SliverToBoxAdapter(
              child: ReadFailed(
                onRetry: () => ref.invalidate(occasionsProvider),
              ),
            )
          else if (all.hasValue)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
                child: Text(
                  texts.occasionGone,
                  textAlign: TextAlign.center,
                  style: TextStyles.of(context).bodySoft,
                ),
              ),
            ),
        ],
      );
    }
    final format = ref.watch(moneyFormatProvider);
    final goal = ref
        .watch(goalsProvider(ref.watch(currentPeriodProvider)))
        .value
        ?.where((g) => g.goal.id == view.goalId)
        .firstOrNull;

    final today = ref.watch(todayProvider);
    final isOver = !view.isDone && view.isOver(today);
    // Not offered on an iPhone.
    final canKeepInView =
        ref.watch(liveSpendingProvider) != null &&
        mayKeepInView(
          start: view.row.startDay,
          end: view.row.endDay,
          isDone: view.isDone,
          today: today,
        );

    final match = ref.watch(festivalMatchesProvider)?[view.id];
    final better = ref.watch(betterDateProvider(view.id));
    final last = ref.watch(lastTimeProvider(view.id));
    // Only as long as nobody has said what it should cost.
    final canPlanAgain =
        last != null &&
        !view.isDone &&
        !isOver &&
        view.row.budget == null &&
        view.sum.planned == 0 &&
        ref.watch(wantsFestivalHelpProvider);
    final calendar = ref.watch(calendarProvider).value;
    final canSaveEarly =
        calendar != null &&
        !view.isDone &&
        isWorthSavingEarly(
          calendar,
          ref.watch(currentPeriodProvider),
          view.row.startDay,
          isRare: match?.festival.isRare ?? false,
        );

    return HeroPage(
      title: view.name,
      actions: [
        _Menu(
          view: view,
          onEdit: () => context.push('$_path/edit'),
          onGoal: () => context.push('$_path/goal'),
          onFinish: () => context.push('$_path/finish'),
          onReopen: () => _reopen(view),
          onNext: () => _next(view),
          onDelete: () => _delete(view),
        ),
      ],
      space: 22,
      hero: _Hero(view: view, festival: match?.festival, format: format),
      footer: view.isDone
          ? MainButton(
              texts.occasionNext,
              height: 56,
              onPressed: () => _next(view),
            )
          : MainButton(texts.add, height: 56, onPressed: _spend),
      slivers: [
        if (isOver)
          SliverToBoxAdapter(
            child: OfferCard(
              icon: AppIcon.check,
              title: texts.occasionOver(view.name),
              body: texts.occasionOverBody,
              button: texts.occasionFinishShort,
              onPressed: () => context.push('$_path/finish'),
            ),
          ),
        if (better != null)
          SliverToBoxAdapter(
            child: _OtherDay(
              view: view,
              festival: match!.festival,
              date: better,
              onMove: () => _move(view, better),
              onKeep: () => _keepDate(view, better),
            ),
          ),
        if (canPlanAgain)
          SliverToBoxAdapter(
            child: OfferCard(
              icon: AppIcon.repeat,
              title: texts.againTitle,
              body: texts.againOffer(format(last.sum.spent)),
              button: texts.occasionCostUseLast,
              onPressed: () => context.push('$_path/again'),
            ),
          ),
        if (canKeepInView)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: GroupedList(children: [_inView(texts, view)]),
            ),
          ),
        if (view.sum.planned > 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: GroupedList(
                lineStart: 17,
                children: [
                  for (final (name, amount) in [
                    (texts.occasionPlanned, view.sum.planned),
                    if (!view.isDone) (texts.occasionStillOpen, view.sum.open),
                  ])
                    ListRow(
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      minHeight: 48,
                      title: name,
                      amount: format(amount),
                    ),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: SectionHeader(
            title: texts.occasionCosts,
            link: view.isDone ? null : texts.occasionCostAdd,
            linkIcon: AppIcon.plus,
            onLink: () => context.push('$_path/cost/new'),
          ),
        ),
        _costs(texts, view, format),
        // Nobody begins to save for what is over.
        if (goal != null || !view.isDone && !isOver)
          SliverToBoxAdapter(
            child: _saving(texts, goal, format, isEarly: canSaveEarly),
          ),
        ..._expenses(texts, view, format),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
            child: Balanced(
              child: Text(
                [
                  // As long as it is the day of the list, and only expected.
                  if (match?.date case final date?
                      when date.hasDay &&
                          date.certainty != DateCertainty.official &&
                          date.start == view.row.startDay &&
                          date.end >= today)
                    dayNote(context, match!.festival, date),
                  texts.occasionOnlyGroups,
                ].join('\n\n'),
                textAlign: TextAlign.center,
                style: TextStyles.of(context).rowDetail,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The way to the notification that shows what is spent while it is going on.
  Widget _inView(Texts texts, OccasionView view) {
    final isInView = switch (ref.watch(liveChoiceProvider).value) {
      LiveOccasion(:final occasionId) => occasionId == view.id,
      _ => false,
    };
    return ListRow(
      leading: const IconTile(AppIcon.eye, tint: MoneyTint.want),
      title: isInView ? texts.liveOn : texts.liveKeep,
      details: texts.liveKeepHint,
      trailing: const RowArrow(),
      onTap: () => context.push('/live/occasion/${view.id}'),
    );
  }

  Widget _costs(Texts texts, OccasionView view, MoneyFormat format) {
    if (view.costs.isEmpty) {
      return SliverToBoxAdapter(
        child: SurfaceCard(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Balanced(
            child: Text(
              texts.occasionCostsNone,
              textAlign: TextAlign.center,
              style: TextStyles.of(context).bodySoft,
            ),
          ),
        ),
      );
    }
    final hasOther = view.sum.other > 0;
    return SliverGroupedList(
      count: view.costs.length + (hasOther ? 1 : 0),
      lineStart: view.isDone ? 17 : 65,
      itemBuilder: (context, index) {
        if (index == view.costs.length) {
          return ListRow(
            key: const ValueKey('other'),
            leading: view.isDone ? null : const SizedBox(width: 40),
            padding: view.isDone
                ? const EdgeInsets.symmetric(horizontal: 17)
                : const EdgeInsetsDirectional.only(start: 13, end: 17),
            title: texts.occasionElsewhere,
            details: texts.occasionElsewhereHint,
            amount: format(view.sum.other),
          );
        }
        final cost = view.costs[index];
        final line = costLine(texts, cost.sum, format, lastTime: cost.lastTime);
        return ListRow(
          key: ValueKey(cost.id),
          padding: view.isDone
              ? const EdgeInsets.symmetric(horizontal: 17)
              : const EdgeInsetsDirectional.symmetric(horizontal: 5),
          leading: view.isDone
              ? null
              : CheckCircle(
                  isOn: cost.sum.isSettled,
                  label: texts.occasionCostSettle(cost.name),
                  onChanged: (isSettled) => _settle(cost, isSettled),
                ),
          title: cost.name,
          details: line.details,
          amount: switch (line.amount) {
            final amount? => format(amount),
            null => null,
          },
          trailing: view.isDone
              ? null
              : IconButton(
                  onPressed: () => _spend(cost),
                  icon: const LineIcon(AppIcon.plus, size: 22),
                  tooltip: texts.occasionCostSpend(cost.name),
                ),
          onTap: () => context.push('$_path/cost/${cost.id}'),
        );
      },
    );
  }

  /// With [isEarly] there are months to save up in, which has a page of its own.
  Widget _saving(
    Texts texts,
    GoalView? goal,
    MoneyFormat format, {
    required bool isEarly,
  }) => Section(
    header: SectionHeader(title: texts.occasionSaving),
    child: GroupedList(
      children: [
        if (goal == null)
          ListRow(
            leading: const IconTile(AppIcon.flag, tint: MoneyTint.saving),
            title: texts.occasionSave,
            details: texts.occasionSaveBody,
            trailing: const RowArrow(),
            onTap: () => context.push(isEarly ? '$_path/save' : '$_path/goal'),
          )
        else
          ListRow(
            leading: IconTile(
              goalIconFor(goal.goal.type, goal.goal.name),
              tint: MoneyTint.saving,
            ),
            title: goal.goal.name,
            details: [
              texts.ofAmount(format(goal.saved), format(goal.goal.target)),
              if (goal.balance != goal.saved)
                texts.goalHolds(format(goal.balance)),
            ].join('\n'),
            trailing: const RowArrow(),
            onTap: () => context.push(
              isEarly && goal.isActive
                  ? '$_path/save'
                  : '/goals/item/${goal.goal.id}',
            ),
          ),
      ],
    ),
  );

  List<Widget> _expenses(Texts texts, OccasionView view, MoneyFormat format) {
    final read = ref.watch(occasionExpensesProvider(view.id));
    final expenses = read.value;
    if (expenses == null) {
      return [
        if (read.hasError)
          SliverToBoxAdapter(
            child: ReadFailed(
              onRetry: () => ref.invalidate(occasionExpensesProvider(view.id)),
            ),
          ),
      ];
    }
    if (expenses.isEmpty && view.isDone) return const [];
    final isCut = !_showsAll && expenses.length > _few;
    return [
      SliverToBoxAdapter(
        child: SectionHeader(
          title: texts.occasionExpenses,
          link: view.isDone ? null : texts.occasionPick,
          onLink: () => context.push('$_path/pick'),
        ),
      ),
      if (expenses.isEmpty)
        SliverToBoxAdapter(
          child: GroupedList(
            children: [
              ListRow(
                leading: const IconTile(AppIcon.receipt),
                title: texts.occasionExpensesNone,
                details: texts.occasionExpensesNoneBody,
              ),
            ],
          ),
        )
      else
        SliverGroupedList(
          count: isCut ? _few : expenses.length,
          itemBuilder: (context, index) {
            final OccasionExpense(:entry, :cameBack, :category) =
                expenses[index];
            return LogRow(
              key: ValueKey(entry.id),
              kind: LogKind.expense,
              text: entry.note,
              category: category?.look,
              amount: entry.amount,
              fromGoal: entry.fromGoal,
              cameBack: cameBack,
              format: format,
              day: shortDate(context, entry.day),
              onTap: () => context.push('/entry/${entry.id}'),
            );
          },
        ),
      if (isCut)
        SliverToBoxAdapter(
          child: Center(
            child: LinkButton(
              texts.showAll(expenses.length),
              icon: AppIcon.down,
              onPressed: () => setState(() => _showsAll = true),
            ),
          ),
        ),
    ];
  }
}

/// What was spent of the budget, and how it will probably end.
class _Hero extends ConsumerWidget {
  const _Hero({
    required this.view,
    required this.festival,
    required this.format,
  });

  final OccasionView view;
  final Festival? festival;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final OccasionView(:row, :sum) = view;
    final budget = sum.budget;
    final total = budget ?? sum.planned;
    final line = budgetLine(texts, view, format);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 2, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Large words would leave it alone on a line.
              if (!hasLargeText(context))
                if (festival case final festival?)
                  FestivalPicture(festival, size: 26)
                else
                  LineIcon(occasionIcon(row.kind), size: 22),
              Text(
                occasionDates(context, row.startDay, row.endDay),
                style: styles.label,
              ),
              Pill(
                view.isDone
                    ? texts.goalFinished
                    : occasionWhen(
                        texts,
                        view.time(ref.watch(todayProvider)),
                        length: view.length,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  view.isDone ? texts.occasionSpentAll : texts.occasionSpent,
                  style: styles.label,
                ),
                BigAmount(sum.spent, format: format),
                if (total > 0)
                  MoneyText(
                    budget == null
                        ? texts.occasionOfPlanned(format(total))
                        : texts.occasionOfBudget(format(total)),
                    strong: [format(total)],
                    style: styles.body,
                  ),
              ],
            ),
          ),
          // The bar would give away how much it is.
          if (total > 0 && !format.isHidden) ...[
            const SizedBox(height: 12),
            PatternBar(
              tint: MoneyTint.want,
              share: sum.spent / total,
              isOver: sum.spent > total,
            ),
          ],
          if (line != null) ...[
            const SizedBox(height: 10),
            Balanced(
              child: MoneyText(
                line.text,
                strong: [line.amount],
                style: styles.bodySoft,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Offers the day that the list has. Nothing moves before a tap.
class _OtherDay extends StatelessWidget {
  const _OtherDay({
    required this.view,
    required this.festival,
    required this.date,
    required this.onMove,
    required this.onKeep,
  });

  final OccasionView view;
  final Festival festival;
  final FestivalDate date;
  final VoidCallback onMove;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final day = weekdayDate(context, date.start);
    return OfferCard(
      icon: AppIcon.calendar,
      title: date.certainty == DateCertainty.official
          ? texts.festivalMove(view.name, day)
          : texts.festivalMoveExpected(view.name, day),
      body: texts.festivalMoveBody(
        occasionDates(context, view.row.startDay, view.row.endDay),
      ),
      button: texts.festivalMoveDo,
      onPressed: onMove,
      other: texts.festivalMoveKeep,
      onOther: onKeep,
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.view,
    required this.onEdit,
    required this.onGoal,
    required this.onFinish,
    required this.onReopen,
    required this.onNext,
    required this.onDelete,
  });

  final OccasionView view;
  final VoidCallback onEdit;
  final VoidCallback onGoal;
  final VoidCallback onFinish;
  final VoidCallback onReopen;
  final VoidCallback onNext;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return PopupMenuButton<VoidCallback>(
      icon: const LineIcon(AppIcon.more),
      tooltip: texts.more,
      position: PopupMenuPosition.under,
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        for (final (action, name) in [
          (onEdit, texts.occasionEdit),
          if (view.goalId != null) (onGoal, texts.occasionGoalChange),
          if (view.isDone)
            (onReopen, texts.occasionReopen)
          else ...[
            (onNext, texts.occasionNext),
            (onFinish, texts.occasionFinish),
          ],
          (onDelete, texts.occasionDelete),
        ])
          PopupMenuItem(value: action, child: Text(name)),
      ],
    );
  }
}
