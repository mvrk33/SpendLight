import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/calendar.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';

import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/dates.dart';
import '../../ui/goal_look.dart';
import '../../ui/sheet.dart';

enum _Pace { date, monthly, later }

/// Makes a goal, or changes one.
class GoalSheet extends ConsumerStatefulWidget {
  const GoalSheet({this.goalId, super.key});

  final String? goalId;

  @override
  ConsumerState<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<GoalSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _target = TextEditingController();
  final _opening = TextEditingController();
  final _monthly = TextEditingController();
  late final Day _today = ref.read(todayProvider);
  late final Period _period = ref.read(currentPeriodProvider);
  GoalView? _view;
  var _type = GoalType.trip;
  var _pace = _Pace.date;
  late Day _date = Day.clamped(_today.year, _today.month + 6, _today.day);
  var _repeat = 12;
  var _isReady = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.goalId;
    if (id != null) {
      final view = await ref.read(goalStoreProvider).one(id, _period);
      if (!mounted) return;
      if (view == null) return closeSheet(context);
      final format = ref.read(moneyFormatProvider);
      final goal = view.goal;
      _view = view;
      _type = goal.type;
      _name.text = goal.name;
      _target.text = format.editable(goal.target);
      _opening.text = goal.opening == 0 ? '' : format.editable(goal.opening);
      _date = goal.date ?? _date;
      _repeat = goal.repeatMonths ?? 12;
      _pace = goal.date != null
          ? _Pace.date
          : goal.monthly != null
          ? _Pace.monthly
          : _Pace.later;
      if (goal.monthly case final monthly?) {
        _monthly.text = format.editable(monthly);
      }
    }
    setState(() => _isReady = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _opening.dispose();
    _monthly.dispose();
    super.dispose();
  }

  int get _saved => _opening.text.trim().isEmpty
      ? 0
      : ref.read(moneyFormatProvider).parse(_opening.text) ?? 0;

  Future<void> _save() async {
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(goalStoreProvider);
    final name = _name.text.trim();
    final target = format.parse(_target.text)!;
    final date = _pace == _Pace.date ? _date : null;
    final monthly = _pace == _Pace.monthly ? format.parse(_monthly.text) : null;
    final repeat = _type == GoalType.yearly ? _repeat : null;
    await ref.read(settingsStoreProvider).setCurrency(format.currency);
    if (_view case final view?) {
      await store.update(
        view.goal.id,
        name: name,
        type: _type,
        target: target,
        opening: _saved,
        date: date,
        monthly: monthly,
        repeatMonths: repeat,
      );
    } else {
      await store.add(
        name: name,
        type: _type,
        target: target,
        opening: _saved,
        date: date,
        monthly: monthly,
        repeatMonths: repeat,
      );
    }
  }

