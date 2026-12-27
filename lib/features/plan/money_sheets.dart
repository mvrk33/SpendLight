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
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/goal_art.dart';
import '../../ui/goal_picture.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_format.dart';
import '../../ui/money_text.dart';
import '../../ui/money_tint.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import 'left_line.dart';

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
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final goals = ref.watch(goalsProvider(_period)).value;
    final data = ref.watch(monthDataProvider(_period)).value;
    final plan = ref.watch(goalPlanProvider(_period));
    if (goals == null || data == null || plan == null) {
      return const SizedBox(height: 200);
    }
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
    if (!_isFilled) {
      _isFilled = true;
      final fill = widget.goalId == null
          // Just enough to be back within the plan, if the goal has it.
          ? min(-left, view.balance)
          : _isTaking
          ? 0
          : plan.shares.where((s) => s.id == goalId).firstOrNull?.suggested ??
                0;
      if (fill > 0) {
        final text = format.editable(fill);
        // Chosen as a whole, so that typing replaces it.
        _amount.value = TextEditingValue(
          text: text,
          selection: TextSelection(baseOffset: 0, extentOffset: text.length),
        );
      }
    }
    final amount = format.parse(_amount.text) ?? 0;
    final after = left + (_isTaking ? amount : -amount);

    return Form(
      key: _form,
      child: SheetBody(
        title: _isTaking ? texts.goalTakeOut : texts.goalAddMoney,
        button: MainButton(
          texts.save,
          kind: _isTaking ? MainButtonKind.primary : MainButtonKind.setAside,
          onPressed: isSaving
              ? null
              : () {
                  if (_form.currentState!.validate()) {
                    saveOnce(() => _save(view.goal.id));
                  }
                },
        ),
        children: [
          if (widget.goalId == null)
            DropdownButtonFormField<String>(
              initialValue: goalId,
              isExpanded: true,
              style: styles.body,
              icon: const LineIcon(AppIcon.down, size: 20),
              decoration: InputDecoration(labelText: texts.goalFrom),
              items: [
                for (final g in choices)
                  DropdownMenuItem(
                    value: g.goal.id,
                    child: Text(
                      texts.goalWithAmount(g.goal.name, format(g.balance)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (id) => setState(() => _goalId = id),
            )
          else
            _GoalLine(
              view: view,
              format: format,
              details: texts.goalHolds(format(view.balance)),
            ),
          AmountField(
            controller: _amount,
            format: format,
            label: '${texts.amount} (${format.currency})',
            allowZero: false,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          if (data.salary != null) _LeftAfter(after, format: format),
          saveError,
        ],
      ),
    );
  }
}

/// Which goal a sheet is about.
class _GoalLine extends StatelessWidget {
  const _GoalLine({
    required this.view,
    required this.format,
    required this.details,
  });

  final GoalView view;
  final MoneyFormat format;
  final String details;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return MergeSemantics(
      child: Row(
        children: [
          GoalRing(
            art: goalArt(view.goal.type, view.goal.name),
            saved: view.saved,
            target: view.goal.target,
            format: format,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  view.goal.name,
                  style: styles.rowTitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                MoneyText(details, style: styles.rowDetail),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Says what a sheet leaves for the rest of the month while an amount is typed.
class _LeftAfter extends StatelessWidget {
  const _LeftAfter(this.left, {required this.format});

  final int left;
  final MoneyFormat format;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
    child: LeftLine(
      Texts.of(context).goalLeftAfter(format(left)),
      amount: format(left),
      isLit: left > 0,
      alignment: MainAxisAlignment.start,
    ),
  );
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
      child: SheetBody(
        title: texts.setAsideTitle,
        button: MainButton(
          texts.setAsideAmount(format(total)),
          kind: MainButtonKind.setAside,
          onPressed: isSaving || total <= 0
              ? null
              : () {
                  if (_form.currentState!.validate()) saveOnce(_save);
                },
        ),
        children: [
          for (final view in active)
            _GoalAmount(
              view: view,
              format: format,
              controller: _amounts[view.goal.id]!,
              onChanged: () => setState(() {}),
            ),
          if (data.salary != null)
            _LeftAfter(data.summary(_today).left - total, format: format),
          Text(texts.goalNoBank, style: TextStyles.of(context).rowDetail),
          saveError,
        ],
      ),
    );
  }
}

/// A goal beside the field for what it gets. With large text the field goes
/// below the name.
class _GoalAmount extends StatelessWidget {
  const _GoalAmount({
    required this.view,
    required this.format,
    required this.controller,
    required this.onChanged,
  });

  final GoalView view;
  final MoneyFormat format;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final line = _GoalLine(
      view: view,
      format: format,
      details: texts.ofAmount(format(view.saved), format(view.goal.target)),
    );
    final field = Semantics(
      label: view.goal.name,
      child: AmountField(
        controller: controller,
        format: format,
        label: texts.amount,
        isOptional: true,
        onChanged: (_) => onChanged(),
      ),
    );
    return hasLargeText(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [line, field],
          )
        : Row(
            children: [
              Expanded(flex: 190, child: line),
              const SizedBox(width: 10),
              Expanded(flex: 130, child: field),
            ],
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
    final styles = TextStyles.of(context);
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

    final chosen = _amount.text.trim().isEmpty
        ? null
        : format.parse(_amount.text);
    final paces = [
      if (needed > 0) (texts.paceNeeded(format(needed)), needed),
      if (spare > 0)
        for (final (name, percent) in [
          (texts.paceGentle, 10),
          (texts.paceSteady, 20),
          (texts.paceStrong, 35),
        ])
          ('$name, ${format(part(percent))}', part(percent)),
    ];

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.goalsAmountTitle,
        button: MainButton(
          texts.save,
          onPressed: isSaving
              ? null
              : () {
                  if (_form.currentState!.validate()) saveOnce(_save);
                },
        ),
        children: [
          Text(texts.goalsAmountBody, style: styles.bodySoft),
          AmountField(
            controller: _amount,
            format: format,
            label: '${texts.goalsAmountLabel} (${format.currency})',
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          if (paces.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: hasLargeText(context) ? 8 : 0,
              children: [
                for (final (name, amount) in paces)
                  ChoiceChip(
                    // Large text needs a second line.
                    label: Text(name, maxLines: 2, softWrap: true),
                    labelPadding: hasLargeText(context)
                        ? const EdgeInsets.symmetric(horizontal: 14)
                        : null,
                    showCheckmark: false,
                    selected: amount == chosen,
                    onSelected: (_) =>
                        setState(() => _amount.text = format.editable(amount)),
                  ),
              ],
            ),
          if (spare > 0) Text(texts.paceNote, style: styles.rowDetail),
          saveError,
        ],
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
    final format = ref.watch(moneyFormatProvider);
    final goals = ref.watch(goalsProvider(_period)).value ?? const [];
    final view = goals.where((g) => g.goal.id == widget.goalId).firstOrNull;
    if (view == null) return const SizedBox(height: 200);
    final others = [
      for (final other in goals)
        if (other.goal.id != view.goal.id && other.goal.state != GoalState.done)
          other,
    ];
    Widget choice(Widget leading, String title, Future<void> Function() end) =>
        ListRow(
          leading: leading,
          title: title,
          trailing: const RowArrow(),
          onTap: isSaving ? null : () => saveOnce(end),
        );

    return SheetBody(
      title: texts.goalEnd,
      children: [
        Text(
          texts.goalEndTitle(format(view.balance)),
          style: TextStyles.of(context).label,
          textAlign: TextAlign.center,
        ),
        GroupedList(
          margin: EdgeInsets.zero,
          children: [
            choice(
              const IconTile(AppIcon.wallet, tint: MoneyTint.need),
              texts.goalEndMonth,
              () => _end(view),
            ),
            for (final other in others)
              choice(
                GoalPicture(
                  art: goalArt(other.goal.type, other.goal.name),
                  size: 38,
                ),
                texts.goalEndOther(other.goal.name),
                () => _end(view, to: other.goal.id),
              ),
            choice(
              const IconTile(AppIcon.lock),
              texts.goalEndKeep,
              () => _end(view, keep: true),
            ),
          ],
        ),
        saveError,
      ],
    );
  }
}
