import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/goal_art.dart';
import '../../ui/goal_scene.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'goal_history.dart';
import 'goal_pace.dart';

/// One goal: how far it is, what it gets each month, and everything that can be
/// done with it.
class GoalScreen extends ConsumerWidget {
  const GoalScreen({required this.goalId, super.key});

  final String goalId;

  /// Says what will happen first, because it ends this goal.
  Future<void> _startNext(
    BuildContext context,
    WidgetRef ref,
    GoalView view,
    Period period,
    Day today,
  ) async {
    final texts = Texts.of(context);
    final date = GoalStore.nextDate(view.goal, today);
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) {
        void close(bool answer) {
          if (ModalRoute.of(context)?.isCurrent ?? false) {
            Navigator.pop(context, answer);
          }
        }

        return AlertDialog(
          scrollable: true,
          title: Text(texts.goalNext),
          content: Text(
            [
              if (date == null)
                texts.goalNextBody
              else
                texts.goalNextBodyDate(fullDate(context, date)),
              if (view.balance > 0)
                texts.goalNextMoney(
                  ref.read(moneyFormatProvider)(view.balance),
                ),
            ].join(' '),
          ),
          actions: [
            TextButton(
              onPressed: () => close(false),
              child: Text(texts.cancel),
            ),
            TextButton(
              onPressed: () => close(true),
              child: Text(texts.goalNextGo),
            ),
          ],
        );
      },
    );
    if (isSure != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(goalStoreProvider);
    final next = await store.startNext(view, period: period, day: today);
    if (next == null) return;
    showUndo(
      messenger,
      texts,
      texts.goalNextDone,
      () => store.undoNext(view, next),
    );
    if (context.mounted) context.pushReplacement('/goals/item/${next.id}');
  }

  /// Asks first where the money goes, if there is any.
  Future<void> _end(BuildContext context, WidgetRef ref, GoalView view) async {
    if (view.balance > 0) {
      await context.push('/goals/item/$goalId/end');
      return;
    }
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(goalStoreProvider);
    final isGone = await store.deleteIfUnused(goalId);
    if (!isGone) await store.setState(goalId, GoalState.done);
    showUndo(
      messenger,
      texts,
      texts.goalEnded(view.goal.name),
      () => isGone
          ? store.restore(goalId)
          : store.setState(goalId, view.goal.state),
    );
    if (context.mounted) Navigator.pop(context);
  }

  Future<void> _free(
    BuildContext context,
    WidgetRef ref,
    GoalView view,
    Period period,
    Day today,
  ) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(goalStoreProvider);
    final id = await store.addMove(
      goalId,
      kind: GoalMoveKind.takeOut,
      amount: view.balance,
      period: period,
      day: today,
    );
    showUndo(
      messenger,
      texts,
      texts.goalMoneyFreed,
      () => store.removeMoves([id]),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final period = ref.watch(currentPeriodProvider);
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);
    final goals = ref.watch(goalsProvider(period));
    final view = goals.value?.where((g) => g.goal.id == goalId).firstOrNull;
    if (view == null) {
      return HeroPage(
        title: texts.goalsTitle,
        slivers: [
          if (goals.hasValue)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
                child: Text(
                  texts.goalGone,
                  textAlign: TextAlign.center,
                  style: TextStyles.of(context).bodySoft,
                ),
              ),
            ),
        ],
      );
    }
    final share = ref
        .watch(goalPlanProvider(period))
        ?.shares
        .where((s) => s.id == goalId)
        .firstOrNull;
    final goal = view.goal;
    final isDone = goal.state == GoalState.done;
    final date = goal.date;
    final canRepeat =
        !isDone &&
        goal.type == GoalType.yearly &&
        // Paid, or its day has gone by.
        ((view.missing == 0 && view.spent > view.reserved) ||
            (date != null && date < today));
    final suggested = share?.suggested ?? 0;
    // Two large buttons would cover half of a small phone.
    final isLarge = hasLargeText(context);

    return GoalPage(
      title: goal.name,
      art: goalArt(goal.type, goal.name),
      saved: view.saved,
      target: goal.target,
      format: format,
      actions: [
        _Menu(
          isDone: isDone,
          isPaused: goal.state != GoalState.active,
          onEdit: () => context.push('/goals/item/$goalId/edit'),
          onPause: () => ref
              .read(goalStoreProvider)
              .setState(
                goalId,
                goal.state == GoalState.active
                    ? GoalState.paused
                    : GoalState.active,
              ),
          onEnd: () => _end(context, ref, view),
        ),
      ],
      amounts: _Amounts(view: view, format: format),
      card: GoalPace(view: view, share: share, period: period),
      footer: isDone
          ? view.balance <= 0
                ? null
                : MainButton(
                    texts.goalFree(format(view.balance)),
                    height: 56,
                    onPressed: () => _free(context, ref, view, period, today),
                  )
          : _Buttons(
              canTake: view.balance > 0 && !isLarge,
              add: suggested > 0
                  ? texts.setAsideAmount(format(suggested))
                  : texts.goalAddMoney,
              onAdd: () => context.push('/goals/item/$goalId/add'),
              onTake: () => context.push('/goals/item/$goalId/take'),
            ),
      slivers: [
        if (isLarge && !isDone && view.balance > 0)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: MainButton(
                texts.goalTakeOutShort,
                kind: MainButtonKind.outline,
                onPressed: () => context.push('/goals/item/$goalId/take'),
              ),
            ),
          ),
        if (canRepeat)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: GroupedList(
                children: [
                  ListRow(
                    leading: const IconTile(
                      AppIcon.repeat,
                      tint: MoneyTint.saving,
                    ),
                    title: texts.goalNext,
                    details: switch (GoalStore.nextDate(goal, today)) {
                      final next? => texts.goalNextFor(fullDate(context, next)),
                      null => null,
                    },
                    trailing: const RowArrow(),
                    onTap: () => _startNext(context, ref, view, period, today),
                  ),
                ],
              ),
            ),
          ),
        if (view.spent != 0)
          SliverToBoxAdapter(
            child: _Spent(view: view, format: format),
          ),
        GoalHistory(goalId: goalId),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 18, 28, 0),
            child: Text(
              texts.goalNoBank,
              textAlign: TextAlign.center,
              style: TextStyles.of(context).rowDetail,
            ),
          ),
        ),
      ],
    );
  }
}

