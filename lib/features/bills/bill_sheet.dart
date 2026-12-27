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
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/goal_field.dart';
import '../../ui/sheet.dart';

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

  Future<void> _saveTapped() async {
    if (!_form.currentState!.validate()) return;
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(item == null ? texts.addFixed : texts.editFixed),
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
              label: '${texts.amount} (${format.currency})',
              onChanged: (_) => setState(() {}),
            ),
            DropdownButtonFormField<String>(
              initialValue: categories.any((c) => c.id == _categoryId)
                  ? _categoryId
                  : null,
              isExpanded: true,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(labelText: texts.category),
              items: [
                for (final c in categories)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text(
                      categoryName(texts, name: c.name, builtIn: c.builtIn),
                    ),
                  ),
              ],
              onChanged: (id) => setState(() => _categoryId = id!),
            ),
            if (_categoryId == 'builtin-cardBill')
              Text(
                texts.cardBillHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            DropdownButtonFormField<int?>(
              initialValue: _dueDay,
              isExpanded: true,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(labelText: texts.dueDay),
              items: [
                DropdownMenuItem(value: null, child: Text(texts.noDueDay)),
                for (var day = 1; day <= 31; day++)
                  DropdownMenuItem(value: day, child: Text('$day')),
              ],
              onChanged: (day) => setState(() => _dueDay = day),
            ),
            if (_dueDay != null)
              DropdownButtonFormField<BillReminder>(
                initialValue: _reminder,
                isExpanded: true,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(
                  labelText: texts.reminder,
                  helperText: _reminder == BillReminder.automatic
                      ? texts.reminderAutomaticHint
                      : null,
                  helperMaxLines: 4,
                ),
                items: [
                  for (final (reminder, name) in [
                    (BillReminder.toPay, texts.reminderToPay),
                    (BillReminder.automatic, texts.reminderPaidAutomatically),
                    (BillReminder.off, texts.reminderOff),
                  ])
                    DropdownMenuItem(value: reminder, child: Text(name)),
                ],
                onChanged: (reminder) => setState(() => _reminder = reminder!),
              ),
            DropdownButtonFormField<Day?>(
              initialValue: _lastDay,
              isExpanded: true,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(labelText: texts.lastPayment),
              items: [
                DropdownMenuItem(value: null, child: Text(texts.noLastPayment)),
                for (final (day, name) in _endMonths(context))
                  DropdownMenuItem(value: day, child: Text(name)),
              ],
              onChanged: (day) => _lastDay = day,
            ),
            if (item != null) ...[
              SegmentedButton<FixedStatus>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: FixedStatus.open,
                    label: Text(texts.statusOpen),
                  ),
                  ButtonSegment(
                    value: FixedStatus.paid,
                    label: Text(texts.statusPaid),
                  ),
                  ButtonSegment(
                    value: FixedStatus.skipped,
                    label: Text(texts.statusSkipped),
                  ),
                ],
                selected: {_status},
                onSelectionChanged: (chosen) =>
                    setState(() => _status = chosen.single),
              ),
              if (_status == FixedStatus.paid)
                AmountField(
                  controller: _actual,
                  format: format,
                  label: texts.actualAmount,
                  onChanged: (_) => setState(() => _hasOwnActual = true),
                ),
            ],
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
            saveError,
            FilledButton(
              onPressed: isSaving ? null : _saveTapped,
              child: Text(texts.save),
            ),
            if (item != null)
              TextButton(
                onPressed: isSaving ? null : () => _delete(item),
                child: Text(texts.delete),
              ),
          ],
        ),
      ),
    );
  }
}
