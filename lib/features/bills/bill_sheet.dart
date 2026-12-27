import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/category_look.dart';
import '../../ui/choice_field.dart';
import '../../ui/dates.dart';
import '../../ui/goal_field.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// Adds a fixed expense, or edits one in the month being shown.
class BillSheet extends ConsumerStatefulWidget {
  const BillSheet({this.itemId, super.key});

  final String? itemId;

  @override
  ConsumerState<BillSheet> createState() => _BillSheetState();
}

enum _PaidChoice { keep, remove }

class _BillSheetState extends ConsumerState<BillSheet> with SavesOnce {
  // The month this was opened for, also if midnight passes meanwhile. A bill
  // that exists brings its own, wherever it was opened from.
  late Period _period = ref.read(shownPeriodProvider);

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _planned = TextEditingController();
  final _actual = TextEditingController();
  FixedItemRow? _item;
  var _ready = false;
  var _status = FixedStatus.open;
  var _categoryId = 'builtin-home';
  int? _dueDay;
  Day? _lastDay;
  var _reminder = BillReminder.toPay;

  /// The goal that pays this month's payment, as far as it can.
  String? _goalId;

  /// Whether a goal was picked just now, rather than saved earlier.
  var _isGoalNew = false;

  /// What the goal has set apart for this bill already.
  int get _goalUsed {
    final item = _item;
    if (item == null || item.status == FixedStatus.skipped) return 0;
    return min(item.fromGoal, item.actual ?? item.planned);
  }

  List<GoalChoice> get _choices => payingGoals(
    ref.read(goalsProvider(ref.read(currentPeriodProvider))).value ?? const [],
    current: _item?.goalId,
    chosen: _goalId,
    used: _goalUsed,
  );

  /// How much of [amount] the goal pays. A bill that is changed keeps its share,
  /// also when the goal has more by now, unless it paid everything.
  int _fromGoal(int amount) {
    final item = _item;
    if (_goalId == null) return 0;
    final goal = _choices.where((g) => g.id == _goalId).firstOrNull;
    final most = min(amount, max(goal?.available ?? 0, 0));
    return item != null &&
            !_isGoalNew &&
            item.goalId == _goalId &&
            item.fromGoal < (item.actual ?? item.planned)
        ? min(most, item.fromGoal)
        : most;
  }

  /// What this month's payment comes to, as typed so far.
  int get _charge =>
      ref
          .read(moneyFormatProvider)
          .parse(_status == FixedStatus.paid ? _actual.text : _planned.text) ??
      0;

  /// Whether the paid amount was entered separately. Until then it follows the
  /// planned amount.
  var _hasOwnActual = false;

  @override
  void initState() {
    super.initState();
    _planned.addListener(() {
      if (!_hasOwnActual) _actual.text = _planned.text;
    });
    _load();
  }

  Future<void> _load() async {
    final id = widget.itemId;
    if (id != null) {
      final store = ref.read(ledgerStoreProvider);
      final item = await store.fixedItem(id);
      final series = item == null ? null : await store.seriesOf(item);
      final period = item == null ? null : await store.periodOf(item.monthId);
      if (!mounted) return;
      if (item == null) {
        closeSheet(context);
        return;
      }
      final format = ref.read(moneyFormatProvider);
      _item = item;
      _period = period!;
      _name.text = item.name;
      _planned.text = format.editable(item.planned);
      _actual.text = format.editable(item.actual ?? item.planned);
      _status = item.status;
      _categoryId = item.categoryId;
      _dueDay = series!.dueDay;
      _lastDay = series.lastDay;
      _reminder = series.reminder;
      _hasOwnActual = item.actual != null;
      _goalId = item.goalId;
    }
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _name.dispose();
    _planned.dispose();
    _actual.dispose();
    super.dispose();
  }

  var _isAsking = false;

