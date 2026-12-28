import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../data/stores/occasion_store.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/goal_look.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// Chooses the goal that saves for an occasion, or leads to a new one.
class OccasionGoalSheet extends ConsumerStatefulWidget {
  const OccasionGoalSheet({required this.occasionId, super.key});

  final String occasionId;

  @override
  ConsumerState<OccasionGoalSheet> createState() => _OccasionGoalSheetState();
}

class _OccasionGoalSheetState extends ConsumerState<OccasionGoalSheet>
    with SavesOnce {
  Future<void> _choose(OccasionView view, GoalView? goal) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(occasionStoreProvider);
    if (goal?.goal.id == view.goalId) return;
    await store.setGoal(view.id, goal?.goal.id);
    showUndo(
      messenger,
      texts,
      goal == null
          ? texts.occasionGoalUnset(view.name)
          : texts.occasionGoalSet(goal.goal.name, view.name),
      () => store.setGoal(view.id, view.goalId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final view = ref
        .watch(occasionsProvider)
        .value
        ?.where((o) => o.id == widget.occasionId)
        .firstOrNull;
    final goals = ref
        .watch(goalsProvider(ref.watch(currentPeriodProvider)))
        .value;
    if (view == null || goals == null) return const SizedBox(height: 200);
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final offered = [
      for (final goal in goals)
        if (goal.goal.state != GoalState.done || goal.goal.id == view.goalId)
          goal,
    ];

    Widget row(GoalView? goal) {
      final isChosen = goal?.goal.id == view.goalId;
      return Semantics(
        inMutuallyExclusiveGroup: true,
        selected: isChosen,
        child: ListRow(
          leading: goal == null
              ? const IconTile(AppIcon.close)
              : IconTile(
                  goalIconFor(goal.goal.type, goal.goal.name),
                  tint: MoneyTint.saving,
                ),
          title: goal?.goal.name ?? texts.occasionGoalNone,
          details: goal == null
              ? null
              : texts.ofAmount(format(goal.saved), format(goal.goal.target)),
          trailing: SizedBox(
            width: 22,
            child: isChosen
                ? LineIcon(
                    AppIcon.check,
                    size: 22,
                    stroke: 2.4,
                    color: Palette.of(context).link,
                  )
                : null,
          ),
          onTap: isSaving ? null : () => saveOnce(() => _choose(view, goal)),
        ),
      );
    }

    return SheetBody(
      title: texts.occasionSave,
      problem: saveError,
      button: MainButton(
        texts.occasionGoalNew,
        kind: MainButtonKind.setAside,
        onPressed: isSaving
            ? null
            : () => context.pushReplacement('/goals/new?occasion=${view.id}'),
      ),
      children: [
        Balanced(
          child: Text(
            texts.occasionSaveBody,
            textAlign: TextAlign.center,
            style: TextStyles.of(context).label,
          ),
        ),
        if (offered.isNotEmpty)
          GroupedList(
            margin: EdgeInsets.zero,
            children: [
              // Only worth a row when there is one to give up.
              if (view.goalId != null) row(null),
              for (final goal in offered) row(goal),
            ],
          ),
      ],
    );
  }
}
