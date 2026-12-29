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
import '../../ui/day_choice.dart';
import '../../ui/goal_field.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';
import '../../ui/field_label.dart';

/// Money besides the salary, such as a bonus.
class IncomeSheet extends ConsumerStatefulWidget {
  const IncomeSheet({this.entryId, super.key});

  final String? entryId;

  @override
  ConsumerState<IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends ConsumerState<IncomeSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  EntryRow? _entry;
  String? _goalId;

  /// The goal this income was set aside for when it was entered.
  String? _linkedGoal;

  var _ready = false;

  /// While a tap on Save is being dealt with, which can take a question.
  var _isBusy = false;

  late Day _day = _firstDay();

  /// Today, or the first day of the month being looked at.
  Day _firstDay() {
    final today = ref.read(todayProvider);
    final period = ref.read(shownPeriodProvider);
    return period.contains(today) ? today : period.start;
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.entryId;
    if (id != null) {
      final entry = await ref.read(ledgerStoreProvider).entry(id);
      if (!mounted) return;
      if (entry == null) {
        closeSheet(context);
        return;
      }
      _entry = entry;
      _amount.text = ref.read(moneyFormatProvider).plain(entry.amount);
      _note.text = entry.note;
      _day = entry.day;
      final move = await ref.read(ledgerStoreProvider).moveOfIncome(id);
      if (!mounted) return;
      _linkedGoal = move?.goalId;
    }
    setState(() => _ready = true);
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isBusy || isSaving || !isComplete(_form)) return;
    _isBusy = true;
    try {
      int? recordedAt;
      if (_entry == null) {
        final calendar = await ref.read(settingsStoreProvider).calendar();
        final month = await ref
            .read(ledgerStoreProvider)
            .month(calendar.containing(_day), calendar);
        if (!mounted) return;
        final when = await whenCame(context, month, _day);
        if (!when.go || !mounted) return;
        recordedAt = when.at;
      }
      await saveOnce(() => _save(recordedAt));
    } finally {
      _isBusy = false;
    }
  }

  Future<void> _save(int? recordedAt) async {
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(ledgerStoreProvider);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    final amount = format.parse(_amount.text)!;
    if (_entry case final entry?) {
      await store.updateEntry(
        entry.id,
        amount: amount,
        day: _day,
        calendar: calendar,
        categoryId: null,
        note: _note.text.trim(),
      );
    } else {
      await ref.read(settingsStoreProvider).setCurrency(format.currency);
      await store.addEntry(
        kind: EntryKind.income,
        amount: amount,
        day: _day,
        calendar: calendar,
        note: _note.text.trim(),
        recordedAt: recordedAt,
        // Money that has not come yet cannot be set aside.
        toGoal: _day > ref.read(todayProvider) ? null : _goalId,
      );
    }
  }

  Future<void> _delete(EntryRow entry) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final ids = await store.deleteEntry(entry.id);
    showUndo(
      messenger,
      texts,
      texts.deletedFixed(entry.note.isEmpty ? texts.extraIncome : entry.note),
      () => store.restoreEntries(ids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    // A sheet that was left open for a day is for the new one, as long as nothing
    // was typed.
    ref.listen(todayProvider, (before, today) {
      if (widget.entryId == null && _amount.text.isEmpty && _day == before) {
        setState(() => _day = today);
      }
    });
    final styles = TextStyles.of(context);
    if (!_ready) return const SizedBox(height: 200);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final entry = _entry;
    final all =
        ref.watch(goalsProvider(ref.watch(currentPeriodProvider))).value ??
        const [];
    final goals = openGoals(all, chosen: _goalId);
    final linked = all.where((g) => g.goal.id == _linkedGoal).firstOrNull;
    return Form(
      key: _form,
      child: SheetBody(
        title: entry == null ? texts.addIncome : texts.editIncome,
        problem: saveError,
        button: MainButton(texts.save, onPressed: isSaving ? null : _submit),
        children: [
          AmountField(
            controller: _amount,
            format: format,
            label: texts.amount,
            isMain: true,
            allowZero: false,
            autofocus: entry == null,
          ),
          TextField(
            controller: _note,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            decoration: InputDecoration(
              label: FieldLabel(texts.incomeLabel),
              counterText: '',
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OnOneRow(
              DayChoice(
                day: _day,
                today: today,
                onChanged: (day) => setState(() => _day = day),
                // What was set aside has already come.
                onOther: () =>
                    _pickDay(today, last: linked == null ? null : today),
              ),
            ),
          ),
          if (linked != null)
            Balanced(
              child: Text(
                texts.incomeInGoal(linked.goal.name),
                style: styles.bodySoft,
              ),
            ),
          if (entry == null && goals.isNotEmpty && _day <= today)
            GoalField(
              label: texts.incomeFor,
              none: texts.incomeForMonth,
              choices: goals,
              format: null,
              chosen: _goalId,
              onChanged: (id) => setState(() => _goalId = id),
            ),
          if (entry != null)
            Center(
              child: LinkButton(
                texts.delete,
                onPressed: isSaving
                    ? null
                    : () => saveOnce(() => _delete(entry)),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickDay(Day today, {required Day? last}) async {
    final picked = await pickDayAround(context, today, from: _day, last: last);
    if (picked != null && mounted) setState(() => _day = picked);
  }
}