class _Amounts extends StatelessWidget {
  const _Amounts({required this.view, required this.format});

  final GoalView view;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final target = format(view.goal.target);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texts.goalSoFar, style: styles.label),
        BigAmount(view.saved, format: format, style: styles.goalMoney),
        MoneyText(
          texts.goalOf(target),
          strong: [target],
          style: styles.body.copyWith(fontSize: 17),
        ),
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({
    required this.isDone,
    required this.isPaused,
    required this.onEdit,
    required this.onPause,
    required this.onEnd,
  });

  final bool isDone;
  final bool isPaused;
  final VoidCallback onEdit;
  final VoidCallback onPause;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return PopupMenuButton<VoidCallback>(
      icon: const LineIcon(AppIcon.more),
      tooltip: texts.more,
      position: PopupMenuPosition.under,
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        PopupMenuItem(value: onEdit, child: Text(texts.goalEdit)),
        PopupMenuItem(
          value: onPause,
          child: Text(isPaused ? texts.goalResume : texts.goalPause),
        ),
        if (!isDone) PopupMenuItem(value: onEnd, child: Text(texts.goalEnd)),
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  const _Buttons({
    required this.canTake,
    required this.add,
    required this.onAdd,
    required this.onTake,
  });

  final bool canTake;
  final String add;
  final VoidCallback onAdd;
  final VoidCallback onTake;

  @override
  Widget build(BuildContext context) {
    final main = MainButton(
      add,
      kind: MainButtonKind.setAside,
      height: 56,
      onPressed: onAdd,
    );
    return !canTake
        ? main
        : TwoButtons(
            other: MainButton(
              Texts.of(context).goalTakeOutShort,
              kind: MainButtonKind.outline,
              height: 56,
              onPressed: onTake,
            ),
            main: main,
          );
  }
}

/// Once something was paid from it, what is in it differs from what was set
/// aside.
class _Spent extends StatelessWidget {
  const _Spent({required this.view, required this.format});

  final GoalView view;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: GroupedList(
        children: [
          ListRow(
            leading: const IconTile(AppIcon.wallet, tint: MoneyTint.saving),
            title: texts.goalInIt,
            amount: format(view.balance),
          ),
          if (view.spent != view.reserved)
            ListRow(
              leading: const IconTile(AppIcon.bag),
              title: texts.goalSpentOn,
              amount: format(view.spent - view.reserved),
            ),
          if (view.reserved > 0)
            ListRow(
              leading: const IconTile(AppIcon.receipt),
              title: texts.goalKept,
              amount: format(view.reserved),
            ),
        ],
      ),
    );
  }
}
