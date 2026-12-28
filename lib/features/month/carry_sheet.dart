import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/dates.dart';
import '../../ui/goal_field.dart';
import '../../ui/goal_look.dart';
import '../../ui/icons.dart';
import '../../ui/money_format.dart';
import '../../ui/sheet.dart';
import 'sheet_parts.dart';

/// "March ended with 2,000 left", in the words that fit.
String carrySentence(
  BuildContext context,
  MonthData data,
  int left,
  MoneyFormat format,
) {
  final texts = Texts.of(context);
  final month = shortMonthName(context, data.previous!.period);
  final amount = format(left.abs());
  final changed = data.carryDecidedOn != null;
  if (left == 0) return texts.endedEven(month);
  if (left > 0) {
    return changed
        ? texts.carryChangedLeft(month, amount)
        : texts.endedLeft(month, amount);
  }
  return changed
      ? texts.carryChangedOver(month, amount)
      : texts.endedOver(month, amount);
}

/// Decides what happens to the money the month before had left, or was short.
class CarrySheet extends ConsumerStatefulWidget {
  const CarrySheet({required this.data, super.key});

  final MonthData data;

  @override
  ConsumerState<CarrySheet> createState() => _CarrySheetState();
}

class _CarrySheetState extends ConsumerState<CarrySheet> with SavesOnce {
  // As it was when this was opened, so it does not change while closing.
  late final _left = widget.data.undecidedCarry(ref.read(todayProvider));

  @override
  void initState() {
    super.initState();
    // Decided meanwhile, for example when the sheet comes back after a lock.
    if (_left == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) closeSheet(context);
      });
    }
  }

  Future<void> _decide(
    MonthData data,
    int left,
    int carryIn, {
    String? toGoal,
    int? at,
  }) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final goals = ref.read(goalStoreProvider);
    final move = await store.decideCarry(
      data.period,
      decidedOn: left,
      carryIn: carryIn,
      toGoal: toGoal,
      setAsideAt: at,
      today: ref.read(todayProvider),
    );
    showUndo(messenger, texts, texts.choiceSaved, () async {
      if (move != null) await goals.removeMoves([move]);
      await store.decideCarry(
        data.period,
        decidedOn: data.carryDecidedOn,
        carryIn: data.carryIn,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final data = widget.data;
    final left = _left;
    if (left == null) return const SizedBox(height: 120);
    final month = shortMonthName(context, data.period);
    final all = ref.watch(goalsProvider(data.period)).value ?? const [];
    final types = {for (final view in all) view.goal.id: view.goal.type};
    // A leftover that changed was mostly dealt with before.
    final goals = left > 0 && data.carryDecidedOn == null
        ? openGoals(all)
        : const <GoalChoice>[];

    VoidCallback? choose(int carryIn, {String? toGoal}) => isSaving
        ? null
        : toGoal == null
        ? () => saveOnce(() => _decide(data, left, carryIn))
        : () => askAndSave(
            () => whenGoalMoved(
              context,
              data,
              ref.read(todayProvider),
              GoalMoveKind.setAside,
              carryIn: carryIn,
            ),
            (at) => _decide(data, left, carryIn, toGoal: toGoal, at: at),
          );

    return SheetBody(
      title: carrySentence(context, data, left, ref.watch(moneyFormatProvider)),
      children: [
        SheetGroup(
          children: [
            AnswerRow(
              icon: left > 0 ? AppIcon.incoming : AppIcon.calendar,
              text: left == 0
                  ? texts.carryNothing(month)
                  : left > 0
                  ? texts.carryLeft(month)
                  : texts.carryOver(month),
              onTap: choose(left),
            ),
            for (final goal in goals.take(3))
              AnswerRow(
                icon: goalIcon(types[goal.id]!),
                text: texts.leftToGoal(goal.name),
                onTap: choose(left, toGoal: goal.id),
              ),
            if (left != 0)
              AnswerRow(
                icon: AppIcon.repeat,
                text: texts.carryFresh,
                onTap: choose(0),
              ),
          ],
        ),
        ?saveError,
      ],
    );
  }
}
