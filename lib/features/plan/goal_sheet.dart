import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/goal_store.dart';
import '../../data/stores/history_store.dart';
import '../../data/stores/occasion_store.dart';
import '../../domain/calendar.dart';
import '../../domain/event_link.dart';
import '../../domain/goal_plan.dart';
import '../../domain/models.dart';
import '../../domain/yearly_costs.dart';
import '../../l10n/app_localizations.dart';
import '../../state/event_counter.dart';
import '../../state/goals.dart';
import '../../state/occasions.dart';
import '../../state/providers.dart';
import '../../state/suggestions.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/chip_label.dart';
import '../../ui/choice_field.dart';
import '../../ui/dates.dart';
import '../../ui/day_field.dart';
import '../../ui/goal_art.dart';
import '../../ui/goal_look.dart';
import '../../ui/goal_picture.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/pill_choice.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';
import 'goal_row.dart';
import '../../ui/field_label.dart';

enum _Pace { date, monthly, later }

/// Makes a goal, or changes one.
class GoalSheet extends ConsumerStatefulWidget {
  const GoalSheet({
    this.goalId,
    this.costId,
    this.occasionId,
    this.askedNumber,
    super.key,
  });

  final String? goalId;

  /// The payment a new goal is filled in from. It counts as answered once the
  /// goal is saved, and not when the sheet is closed.
  final String? costId;

  /// The festival or wedding that a new goal is filled in from. The goal saves
  /// for it from then on.
  final String? occasionId;

  /// What a new goal is filled in with, see [AskedForms].
  final String? askedNumber;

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
  late final Day _last = Day(_today.year + 50, 1, 1);
  late final Period _period = ref.read(currentPeriodProvider);
  GoalView? _view;
  YearlyCost? _cost;
  OccasionView? _occasion;
  GoalWish? _asked;

  /// The new goal, once it is saved.
  String? _added;
  var _type = GoalType.trip;
  var _pace = _Pace.date;
  late Day _date = Day.clamped(_today.year, _today.month + 6, _today.day);
  var _repeat = 12;

