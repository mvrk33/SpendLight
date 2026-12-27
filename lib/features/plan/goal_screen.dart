import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/goal_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/limit_bar.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/money_tint.dart';
import 'goal_tile.dart';

final _historyProvider = StreamProvider.autoDispose
    .family<List<GoalEvent>, String>(
      (ref, id) => ref.watch(goalStoreProvider).watchHistory(id),
    );

/// One goal: how far it is, and everything that can be done with it.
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final period = ref.watch(currentPeriodProvider);
    final today = ref.watch(todayProvider);
    final format = ref.watch(moneyFormatProvider);
    final view = ref
        .watch(goalsProvider(period))
        .value
        ?.where((g) => g.goal.id == goalId)
        .firstOrNull;
    if (view == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(goalsProvider(period)).hasValue
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(texts.goalGone, style: styles.bodyLarge),
              )
            : null,
      );
    }
    final share = ref
        .watch(goalPlanProvider(period))
        ?.shares
        .where((s) => s.id == goalId)
        .firstOrNull;
    final history = ref.watch(_historyProvider(goalId)).value ?? const [];
    final store = ref.read(goalStoreProvider);
    final goal = view.goal;
    final isDone = goal.state == GoalState.done;
    final date = goal.date;
    final canRepeat =
        !isDone &&
        goal.type == GoalType.yearly &&
        // Paid, or its day has gone by.
        ((view.missing == 0 && view.spent > view.reserved) ||
            (date != null && date < today));

    Future<void> undoable(
      Future<List<String>> Function() action,
      String message,
    ) async {
      final messenger = ScaffoldMessenger.of(context);
      final ids = await action();
      showUndo(messenger, texts, message, () => store.removeMoves(ids));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.name),
        actions: [
          IconButton(
            onPressed: () => context.push('/goals/item/$goalId/edit'),
            icon: const Icon(Icons.edit_outlined),
            tooltip: texts.goalEdit,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    LineIcon(goalIcon(goal.type), size: 20),
                    Flexible(
                      child: Text(
                        goalTypeName(texts, goal.type),
                        style: styles.bodyMedium,
                      ),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: MoneyText(
                    format(view.balance),
                    style: styles.headlineSmall!.copyWith(
                      fontSize: 36,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                Text(texts.goalInIt, style: styles.bodyMedium),
                const SizedBox(height: 12),
                PatternBar(
                  tint: MoneyTint.saving,
                  share: format.isHidden ? 0 : view.saved / goal.target,
                ),
                const SizedBox(height: 8),
                MoneyText(
                  texts.ofAmount(format(view.saved), format(goal.target)),
                  style: styles.bodyLarge,
                ),
                if (view.spent != view.reserved)
                  MoneyText(
                    texts.goalSpent(format(view.spent - view.reserved)),
                    style: styles.bodyLarge,
                  ),
                if (view.reserved > 0)
                  MoneyText(
                    texts.goalReserved(format(view.reserved)),
                    style: styles.bodyLarge,
                  ),
                Text(
                  goalSentence(context, view, share, format),
                  style: styles.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(texts.goalNoBank, style: styles.bodyMedium),
              ],
            ),
          ),
          if (canRepeat)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: FilledButton(
                onPressed: () => _startNext(context, ref, view, period, today),
                child: Text(texts.goalNext),
              ),
            ),
          if (!isDone)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: () => context.push('/goals/item/$goalId/add'),
                    child: Text(texts.goalAddMoney),
                  ),
                  if (view.balance > 0)
                    TextButton(
                      onPressed: () => context.push('/goals/item/$goalId/take'),
                      child: Text(texts.goalTakeOut),
                    ),
                ],
              ),
            ),
          const Divider(height: 24),
          ListTile(
            onTap: () => store.setState(
              goalId,
              goal.state == GoalState.active
                  ? GoalState.paused
                  : GoalState.active,
            ),
            title: Text(
              goal.state == GoalState.active
                  ? texts.goalPause
                  : texts.goalResume,
              style: styles.bodyLarge,
            ),
          ),
          if (!isDone)
            ListTile(
              onTap: () async {
                if (view.balance > 0) {
                  await context.push('/goals/item/$goalId/end');
                  return;
                }
                final messenger = ScaffoldMessenger.of(context);
                final isGone = await store.deleteIfUnused(goalId);
                if (!isGone) await store.setState(goalId, GoalState.done);
                showUndo(
                  messenger,
                  texts,
                  texts.goalEnded(goal.name),
                  () => isGone
                      ? store.restore(goalId)
                      : store.setState(goalId, goal.state),
                );
                if (context.mounted) Navigator.pop(context);
              },
              title: Text(texts.goalEnd, style: styles.bodyLarge),
            ),
          if (history.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(texts.goalHistory, style: styles.titleMedium),
            ),
            for (final event in history)
              Builder(
                builder: (context) {
                  final placed = placeAmount(
                    context,
                    subtitle: Text(
                      event.kind == GoalEventKind.openBill
                          ? texts.goalStillToPay(fullDate(context, event.day))
                          : fullDate(context, event.day),
                      style: styles.labelMedium,
                    ),
                    amount: MoneyText(
                      event.isIn
                          ? '+${format(event.amount)}'
                          : format(-event.amount),
                      style: styles.bodyLarge,
                    ),
                  );
                  return ListTile(
                    onTap: event.kind == GoalEventKind.expense
                        ? () => context.push('/entry/${event.id}')
                        : null,
                    title: Text(switch (event.kind) {
                      GoalEventKind.setAside => texts.goalSetAside,
                      GoalEventKind.takeOut => texts.goalTakenOut,
                      GoalEventKind.moneyBack => texts.moneyBack,
                      _ => event.name.isEmpty ? texts.goalPurchase : event.name,
                    }, style: styles.bodyLarge),
                    subtitle: placed.subtitle,
                    trailing: !event.isMove
                        ? placed.trailing
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ?placed.trailing,
                              IconButton(
                                onPressed: () async {
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  try {
                                    await store.removeMoves([event.id]);
                                  } on NotEnoughInGoalException {
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(texts.goalMoveSpent),
                                      ),
                                    );
                                    return;
                                  }
                                  showUndo(
                                    messenger,
                                    texts,
                                    texts.goalMoveRemoved,
                                    () => store.restoreMoves([event.id]),
                                  );
                                },
                                icon: const Icon(Icons.close, size: 20),
                                // There can be many of these on the page.
                                tooltip:
                                    '${texts.delete}: '
                                    '${event.isIn ? texts.goalSetAside : texts.goalTakenOut}, '
                                    '${fullDate(context, event.day)}',
                              ),
                            ],
                          ),
                  );
                },
              ),
          ],
          if (view.balance > 0 && isDone)
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextButton(
                onPressed: () => undoable(
                  () async => [
                    await store.addMove(
                      goalId,
                      kind: GoalMoveKind.takeOut,
                      amount: view.balance,
                      period: period,
                      day: today,
                    ),
                  ],
                  texts.goalMoneyFreed,
                ),
                child: Text(texts.goalFree(format(view.balance))),
              ),
            ),
        ],
      ),
    );
  }
}
