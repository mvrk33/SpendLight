import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/goal_look.dart';
import '../../ui/sheet.dart';

/// Puts money into one goal, or takes some out.
class GoalMoveSheet extends ConsumerStatefulWidget {
  const GoalMoveSheet({required this.goalId, required this.kind, super.key});

  /// Null to choose one, for taking money out after an overspend.
  final String? goalId;
  final GoalMoveKind kind;

  @override
  ConsumerState<GoalMoveSheet> createState() => _GoalMoveSheetState();
}

class _GoalMoveSheetState extends ConsumerState<GoalMoveSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late final Period _period = ref.read(currentPeriodProvider);
  late final Day _today = ref.read(todayProvider);
  late String? _goalId = widget.goalId;
  var _isFilled = false;

  bool get _isTaking => widget.kind == GoalMoveKind.takeOut;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(String goalId) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(goalStoreProvider);
    final id = await store.addMove(
      goalId,
      kind: widget.kind,
      amount: ref.read(moneyFormatProvider).parse(_amount.text)!,
      period: _period,
      day: _today,
    );
    showUndo(
      messenger,
      texts,
      _isTaking ? texts.goalMoneyFreed : texts.goalMoneyAdded,
      () => store.removeMoves([id]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final format = ref.watch(moneyFormatProvider);
    final goals = ref.watch(goalsProvider(_period)).value;
    final data = ref.watch(monthDataProvider(_period)).value;
    if (goals == null || data == null) return const SizedBox(height: 200);
    final choices = [
      for (final g in goals)
        // The chosen one stays, also when it is emptied while this closes.
        if (g.balance > 0 || g.goal.id == _goalId) g,
    ];
    // The least important goal is the first to give something up.
    final goalId = _goalId ??= choices.lastOrNull?.goal.id;
    final view = goals.where((g) => g.goal.id == goalId).firstOrNull;
    if (view == null) return const SizedBox(height: 120);
    final left = data.summary(_today).left;
    if (!_isFilled && widget.goalId == null) {
      _isFilled = true;
      // Just enough to be back within the plan, if the goal has it.
      if (left < 0) {
        _amount.text = format.editable(min(-left, view.balance));
      }
    }
    final amount = format.parse(_amount.text) ?? 0;

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(_isTaking ? texts.goalTakeOut : texts.goalAddMoney),
            if (widget.goalId == null)
              DropdownButtonFormField<String>(
                initialValue: goalId,
                isExpanded: true,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(labelText: texts.goalFrom),
                items: [
                  for (final g in choices)
                    DropdownMenuItem(
                      value: g.goal.id,
                      child: Text(
                        texts.goalWithAmount(g.goal.name, format(g.balance)),
                      ),
                    ),
                ],
                onChanged: (id) => setState(() => _goalId = id),
              )
            else
              Text(
                texts.goalWithAmount(view.goal.name, format(view.balance)),
                style: styles.bodyLarge,
              ),
            AmountField(
              controller: _amount,
              format: format,
              label: '${texts.amount} (${format.currency})',
              allowZero: false,
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
            if (data.salary != null)
              Text(
                texts.goalLeftAfter(
                  format(left + (_isTaking ? amount : -amount)),
                ),
                style: styles.bodyLarge,
              ),
            saveError,
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () {
                      if (_form.currentState!.validate()) {
                        saveOnce(() => _save(view.goal.id));
                      }
                    },
              child: Text(texts.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sets this month's amounts aside for all goals at once.
class SetAsideSheet extends ConsumerStatefulWidget {
  const SetAsideSheet({super.key});

  @override
  ConsumerState<SetAsideSheet> createState() => _SetAsideSheetState();
}

class _SetAsideSheetState extends ConsumerState<SetAsideSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amounts = <String, TextEditingController>{};
  late final Period _period = ref.read(currentPeriodProvider);
  late final Day _today = ref.read(todayProvider);

  @override
  void dispose() {
    for (final amount in _amounts.values) {
      amount.dispose();
    }
    super.dispose();
  }

  Map<String, int> get _entered {
    final format = ref.read(moneyFormatProvider);
    return {
      for (final MapEntry(:key, :value) in _amounts.entries)
        key: value.text.trim().isEmpty ? 0 : format.parse(value.text) ?? 0,
    };
  }

  Future<void> _save() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(goalStoreProvider);
    final ids = await store.setAside(_entered, period: _period, day: _today);
    showUndo(
      messenger,
      texts,
      texts.goalMoneyAdded,
      () => store.removeMoves(ids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final format = ref.watch(moneyFormatProvider);
    final goals = ref.watch(goalsProvider(_period)).value;
    final data = ref.watch(monthDataProvider(_period)).value;
    final plan = ref.watch(goalPlanProvider(_period));
    if (goals == null || data == null || plan == null) {
      return const SizedBox(height: 200);
    }
    final active = [
      for (final g in goals)
        if (g.isActive) g,
    ];
    final shares = {for (final s in plan.shares) s.id: s};
    for (final view in active) {
      _amounts.putIfAbsent(view.goal.id, () {
        final suggested = shares[view.goal.id]?.suggested ?? 0;
        return TextEditingController(
          text: suggested == 0 ? '' : format.editable(suggested),
        );
      });
    }
    final total = _entered.values.fold(0, (a, b) => a + b);

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(texts.setAsideTitle),
            Text(texts.goalNoBank, style: styles.bodyMedium),
            for (final view in active)
              AmountField(
                controller: _amounts[view.goal.id]!,
                format: format,
                label: view.goal.name,
                icon: goalIcon(view.goal.type),
                isOptional: true,
                onChanged: (_) => setState(() {}),
              ),
            if (data.salary != null)
              Text(
                texts.goalLeftAfter(format(data.summary(_today).left - total)),
                style: styles.bodyLarge,
              ),
            saveError,
            FilledButton(
              onPressed: isSaving || total <= 0
                  ? null
                  : () {
                      if (_form.currentState!.validate()) saveOnce(_save);
                    },
              child: Text(texts.setAsideAmount(format(total))),
            ),
          ],
        ),
      ),
    );
  }
}

