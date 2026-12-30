import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/occasion_store.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/festivals.dart';
import '../../state/goals.dart';
import '../../state/occasions.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/balanced_text.dart';
import '../../ui/buttons.dart';
import '../../ui/money_text.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';

/// Keeps money for a festival aside before the month has used it up. It really
/// goes into a goal, so "kept aside" is never said of money that is still there
/// to spend.
class KeepSheet extends ConsumerStatefulWidget {
  const KeepSheet({required this.occasionId, super.key});

  final String occasionId;

  @override
  ConsumerState<KeepSheet> createState() => _KeepSheetState();
}

class _KeepSheetState extends ConsumerState<KeepSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  var _isFilled = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(OccasionView view, int kept, int? at) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final format = ref.read(moneyFormatProvider);
    await ref.read(settingsStoreProvider).setCurrency(format.currency);
    final undo = await ref
        .read(festivalActionsProvider)
        .setAside(
          view,
          amount: format.parse(_amount.text)!,
          target: stillNeeded(view) ?? 0,
          ready: view.row.startDay,
          recordedAt: at,
        );
    showUndo(messenger, texts, texts.goalMoneyAdded, undo);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final period = ref.watch(currentPeriodProvider);
    final today = ref.watch(todayProvider);
    final data = ref.watch(monthDataProvider(period)).value;
    final goals = ref.watch(goalsProvider(period)).value;
    final view = ref
        .watch(occasionsProvider)
        .value
        ?.where((o) => o.id == widget.occasionId)
        .firstOrNull;
    if (view == null || data == null || goals == null) {
      return const SizedBox(height: 200);
    }
    final kept = ref.watch(keptForProvider)[view.id] ?? 0;
    final inGoal =
        goals.where((g) => g.goal.id == view.goalId).firstOrNull?.balance ?? 0;
    final needed = stillNeeded(view);
    if (!_isFilled) {
      _isFilled = true;
      final fill = math.max((needed ?? 0) - kept, 0);
      // Nobody typed it here, so it stays as hidden as on the page behind.
      if (fill > 0 && !format.isHidden) _amount.text = format.plain(fill);
    }
    final amount = format.parse(_amount.text) ?? 0;
    final left = data.summary(today).left - amount;

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.keepTitle(view.name),
        problem: saveError,
        button: MainButton(
          amount > 0 ? texts.keepAmount(format(amount)) : texts.festivalKeep,
          kind: MainButtonKind.setAside,
          onPressed: isSaving
              ? null
              : () {
                  if (isComplete(_form)) {
                    askAndSave(
                      () => whenGoalMoved(
                        context,
                        data,
                        today,
                        GoalMoveKind.setAside,
                      ),
                      (at) => _save(view, kept, at),
                    );
                  }
                },
        ),
        children: [
          Balanced(
            child: Text(
              texts.keepBody,
              textAlign: TextAlign.center,
              style: styles.label,
            ),
          ),
          AmountField(
            controller: _amount,
            format: format,
            label: texts.amount,
            isMain: true,
            allowZero: false,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          if (inGoal > 0)
            MoneyText(
              '${texts.goalInIt}: ${format(inGoal)}',
              style: styles.bodySoft,
            ),
          if (data.salary != null)
            MoneyText(
              texts.goalLeftAfter(format(left)),
              strong: [format(left)],
              style: styles.body,
            ),
          Balanced(child: Text(texts.goalNoBank, style: styles.rowDetail)),
        ],
      ),
    );
  }
}
