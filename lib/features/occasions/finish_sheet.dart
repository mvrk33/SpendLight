import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/big_amount.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'occasion_texts.dart';

/// Sums an occasion up before it is put away.
class FinishOccasionSheet extends ConsumerStatefulWidget {
  const FinishOccasionSheet({required this.occasionId, super.key});

  final String occasionId;

  @override
  ConsumerState<FinishOccasionSheet> createState() =>
      _FinishOccasionSheetState();
}

class _FinishOccasionSheetState extends ConsumerState<FinishOccasionSheet>
    with SavesOnce {
  static const _most = 3;

  Future<void> _finish(OccasionView view) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(occasionStoreProvider);
    await store.setDone(view.id, isDone: true);
    showUndo(
      messenger,
      texts,
      texts.occasionDone(view.name),
      () => store.setDone(view.id, isDone: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(occasionsProvider).value;
    final view = all?.where((o) => o.id == widget.occasionId).firstOrNull;
    if (view == null) return const SizedBox(height: 200);
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final goal = ref
        .watch(goalsProvider(ref.watch(currentPeriodProvider)))
        .value
        ?.where((g) => g.goal.id == view.goalId)
        .firstOrNull;
    final most = [
      for (final cost in view.costs)
        if (cost.sum.spent > 0) cost,
    ]..sort((a, b) => b.sum.spent.compareTo(a.sum.spent));
    final open = view.costs.where((c) => c.sum.open > 0).length;
    // As it will be once it is finished: nothing more is paid.
    final spare = switch (view.sum.budget) {
      final budget? => budget - view.sum.spent,
      null => null,
    };

    Widget note(String text) => Balanced(
      child: MoneyText(
        text,
        textAlign: TextAlign.center,
        style: styles.bodySoft,
      ),
    );

    return SheetBody(
      title: texts.occasionFinishTitle(view.name),
      problem: saveError,
      button: MainButton(
        texts.occasionFinishShort,
        onPressed: isSaving || view.isDone
            ? null
            : () => saveOnce(() => _finish(view)),
      ),
      children: [
        MergeSemantics(
          child: Column(
            children: [
              Text(texts.occasionSpentAll, style: styles.label),
              BigAmount(
                view.sum.spent,
                format: format,
                alignment: Alignment.center,
              ),
              if (spare != null)
                MoneyText(
                  finalLine(texts, spare, format(spare.abs())),
                  textAlign: TextAlign.center,
                  style: styles.body,
                ),
            ],
          ),
        ),
        if (most.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(3, 4, 3, 7),
                child: Semantics(
                  header: true,
                  child: Text(texts.occasionMost, style: styles.group),
                ),
              ),
              GroupedList(
                margin: EdgeInsets.zero,
                lineStart: 17,
                children: [
                  for (final cost in most.take(_most))
                    ListRow(
                      padding: const EdgeInsets.symmetric(horizontal: 17),
                      title: cost.name,
                      details: costLine(
                        texts,
                        cost.sum.settled,
                        format,
                      ).details,
                      amount: format(cost.sum.spent),
                    ),
                ],
              ),
            ],
          ),
        if (open > 0) note(texts.occasionFinishOpen(open)),
        if (goal != null && goal.balance > 0)
          note(texts.occasionGoalLeft(format(goal.balance), goal.goal.name)),
        note(texts.occasionFinishBody),
      ],
    );
  }
}
