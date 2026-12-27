import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/calendar.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/dates.dart';
import '../../ui/goal_field.dart';
import '../../ui/sheet.dart';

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
      _amount.text = ref.read(moneyFormatProvider).editable(entry.amount);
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

  Future<void> _save() async {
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(entry == null ? texts.addIncome : texts.editIncome),
            AmountField(
              controller: _amount,
              format: format,
              label: '${texts.amount} (${format.currency})',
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
                labelText: texts.incomeLabel,
                counterText: '',
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(_day.year, _day.month, _day.day),
                    firstDate: DateTime(today.year - 10),
                    lastDate: linked == null
                        ? DateTime(today.year + 1, 12, 31)
                        : DateTime(today.year, today.month, today.day),
                  );
                  if (picked != null && mounted) {
                    setState(() => _day = Day.of(picked));
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined, size: 20),
                label: Text(dayName(context, _day, today)),
              ),
            ),
            if (linked != null)
              Text(
                texts.incomeInGoal(linked.goal.name),
                style: Theme.of(context).textTheme.bodyMedium,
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
            saveError,
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () {
                      if (_form.currentState!.validate()) saveOnce(_save);
                    },
              child: Text(texts.save),
            ),
            if (entry != null)
              TextButton(
                onPressed: isSaving
                    ? null
                    : () => saveOnce(() => _delete(entry)),
                child: Text(texts.delete),
              ),
          ],
        ),
      ),
    );
  }
}