  Future<void> _saveTapped() async {
    // A second tap would ask when it was paid once more.
    if (_isAsking || !_form.currentState!.validate()) return;
    _isAsking = true;
    try {
      await _askAndSave();
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _askAndSave() async {
    int? paidAt;
    final item = _item;
    if (item != null &&
        _status == FixedStatus.paid &&
        item.status != FixedStatus.paid) {
      // Not from a provider: nobody may be watching the month of this bill.
      final calendar = await ref.read(settingsStoreProvider).calendar();
      final data = await ref.read(ledgerStoreProvider).month(_period, calendar);
      if (!mounted) return;
      final when = await whenPaid(context, data, item, ref.read(todayProvider));
      if (!when.go || !mounted) return;
      paidAt = when.at;
    }
    await saveOnce(() => _save(paidAt));
  }

  Future<void> _save(int? paidAt) async {
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(ledgerStoreProvider);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    final name = _name.text.trim();
    final planned = format.parse(_planned.text)!;
    final item = _item;

    if (item == null) {
      await ref.read(settingsStoreProvider).setCurrency(format.currency);
      await store.addFixed(
        period: _period,
        calendar: calendar,
        name: name,
        planned: planned,
        categoryId: _categoryId,
        dueDay: _dueDay,
        lastDay: _lastDay,
        reminder: _reminder,
        goalId: _goalId,
        fromGoal: _fromGoal(planned),
      );
      return;
    }
    await store.updateFixed(
      item,
      calendar: calendar,
      name: name,
      planned: planned,
      categoryId: _categoryId,
      dueDay: _dueDay,
      lastDay: _lastDay,
      reminder: _reminder,
      goalId: _goalId,
      fromGoal: _fromGoal(_charge),
      status: _status,
      actual: _hasOwnActual ? format.parse(_actual.text) : null,
      paidAt: item.paidAt ?? paidAt,
    );
  }

  Future<void> _delete(FixedItemRow item) async {
    final texts = Texts.of(context);
    if (item.status != FixedStatus.paid) {
      return saveOnce(() => _remove(item));
    }
    final amount = ref.read(moneyFormatProvider)(item.actual ?? item.planned);
    final choice = await showDialog<_PaidChoice>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(texts.deletePaidTitle(item.name)),
        content: Text(texts.deletePaidBody(amount)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(texts.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _PaidChoice.remove),
            child: Text(texts.removePayment),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, _PaidChoice.keep),
            child: Text(texts.keepAsSpending),
          ),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    final today = ref.read(todayProvider);
    await saveOnce(
      () => switch (choice) {
        _PaidChoice.remove => _remove(item),
        _PaidChoice.keep => ref.read(ledgerStoreProvider).moveFixedToSpending(
          item,
          switch (item.paidAt) {
            final at? => _inPeriod(
              Day.of(DateTime.fromMillisecondsSinceEpoch(at)),
            ),
            null =>
              item.dueDate ?? (_period.contains(today) ? today : _period.start),
          },
        ),
      },
    );
  }

  /// A bill can be paid just before or after its month. The expense has to stay
  /// in the month it was planned in.
  Day _inPeriod(Day day) => day < _period.start
      ? _period.start
      : day >= _period.end
      ? _period.lastDay
      : day;

  Future<void> _remove(FixedItemRow item) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    await store.deleteFixed(item.id);
    showUndo(
      messenger,
      texts,
      texts.deletedFixed(item.name),
      () => store.restoreFixed(item.id),
    );
  }

