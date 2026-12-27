import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/dates.dart';
import '../../ui/sheet.dart';

/// Money that came back for an expense: a refund, or a friend paying a share.
class MoneyBackSheet extends ConsumerStatefulWidget {
  const MoneyBackSheet({this.expenseId, this.entryId, super.key});

  /// Set when adding, for the expense it belongs to.
  final String? expenseId;

  /// Set when changing money that already came back.
  final String? entryId;

  @override
  ConsumerState<MoneyBackSheet> createState() => _MoneyBackSheetState();
}

class _MoneyBackSheetState extends ConsumerState<MoneyBackSheet>
    with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  EntryRow? _expense;
  EntryRow? _entry;
  var _backs = const <EntryRow>[];
  var _most = 0;
  late Day _day = ref.read(todayProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = ref.read(ledgerStoreProvider);
    final id = widget.entryId;
    final entry = id == null ? null : await store.entry(id);
    final expenseId = widget.expenseId ?? entry?.refersTo;
    final expense = expenseId == null ? null : await store.entry(expenseId);
    if (!mounted) return;
    if (expense == null) {
      closeSheet(context);
      return;
    }
    final most =
        expense.amount - await store.cameBackFor(expense.id, except: id);
    final backs = await store.moneyBackFor(expense.id);
    if (!mounted) return;
    setState(() {
      _backs = backs;
      _expense = expense;
      _entry = entry;
      _most = most;
      _day = entry?.day ?? _day;
      _amount.text = ref
          .read(moneyFormatProvider)
          .editable(entry?.amount ?? most);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  String? describeError(Object error) => error is MoreCameBackException
      ? Texts.of(context)
            .moneyBackTooMuch(ref.read(moneyFormatProvider).plain(_most))
      : null;

  Future<void> _save() async => ref
      .read(ledgerStoreProvider)
      .saveMoneyBack(
        id: _entry?.id,
        expenseId: _expense!.id,
        amount: ref.read(moneyFormatProvider).parse(_amount.text)!,
        day: _day,
        calendar: await ref.read(settingsStoreProvider).calendar(),
      );

  Future<void> _delete(EntryRow entry) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final ids = await store.deleteEntry(entry.id);
    showUndo(
      messenger,
      texts,
      texts.deletedFixed(texts.moneyBack),
      () => store.restoreEntries(ids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    if (_expense == null) return const SizedBox(height: 200);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final entry = _entry;
    final EntryRow expense = _expense!;
    // It returns to the goal first, up to what the goal paid.
    final typed = format.parse(_amount.text) ?? 0;
    // Shared out by day, and on one day in the order of entry.
    final own = _backs.indexWhere((e) => e.id == entry?.id);
    var other = 0;
    for (final (index, back) in _backs.indexed) {
      if (back.id != entry?.id &&
          (back.day < _day || (back.day == _day && (own < 0 || index < own)))) {
        other += back.amount;
      }
    }
    final int toGoal =
        min<int>(expense.fromGoal, other + typed) -
        min<int>(expense.fromGoal, other);
    final goal = ref
        .watch(goalsProvider(ref.watch(currentPeriodProvider)))
        .value
        ?.where((g) => g.goal.id == expense.goalId)
        .firstOrNull;

    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            SheetTitle(texts.moneyBack),
            Text(
              goal == null || toGoal <= 0
                  ? texts.moneyBackHint
                  : toGoal < typed
                  ? texts.moneyBackPart(format(toGoal), goal.goal.name)
                  : texts.moneyBackGoal(format(toGoal), goal.goal.name),
              style: styles.bodyMedium,
            ),
            AmountField(
              controller: _amount,
              format: format,
              label: '${texts.amount} (${format.currency})',
              allowZero: false,
              autofocus: true,
              onChanged: (_) => setState(() {}),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime(_day.year, _day.month, _day.day),
                    firstDate: DateTime(today.year - 10),
                    lastDate: DateTime(today.year + 1, 12, 31),
                  );
                  if (picked != null && mounted) {
                    setState(() => _day = Day.of(picked));
                  }
                },
                icon: const Icon(Icons.calendar_today_outlined, size: 20),
                label: Text(dayName(context, _day, today)),
              ),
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
