import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../domain/calendar.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/pay_bill.dart';
import '../../state/people.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/buttons.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/day_choice.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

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

  /// The amount that was filled in, to tell whether anything was typed.
  var _filled = '';

  /// Then the expense is only the user's own share of a bill.
  var _isSplit = false;
  late Day _day = ref.read(todayProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = ref.read(ledgerStoreProvider);
    final debts = ref.read(debtStoreProvider);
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
    final isSplit = await debts.isSplit(expense.id);
    if (!mounted) return;
    setState(() {
      _backs = backs;
      _isSplit = isSplit;
      _expense = expense;
      _entry = entry;
      _most = most;
      _day = entry?.day ?? _day;
      _amount.text = _filled = ref
          .read(moneyFormatProvider)
          .plain(entry?.amount ?? most);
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

  var _isAsking = false;

  Future<void> _submit() async {
    // A second tap would ask the same question once more.
    if (_isAsking || isSaving || !isComplete(_form)) return;
    _isAsking = true;
    try {
      int? recordedAt;
      if (_entry == null) {
        final ledger = ref.read(ledgerStoreProvider);
        final calendar = await ref.read(settingsStoreProvider).calendar();
        final month = await ledger.month(calendar.containing(_day), calendar);
        if (!mounted) return;
        final when = await whenCame(context, month, _day);
        if (!when.go || !mounted) return;
        recordedAt = when.at;
      }
      await saveOnce(() => _save(recordedAt));
    } finally {
      _isAsking = false;
    }
  }

  Future<void> _save(int? recordedAt) async => ref
      .read(ledgerStoreProvider)
      .saveMoneyBack(
        id: _entry?.id,
        expenseId: _expense!.id,
        amount: ref.read(moneyFormatProvider).parse(_amount.text)!,
        day: _day,
        calendar: await ref.read(settingsStoreProvider).calendar(),
        recordedAt: recordedAt,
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
    // A sheet that was left open for a day is for the new one, as long as nothing
    // was typed.
    ref.listen(todayProvider, (before, today) {
      if (widget.entryId == null && _amount.text == _filled && _day == before) {
        setState(() => _day = today);
      }
    });
    final categories = ref.watch(allCategoriesProvider);
    // Its category would be missing for a moment.
    if (_expense == null || !categories.hasValue && !categories.hasError) {
      return const SizedBox(height: 200);
    }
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

    final category = categories.value
        ?.where((c) => c.id == expense.categoryId)
        .firstOrNull;
    final name = categoryName(
      texts,
      name: category?.name,
      builtIn: category?.builtIn,
    );
    final date = dayName(context, expense.day, today);

    return Form(
      key: _form,
      child: SheetBody(
        title: texts.moneyBack,
        spacing: 14,
        problem: saveError,
        button: MainButton(texts.save, onPressed: isSaving ? null : _submit),
        children: [
          // What it came back for.
          DecoratedBox(
            decoration: BoxDecoration(
              color: Palette.of(context).field,
              borderRadius: BorderRadius.circular(Radii.tile),
            ),
            child: ListRow(
              leading: IconTile(
                categoryIcon(icon: category?.icon, builtIn: category?.builtIn),
                tint: categoryTint(
                  bucket: category?.bucket,
                  builtIn: category?.builtIn,
                ),
              ),
              title: expense.note.isEmpty ? name : expense.note,
              details: expense.note.isEmpty ? date : '$date, $name',
              amount: format(expense.amount),
            ),
          ),
          AmountField(
            controller: _amount,
            format: format,
            label: texts.amount,
            isMain: true,
            allowZero: false,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OnOneRow(
              DayChoice(
                day: _day,
                today: today,
                onChanged: (day) => setState(() => _day = day),
                onOther: () async {
                  final picked = await pickDayAround(
                    context,
                    today,
                    from: _day,
                  );
                  if (picked != null && mounted) setState(() => _day = picked);
                },
              ),
            ),
          ),
          MoneyText(
            goal == null || toGoal <= 0
                ? (_isSplit ? texts.splitMoneyBack : texts.moneyBackHint)
                : toGoal < typed
                ? texts.moneyBackPart(format(toGoal), goal.goal.name)
                : texts.moneyBackGoal(format(toGoal), goal.goal.name),
            strong: [if (goal != null && toGoal > 0) format(toGoal)],
            style: TextStyles.of(context).bodySoft,
          ),
          if (entry != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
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
}