  /// What it would take, before anything is saved.
  String? _effect(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.read(moneyFormatProvider);
    final calendar = ref.read(calendarProvider).value;
    final target = format.parse(_target.text);
    if (target == null || calendar == null || _pace == _Pace.later) return null;
    final monthly = _pace == _Pace.monthly ? format.parse(_monthly.text) : null;
    if (_pace == _Pace.monthly && (monthly ?? 0) <= 0) return null;
    final goals = ref.read(goalsProvider(_period)).value;
    final data = ref.read(monthDataProvider(_period)).value;
    if (goals == null || data == null) return null;
    final now = max(_view?.setAsideNow ?? 0, 0);
    // As it was when the month began, like in the list.
    final missing = target - _saved - (_view?.setAside ?? 0) + now;
    if (missing - now <= 0) return texts.goalReached;
    final id = _view?.goal.id ?? '';
    final date = _pace == _Pace.date ? _date : null;
    final planned = PlannedGoal(
      id: id,
      missing: missing,
      date: date,
      monthly: monthly,
      setAsideNow: now,
    );
    // Planned with all the others, so that this promises what the list will
    // show. A new goal comes last.
    final others = plannedGoals(goals);
    final share = planGoals(
      others.any((g) => g.id == id)
          ? [for (final g in others) g.id == id ? planned : g]
          : [...others, planned],
      data,
      calendar,
      data.summary(_today),
      exponent: format.exponent,
    ).shares.firstWhere((s) => s.id == id);
    final amount = format(share.needed);
    final reached = share.reachedIn;
    if ((data.goalAmount ?? 0) == 0) return texts.goalEffectAlone(amount);
    if (reached == null) {
      return share.share > 0
          ? texts.goalVeryLong
          : texts.goalEffectNoRoom(amount);
    }
    final month = monthName(context, reached);
    return share.isShort || (date != null && reached.start > date)
        ? texts.goalEffectShort(amount, month)
        : texts.goalEffect(amount, month);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final isLoaded =
        ref.watch(goalsProvider(_period)).hasValue &&
        ref.watch(monthDataProvider(_period)).hasValue;
    if (!_isReady || !isLoaded) return const SizedBox(height: 200);
    final format = ref.watch(moneyFormatProvider);
    final effect = _effect(context);

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(_view == null ? texts.goalAdd : texts.goalEdit),
            Wrap(
              spacing: 8,
              children: [
                for (final type in GoalType.values)
                  ChoiceChip(
                    label: Text(goalTypeName(texts, type)),
                    selected: type == _type,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            TextFormField(
              controller: _name,
              maxLength: 40,
              // Keyboards learn from what is typed.
              enableIMEPersonalizedLearning: false,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: texts.name,
                counterText: '',
              ),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? texts.nameMissing : null,
            ),
            AmountField(
              controller: _target,
              format: format,
              label: '${texts.goalTarget} (${format.currency})',
              allowZero: false,
              onChanged: (_) => setState(() {}),
            ),
            AmountField(
              controller: _opening,
              format: format,
              label: texts.goalOpening,
              isOptional: true,
              onChanged: (_) => setState(() {}),
            ),
            Text(texts.goalPace, style: styles.titleMedium),
            RadioGroup<_Pace>(
              groupValue: _pace,
              onChanged: (pace) => setState(() => _pace = pace!),
              child: Column(
                children: [
                  for (final (pace, name) in [
                    (_Pace.date, texts.goalByDate),
                    (_Pace.monthly, texts.goalByMonth),
                    (_Pace.later, texts.goalLater),
                  ])
                    RadioListTile(
                      value: pace,
                      contentPadding: EdgeInsets.zero,
                      title: Text(name, style: styles.bodyLarge),
                    ),
                ],
              ),
            ),
            if (_pace == _Pace.date)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime(_date.year, _date.month, _date.day),
                      firstDate: DateTime(_today.year - 1),
                      lastDate: DateTime(_today.year + 50),
                    );
                    if (picked != null && mounted) {
                      setState(() => _date = Day.of(picked));
                    }
                  },
                  icon: const Icon(Icons.calendar_today_outlined, size: 20),
                  label: Text(fullDate(context, _date)),
                ),
              ),
            if (_pace == _Pace.monthly)
              AmountField(
                controller: _monthly,
                format: format,
                label: '${texts.goalMonthly} (${format.currency})',
                allowZero: false,
                onChanged: (_) => setState(() {}),
              ),
            if (_type == GoalType.yearly)
              DropdownButtonFormField<int>(
                initialValue: _repeat,
                isExpanded: true,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(labelText: texts.goalRepeat),
                items: [
                  for (final months in {3, 6, 12, 24, _repeat}.toList()..sort())
                    DropdownMenuItem(
                      value: months,
                      child: Text(switch (months) {
                        12 => texts.everyYear,
                        24 => texts.everyTwoYears,
                        _ => texts.everyMonths(months),
                      }),
                    ),
                ],
                onChanged: (months) => _repeat = months!,
              ),
            if (effect != null) Text(effect, style: styles.bodyLarge),
            Text(texts.goalNoBank, style: styles.bodyMedium),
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
