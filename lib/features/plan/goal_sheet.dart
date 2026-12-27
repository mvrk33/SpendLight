import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../domain/calendar.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../domain/yearly_costs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../state/suggestions.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/dates.dart';
import '../../ui/goal_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

enum _Pace { date, monthly, later }

/// Makes a goal, or changes one.
class GoalSheet extends ConsumerStatefulWidget {
  const GoalSheet({this.goalId, this.cost, super.key});

  final String? goalId;

  /// What a new goal is filled in from. It counts as answered once the goal is
  /// saved, and not when the sheet is closed.
  final YearlyCost? cost;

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

  /// A day that was only worked out moves along with how often it comes.
  late var _isDateChosen = widget.cost == null;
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
    } else if (widget.cost case final cost?) {
      _type = GoalType.yearly;
      _name.text = cost.name.characters.take(_longestName).string;
      _target.text = ref.read(moneyFormatProvider).editable(cost.amount);
      _date = cost.next(_today);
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

  static const _longestName = 40;

  int get _saved => _opening.text.trim().isEmpty
      ? 0
      : ref.read(moneyFormatProvider).parse(_opening.text) ?? 0;

  Future<void> _save() async {
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(goalStoreProvider);
    final name = _name.text.trim();
    final target = format.parse(_target.text)!;
    final date = _pace == _Pace.date ? _date : null;
    final monthly = _paceAmount;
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
        // The 31st stays the 31st, also when it comes first in a short month.
        dueDay: _isDateChosen ? null : widget.cost?.paidOn.day,
      );
      if (widget.cost case final cost?) {
        try {
          await ref.read(suggestionActionsProvider).settleYearly(cost);
        } on Object {
          // The goal is there, and saving it again would make a second one.
        }
      }
    }
  }

  /// What was chosen on the page of a goal to be ready before its date stays.
  int? get _paceAmount => switch (_pace) {
    _Pace.date => _view?.goal.date == null ? null : _view?.goal.monthly,
    _Pace.monthly => ref.read(moneyFormatProvider).parse(_monthly.text),
    _Pace.later => null,
  };

  /// What it would take, before anything is saved.
  String? _effect(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.read(moneyFormatProvider);
    final calendar = ref.read(calendarProvider).value;
    final target = format.parse(_target.text);
    if (target == null || calendar == null || _pace == _Pace.later) return null;
    final monthly = _paceAmount;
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
    final share = shareIfPlanned(
      planned,
      goals,
      data,
      calendar,
      data.summary(_today),
      exponent: format.exponent,
    );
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
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final isLoaded =
        ref.watch(goalsProvider(_period)).hasValue &&
        ref.watch(monthDataProvider(_period)).hasValue;
    if (!_isReady || !isLoaded) return const SizedBox(height: 200);
    final format = ref.watch(moneyFormatProvider);
    final effect = _effect(context);

    return Form(
      key: _form,
      child: SheetBody(
        title: _view == null ? texts.goalAdd : texts.goalEdit,
        button: MainButton(
          texts.save,
          onPressed: isSaving
              ? null
              : () {
                  if (_form.currentState!.validate()) saveOnce(_save);
                },
        ),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: hasLargeText(context) ? 8 : 0,
            children: [
              for (final type in GoalType.values)
                ChoiceChip(
                  avatar: LineIcon(
                    goalIcon(type),
                    size: 20,
                    color: type == _type ? palette.onChosen : palette.link,
                  ),
                  label: Text(goalTypeName(texts, type)),
                  selected: type == _type,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _type = type),
                ),
            ],
          ),
          TextFormField(
            controller: _name,
            maxLength: _longestName,
            // Keyboards learn from what is typed.
            enableIMEPersonalizedLearning: false,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: texts.name, counterText: ''),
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
          if (_type == GoalType.yearly)
            DropdownButtonFormField<int>(
              initialValue: _repeat,
              isExpanded: true,
              style: styles.body,
              icon: const LineIcon(AppIcon.down, size: 20),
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
              onChanged: (months) => setState(() {
                _repeat = months!;
                if (!_isDateChosen) {
                  _date = widget.cost!.next(_today, months: months);
                }
              }),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 2, right: 2),
            child: Semantics(
              header: true,
              child: Text(texts.goalPace, style: styles.section),
            ),
          ),
          RadioGroup<_Pace>(
            groupValue: _pace,
            onChanged: (pace) => setState(() => _pace = pace!),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: palette.field,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(Radii.tile)),
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    for (final (pace, name) in [
                      (_Pace.date, texts.goalByDate),
                      (_Pace.monthly, texts.goalByMonth),
                      (_Pace.later, texts.goalLater),
                    ])
                      RadioListTile(
                        value: pace,
                        visualDensity: const VisualDensity(vertical: -2),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 6,
                        ),
                        horizontalTitleGap: 4,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(Radii.tile),
                          ),
                        ),
                        title: Text(name, style: styles.settingTitle),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (_pace == _Pace.date)
            _DateField(
              label: texts.goalDate,
              day: _date,
              firstYear: min(_today.year - 1, _date.year),
              lastYear: _today.year + 50,
              onChanged: (day) => setState(() {
                _date = day;
                _isDateChosen = true;
              }),
            ),
          if (_pace == _Pace.monthly)
            AmountField(
              controller: _monthly,
              format: format,
              label: '${texts.goalMonthly} (${format.currency})',
              allowZero: false,
              onChanged: (_) => setState(() {}),
            ),
          if (effect != null)
            Semantics(
              liveRegion: true,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: palette.savingTile,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(Radii.key)),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 12, 15, 12),
                  child: Row(
                    children: [
                      LineIcon(
                        AppIcon.flag,
                        size: 22,
                        color: palette.savingInk,
                      ),
                      const SizedBox(width: 11),
                      Expanded(child: Text(effect, style: styles.body)),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Text(texts.goalNoBank, style: styles.rowDetail),
          ),
          saveError,
        ],
      ),
    );
  }
}

/// A day that looks like the other fields and opens the calendar.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.day,
    required this.firstYear,
    required this.lastYear,
    required this.onChanged,
  });

  final String label;
  final Day day;
  final int firstYear;
  final int lastYear;
  final ValueChanged<Day> onChanged;

  Future<void> _choose(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(day.year, day.month, day.day),
      firstDate: DateTime(firstYear),
      lastDate: DateTime(lastYear),
    );
    if (picked != null && context.mounted) onChanged(Day.of(picked));
  }

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: () => _choose(context),
        borderRadius: const BorderRadius.all(Radius.circular(Radii.field)),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: const LineIcon(AppIcon.calendar, size: 22),
          ),
          child: Text(
            fullDate(context, day),
            style: TextStyles.of(context).body,
          ),
        ),
      ),
    ),
  );
}