/// How much goes to goals each month.
class GoalAmountSheet extends ConsumerStatefulWidget {
  const GoalAmountSheet({super.key});

  @override
  ConsumerState<GoalAmountSheet> createState() => _GoalAmountSheetState();
}

class _GoalAmountSheetState extends ConsumerState<GoalAmountSheet>
    with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  late final Period _period = ref.read(currentPeriodProvider);
  var _isFilled = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final format = ref.read(moneyFormatProvider);
    await ref.read(settingsStoreProvider).setCurrency(format.currency);
    await ref
        .read(goalStoreProvider)
        .setMonthlyAmount(format.parse(_amount.text)!, period: _period);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final format = ref.watch(moneyFormatProvider);
    final data = ref.watch(monthDataProvider(_period)).value;
    if (data == null) return const SizedBox(height: 200);
    if (!_isFilled) {
      _isFilled = true;
      if (data.goalAmount case final amount?) {
        _amount.text = format.editable(amount);
      }
    }
    final summary = data.summary(ref.watch(todayProvider));
    final needed =
        ref
            .watch(goalPlanProvider(_period))
            ?.shares
            .fold(0, (sum, share) => sum + share.needed) ??
        0;
    // A share of what is left after bills is fair at any income. A share of
    // the whole pay is not.
    final spare = max(summary.moneyIn - summary.fixed, 0);
    int part(int percent) {
      final whole = spare * percent ~/ 100;
      final step = pow(10, format.exponent).toInt() * 100;
      return whole >= step ? whole - whole % step : whole;
    }

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(texts.goalsAmountTitle),
            Text(texts.goalsAmountBody, style: styles.bodyMedium),
            AmountField(
              controller: _amount,
              format: format,
              label: '${texts.goalsAmountLabel} (${format.currency})',
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
            if (spare > 0 || needed > 0)
              Wrap(
                spacing: 8,
                children: [
                  if (needed > 0)
                    ActionChip(
                      label: Text(texts.paceNeeded(format(needed))),
                      onPressed: () => setState(
                        () => _amount.text = format.editable(needed),
                      ),
                    ),
                  if (spare > 0)
                    for (final (name, percent) in [
                      (texts.paceGentle, 10),
                      (texts.paceSteady, 20),
                      (texts.paceStrong, 35),
                    ])
                      ActionChip(
                        label: Text('$name, ${format(part(percent))}'),
                        onPressed: () => setState(
                          () => _amount.text = format.editable(part(percent)),
                        ),
                      ),
                ],
              ),
            if (spare > 0) Text(texts.paceNote, style: styles.bodyMedium),
            saveError,
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () {
                      if (_form.currentState!.validate()) saveOnce(_save);
                    },
              child: Text(texts.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ends a goal that still has money in it, after asking where that goes.
class EndGoalSheet extends ConsumerStatefulWidget {
  const EndGoalSheet({required this.goalId, super.key});

  final String goalId;

  @override
  ConsumerState<EndGoalSheet> createState() => _EndGoalSheetState();
}

class _EndGoalSheetState extends ConsumerState<EndGoalSheet> with SavesOnce {
  late final Period _period = ref.read(currentPeriodProvider);
  late final Day _today = ref.read(todayProvider);

  /// [to] is another goal, or null for this month. Not moving anything keeps
  /// the money saved.
  Future<void> _end(GoalView view, {String? to, bool keep = false}) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(goalStoreProvider);
    final moves = await store.finish(
      view,
      to: to,
      keep: keep,
      period: _period,
      day: _today,
    );
    showUndo(
      messenger,
      texts,
      texts.goalEnded(view.goal.name),
      () => store.reopen(view, moves),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final format = ref.watch(moneyFormatProvider);
    final goals = ref.watch(goalsProvider(_period)).value ?? const [];
    final view = goals.where((g) => g.goal.id == widget.goalId).firstOrNull;
    if (view == null) return const SizedBox(height: 200);
    Widget choice(String title, VoidCallback onTap) => ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: !isSaving,
      onTap: onTap,
      title: Text(title, style: styles.bodyLarge),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(texts.goalEndTitle(format(view.balance))),
          choice(texts.goalEndMonth, () => saveOnce(() => _end(view))),
          for (final other in goals)
            if (other.goal.id != view.goal.id &&
                other.goal.state != GoalState.done)
              choice(
                texts.goalEndOther(other.goal.name),
                () => saveOnce(() => _end(view, to: other.goal.id)),
              ),
          choice(
            texts.goalEndKeep,
            () => saveOnce(() => _end(view, keep: true)),
          ),
          saveError,
        ],
      ),
    );
  }
}