  /// The months that can hold the last payment: the one shown and the ten years
  /// after it, plus the one chosen earlier.
  List<(Day, String)> _endMonths(BuildContext context) {
    final calendar =
        ref.read(calendarProvider).value ?? MonthCalendar(const StartDay(1));
    final chosen = _lastDay;
    var period = _period;
    final months = <(Day, String)>[];
    for (var i = 0; i < 120; i++) {
      months.add((period.lastDay, monthName(context, period)));
      period = calendar.after(period);
    }
    if (chosen != null && !months.any((m) => m.$1 == chosen)) {
      months
        ..add((chosen, monthName(context, calendar.containing(chosen))))
        ..sort((a, b) => a.$1.compareTo(b.$1));
    }
    return months;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final goals = ref.watch(goalsProvider(ref.watch(currentPeriodProvider)));
    if (!_ready || categories.isEmpty || goals.value == null) {
      return const SizedBox(height: 200);
    }
    final choices = _choices;
    final fromGoal = _fromGoal(_charge);
    final item = _item;
    // The usual suggestion may have been archived or deleted.
    if (item == null && !categories.any((c) => c.id == _categoryId)) {
      _categoryId = categories.first.id;
    }

    return Form(
      key: _form,
      child: SheetBody(
        title: item == null ? texts.addBill : texts.editBill,
        button: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            saveError,
            MainButton(texts.save, onPressed: isSaving ? null : _saveTapped),
          ],
        ),
        children: [
          // What an open bill is opened for most often comes first.
          if (item != null) ...[
            _StatusChoice(
              status: _status,
              onChanged: (status) => setState(() => _status = status),
            ),
            if (_status == FixedStatus.paid)
              AmountField(
                controller: _actual,
                format: format,
                label: texts.actualAmount,
                onChanged: (_) => setState(() => _hasOwnActual = true),
              ),
          ],
          TextFormField(
            controller: _name,
            autofocus: item == null,
            // Keyboards learn from what is typed.
            enableIMEPersonalizedLearning: false,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: texts.name),
            maxLength: 60,
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              required maxLength,
            }) => null,
            validator: (text) =>
                (text ?? '').trim().isEmpty ? texts.nameMissing : null,
          ),
          AmountField(
            controller: _planned,
            format: format,
            // Two amounts stand here once the bill is paid.
            label: _status == FixedStatus.paid
                ? '${texts.plannedAmount} (${format.currency})'
                : '${texts.amount} (${format.currency})',
            onChanged: (_) => setState(() {}),
          ),
          ChoiceField<String?>(
            label: texts.category,
            chosen: categories.any((c) => c.id == _categoryId)
                ? _categoryId
                : null,
            choices: [for (final c in categories) (c.id, _CategoryName(c))],
            onChanged: (id) => setState(() => _categoryId = id!),
          ),
          if (_categoryId == 'builtin-cardBill')
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                texts.cardBillHint,
                style: TextStyles.of(context).bodySoft,
              ),
            ),
          ChoiceField<int?>(
            label: texts.dueDay,
            chosen: _dueDay,
            choices: [
              (null, Text(texts.noDueDay)),
              for (var day = 1; day <= 31; day++) (day, Text('$day')),
            ],
            onChanged: (day) => setState(() => _dueDay = day),
          ),
          if (_dueDay != null)
            ChoiceField<BillReminder>(
              label: texts.reminder,
              helper: _reminder == BillReminder.automatic
                  ? texts.reminderAutomaticHint
                  : null,
              chosen: _reminder,
              choices: [
                (BillReminder.toPay, Text(texts.reminderToPay)),
                (BillReminder.automatic, Text(texts.reminderPaidAutomatically)),
                (BillReminder.off, Text(texts.reminderOff)),
              ],
              onChanged: (reminder) => setState(() => _reminder = reminder),
            ),
          ChoiceField<Day?>(
            label: texts.lastPayment,
            chosen: _lastDay,
            choices: [
              (null, Text(texts.noLastPayment)),
              for (final (day, name) in _endMonths(context)) (day, Text(name)),
            ],
            onChanged: (day) => setState(() => _lastDay = day),
          ),
          if (choices.isNotEmpty && _status != FixedStatus.skipped)
            GoalField(
              label: texts.payFrom,
              none: texts.payFromMonth,
              choices: choices,
              format: format,
              chosen: _goalId,
              onChanged: (id) => setState(() {
                _goalId = id;
                _isGoalNew = true;
              }),
              note: _goalId == null
                  ? null
                  : fromGoal < _charge
                  ? texts.goalPaysPart(
                      format(fromGoal),
                      format(_charge - fromGoal),
                    )
                  : texts.goalPaysOnce,
            ),
          if (item != null)
            Center(
              child: LinkButton(
                texts.delete,
                color: Palette.of(context).over,
                onPressed: isSaving ? null : () => _delete(item),
              ),
            ),
        ],
      ),
    );
  }
}

/// Whether a bill is still to pay, paid or skipped. With large text they stand
/// below each other.
class _StatusChoice extends StatelessWidget {
  const _StatusChoice({required this.status, required this.onChanged});

  final FixedStatus status;
  final ValueChanged<FixedStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    final isLarge = hasLargeText(context);
    final radius = BorderRadius.circular(isLarge ? Radii.key : 24);
    final parts = [
      for (final (value, name) in [
        (FixedStatus.open, texts.statusOpen),
        (FixedStatus.paid, texts.statusPaid),
        (FixedStatus.skipped, texts.statusSkipped),
      ])
        MergeSemantics(
          child: Semantics(
            button: true,
            selected: value == status,
            inMutuallyExclusiveGroup: true,
            child: InkWell(
              onTap: () => onChanged(value),
              borderRadius: radius,
              child: Padding(
                // The part itself is smaller than what reacts to a finger.
                padding: const EdgeInsets.all(4),
                child: AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 150),
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    color: value == status
                        ? palette.chosen
                        : palette.chosen.withValues(alpha: 0),
                  ),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: styles.smallButton.copyWith(
                      color: value == status ? palette.onChosen : palette.muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
    return Material(
      color: palette.field,
      borderRadius: radius,
      child: isLarge
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: parts,
            )
          : Row(children: [for (final part in parts) Expanded(child: part)]),
    );
  }
}

/// A category in the list, with its icon.
class _CategoryName extends StatelessWidget {
  const _CategoryName(this.category);

  final CategoryRow category;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      LineIcon(
        categoryIcon(icon: category.icon, builtIn: category.builtIn),
        size: 22,
        color: categoryTint(
          bucket: category.bucket,
          builtIn: category.builtIn,
        ).ink(Palette.of(context)),
      ),
      Expanded(
        child: Text(
          categoryName(
            Texts.of(context),
            name: category.name,
            builtIn: category.builtIn,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