  /// A day that was only worked out moves along with how often it comes.
  var _isDateChosen = true;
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
      _target.text = format.plain(goal.target);
      _opening.text = goal.opening == 0 ? '' : format.plain(goal.opening);
      _date = goal.date ?? _date;
      _repeat = goal.repeatMonths ?? 12;
      _pace = goal.date != null
          ? _Pace.date
          : goal.monthly != null
          ? _Pace.monthly
          : _Pace.later;
      if (goal.monthly case final monthly?) {
        _monthly.text = format.plain(monthly);
      }
    } else if (widget.costId case final id?) {
      final payment = await HistoryStore(ref.read(databaseProvider))
          .payment(id);
      if (!mounted) return;
      if (payment != null) {
        final cost = _cost = YearlyCost.of(payment, today: _today);
        _type = GoalType.yearly;
        _name.text = cost.name.characters.take(_longestName).string;
        _target.text = ref.read(moneyFormatProvider).plain(cost.amount);
        _date = cost.next(_today);
        _isDateChosen = false;
      }
    } else if (widget.occasionId case final id?) {
      final occasion = _occasion = await ref
          .read(occasionStoreProvider)
          .one(id);
      if (!mounted) return;
      if (occasion == null) return closeSheet(context);
      _type = switch (occasion.row.kind) {
        OccasionKind.trip => GoalType.trip,
        OccasionKind.party => GoalType.gift,
        _ => GoalType.want,
      };
      _name.text = occasion.name.characters.take(_longestName).string;
      final target = occasion.sum.budget ?? occasion.sum.planned;
      final format = ref.read(moneyFormatProvider);
      // Nobody typed it here, so it stays as hidden as on the page behind.
      if (target > 0 && !format.isHidden) _target.text = format.plain(target);
      if (occasion.row.startDay > _today) _date = occasion.row.startDay;
    } else if (ref.read(askedFormsProvider)[widget.askedNumber]
        case final GoalWish wish) {
      _asked = wish;
      final GoalWish(:name, :day) = wish;
      _type = GoalType.gift;
      _name.text = name.characters.take(_longestName).string;
      if (day != null && day > _today && day <= _last) _date = day;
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
      Future<String> add() => store.add(
        name: name,
        type: _type,
        target: target,
        opening: _saved,
        date: date,
        monthly: monthly,
        repeatMonths: repeat,
        // The 31st stays the 31st, also when it comes first in a short month.
        dueDay: _isDateChosen ? null : _cost?.paidOn.day,
      );
      if (_occasion case final occasion?) {
        await ref.read(occasionStoreProvider).addGoal(occasion.id, add);
      } else if (_asked?.eventId case final eventId?) {
        _added = await ref
            .read(settingsStoreProvider)
            .linkEventGoal(eventId, add);
      } else {
        _added = await add();
      }
      if (_cost case final cost?) {
        try {
          await ref.read(suggestionActionsProvider).settleYearly(cost);
        } on Object {
          // The goal is there, and saving it again would make a second one.
        }
      }
    }
  }

  Future<void> _press() async {
    if (!isComplete(_form)) return;
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final texts = Texts.of(context);
    final name = _name.text.trim();
    await saveOnce(_save);
    // Whoever comes from Event Counter has not seen where it went.
    if ((_added, _asked) case (final id?, final _?)) {
      router.push('/goals/item/$id').ignore();
      showPlanned(messenger, texts, name);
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
    return share.isShort ||
            (date != null && isTooLate(date, reached: reached, today: _today))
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
        problem: saveError,
        button: MainButton(texts.save, onPressed: isSaving ? null : _press),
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
                  label: ChipLabel(goalTypeName(texts, type)),
                  selected: type == _type,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _type = type),
                ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Follows what is chosen and typed, as the list will show it.
              GoalPicture(art: goalArt(_type, _name.text), size: 54),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _name,
                  onChanged: (_) => setState(() {}),
                  maxLength: _longestName,
                  // Keyboards learn from what is typed.
                  enableIMEPersonalizedLearning: false,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    label: FieldLabel(texts.name),
                    counterText: '',
                  ),
                  autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                  validator: (text) =>
                      (text ?? '').trim().isEmpty ? texts.nameMissing : null,
                ),
              ),
            ],
          ),
          AmountField(
            controller: _target,
            format: format,
            label: texts.goalTarget,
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
            ChoiceField<int>(
              label: texts.goalRepeat,
              chosen: _repeat,
              choices: [
                for (final months in {3, 6, 12, 24, _repeat}.toList()..sort())
                  (
                    months,
                    Text(switch (months) {
                      12 => texts.everyYear,
                      24 => texts.everyTwoYears,
                      _ => texts.everyMonths(months),
                    }),
                  ),
              ],
              onChanged: (months) => setState(() {
                _repeat = months;
                if (!_isDateChosen) {
                  _date = _cost!.next(_today, months: months);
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
          PillChoice(
            choices: [
              (_Pace.date, texts.goalByDate),
              (_Pace.monthly, texts.goalByMonth),
              (_Pace.later, texts.goalLater),
            ],
            chosen: _pace,
            onChanged: (pace) => setState(() => _pace = pace),
          ),
          if (_pace == _Pace.date)
            DayField(
              label: texts.goalDate,
              day: _date,
              first: Day(_today.year - 1, 1, 1),
              last: _last,
              onChanged: (day) => setState(() {
                _date = day;
                _isDateChosen = true;
              }),
            ),
          if (_pace == _Pace.monthly)
            AmountField(
              controller: _monthly,
              format: format,
              label: texts.goalMonthly,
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
                      Expanded(
                        child: Balanced(
                          child: Text(effect, style: styles.body),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Balanced(
              child: Text(texts.goalNoBank, style: styles.rowDetail),
            ),
          ),
        ],
      ),
    );
  }
}
