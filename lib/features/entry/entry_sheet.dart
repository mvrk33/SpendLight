import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/stores/ledger_store.dart';
import '../../data/stores/settings_store.dart';
import '../../domain/calendar.dart';
import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';
import '../../state/goals.dart';
import '../../state/pay_bill.dart';
import '../../state/providers.dart';
import '../../ui/amount_field.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/goal_field.dart';
import '../../ui/keypad.dart';
import '../../ui/money_format.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';

/// Type an amount, tap a category, done. An existing expense is saved with a
/// button instead, so that looking at it cannot change it.
class EntrySheet extends ConsumerStatefulWidget {
  const EntrySheet({this.entryId, super.key});

  final String? entryId;

  @override
  ConsumerState<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<EntrySheet> with SavesOnce {
  final _note = TextEditingController();
  EntryRow? _entry;
  var _ready = false;

  /// What was typed, with `.` for decimals whatever the region uses.
  var _typed = '';
  late Day _day = ref.read(todayProvider);
  String? _categoryId;

  /// The goal that pays, as far as it can.
  String? _goalId;

  /// Whether a goal was picked just now, rather than saved earlier.
  var _isGoalNew = false;

  /// What that goal pays for this expense already, less what came back to it.
  var _goalUsed = 0;

  /// Everything that came back. It goes to the goal first.
  var _cameBack = 0;

  /// How much of [amount] the chosen goal pays. An expense that is changed keeps
  /// its share, also when the goal has more by now, unless it paid everything.
  int _fromGoal(int amount) {
    final entry = _entry;
    final goalId = _goalId;
    if (goalId == null) return 0;
    final goal = _choices.where((g) => g.id == goalId).firstOrNull;
    final most = min(amount, max(goal?.available ?? 0, 0));
    return entry != null &&
            !_isGoalNew &&
            entry.goalId == goalId &&
            entry.fromGoal < entry.amount
        ? min(most, entry.fromGoal)
        : most;
  }

  List<GoalChoice> get _choices => payingGoals(
    ref.read(goalsProvider(ref.read(currentPeriodProvider))).value ?? const [],
    current: _entry?.goalId,
    chosen: _goalId,
    used: _goalUsed,
    back: _cameBack,
  );

  @override
  void initState() {
    super.initState();
    // Read now, because the app may be locked by the time it is needed.
    _settings = ref.read(settingsStoreProvider);
    _lifecycle = AppLifecycleListener(
      onHide: _keepDraft,
      onShow: () => WidgetsBinding.instance.addPostFrameCallback((_) {
        // Gone when the app locked meanwhile. The draft is then still needed.
        if (mounted) _settings.setEntryDraft(null);
      }),
    );
    _load();
  }

  late final SettingsStore _settings;
  late final AppLifecycleListener _lifecycle;

  /// Locking removes this sheet. A half-typed expense comes back afterwards.
  void _keepDraft() {
    if (_entry != null || _typed.isEmpty || isSaving) return;
    _settings.setEntryDraft({
      'typed': _typed,
      'day': '$_day',
      'note': _note.text,
      'goal': _goalId,
    });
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
      _typed = _typedFrom(entry.amount);
      _day = entry.day;
      _categoryId = entry.categoryId;
      _note.text = entry.note;
      _goalId = entry.goalId;
      _cameBack = await ref.read(ledgerStoreProvider).cameBackFor(entry.id);
      if (!mounted) return;
      _goalUsed = max(entry.fromGoal - _cameBack, 0);
    } else {
      final draft = await _settings.takeEntryDraft();
      if (!mounted) return;
      if (draft != null) {
        _typed = draft['typed']! as String;
        _day = Day.parse(draft['day']! as String);
        _note.text = draft['note']! as String;
        _goalId = draft['goal'] as String?;
      }
    }
    setState(() => _ready = true);
  }

  int get _exponent => ref.read(moneyFormatProvider).exponent;

  String _typedFrom(int minor) {
    final size = pow10(_exponent);
    final fraction = minor % size;
    return fraction == 0
        ? '${minor ~/ size}'
        : '${minor ~/ size}.${'$fraction'.padLeft(_exponent, '0')}';
  }

  int get _amount =>
      parseMinor(_typed, exponent: _exponent, groupSeparator: '') ?? 0;

  @override
  void dispose() {
    _lifecycle.dispose();
    _note.dispose();
    super.dispose();
  }

  void _press(String key) {
    var next = _typed;
    if (key == '<') {
      if (next.isNotEmpty) next = next.substring(0, next.length - 1);
    } else if (key == '.') {
      if (_exponent == 0 || next.contains('.')) return;
      next = next.isEmpty ? '0.' : '$next.';
    } else {
      next = next == '0' ? key : '$next$key';
      if (parseMinor(next, exponent: _exponent, groupSeparator: '') == null) {
        return;
      }
    }
    HapticFeedback.selectionClick();
    setState(() => _typed = next);
  }

  Future<void> _pickDay(Day today) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_day.year, _day.month, _day.day),
      firstDate: DateTime(today.year - 10),
      lastDate: DateTime(today.year + 1, 12, 31),
    );
    if (picked != null && mounted) setState(() => _day = Day.of(picked));
  }

  @override
  String? describeError(Object error) =>
      error is MoreCameBackException ? Texts.of(context).expenseTooSmall : null;

  /// A card bill mostly repeats purchases that were logged already.
  Future<void> _addTapped(CategoryRow category) async {
    var amount = _amount;
    if (category.builtIn == 'cardBill') {
      final rest = await _askCard();
      if (rest == null || !mounted) return;
      amount = rest;
    }
    if (amount > 0) {
      final calendar = await ref.read(settingsStoreProvider).calendar();
      final data = await ref
          .read(ledgerStoreProvider)
          .month(calendar.containing(_day), calendar);
      if (!mounted) return;
      final when = await whenSpent(context, data, _day);
      if (!when.go || !mounted) return;
      return saveOnce(() => _add(category, amount, when.at));
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(Texts.of(context).cardNothing)));
    closeSheet(context);
  }

  /// What is left of a card bill, or null when the question was closed.
  Future<int?> _askCard() async {
    final logged = await showDialog<int>(
      context: context,
      builder: (context) => _CardDialog(format: ref.read(moneyFormatProvider)),
    );
    return logged == null ? null : _amount - logged;
  }

  Future<void> _updateTapped(EntryRow entry) async {
    var amount = _amount;
    if (_categoryId == 'builtin-cardBill' && entry.categoryId != _categoryId) {
      final rest = await _askCard();
      if (rest == null || !mounted) return;
      if (rest <= 0) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(Texts.of(context).cardNothing)),
          );
        return saveOnce(() => _delete(entry));
      }
      amount = rest;
    }
    await saveOnce(() => _update(entry, amount));
  }

  Future<void> _add(CategoryRow category, int amount, int? recordedAt) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(ledgerStoreProvider);
    final shown = ref.read(shownPeriodProvider);
    final calendar = await ref.read(settingsStoreProvider).calendar();
    await ref.read(settingsStoreProvider).setCurrency(format.currency);
    final id = await store.addEntry(
      amount: amount,
      day: _day,
      calendar: calendar,
      categoryId: category.id,
      note: _note.text.trim(),
      recordedAt: recordedAt,
      goalId: _goalId,
      fromGoal: _fromGoal(amount),
    );
    if (!mounted) return;
    final period = calendar.containing(_day);
    final name = categoryName(
      texts,
      name: category.name,
      builtIn: category.builtIn,
    );
    showUndo(
      messenger,
      texts,
      category.builtIn == 'cash'
          ? texts.cashSaved(format(amount))
          : period == shown
          ? texts.savedExpense(format(amount), name)
          : texts.savedExpenseIn(
              format(amount),
              name,
              monthName(context, period),
            ),
      () => store.deleteEntry(id),
    );
  }

  Future<void> _update(EntryRow entry, int amount) async {
    final store = ref.read(ledgerStoreProvider);
    await store.updateEntry(
      entry.id,
      amount: amount,
      day: _day,
      calendar: await ref.read(settingsStoreProvider).calendar(),
      // Kept as it is when its category is no longer offered.
      categoryId: _categoryId,
      note: _note.text.trim(),
      goalId: _goalId,
      fromGoal: _fromGoal(amount),
    );
  }

  Future<void> _delete(EntryRow entry) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    final ids = await store.deleteEntry(entry.id);
    showUndo(
      messenger,
      texts,
      ids.length > 1 ? texts.deletedWithBack : texts.deletedExpense,
      () => store.restoreEntries(ids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final calendar = ref.watch(calendarProvider).value;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final goals = ref.watch(goalsProvider(ref.watch(currentPeriodProvider)));
    if (!_ready || calendar == null || goals.value == null) {
      return const SizedBox(height: 200);
    }
    final choices = _choices;
    final fromGoal = _fromGoal(_amount);

    final entry = _entry;
    final enabled = _amount > 0 && !isSaving;
    final period = calendar.containing(_day);
    final yesterday = today.addDays(-1);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(entry == null ? texts.add : texts.editExpense),
          Semantics(
            liveRegion: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${format.whileTyping(_typed)} ${format.currency}',
                style: TextStyle(
                  fontSize: 44,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: _amount > 0 ? palette.ink : palette.muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final (day, label) in [
                (today, texts.today),
                (yesterday, texts.yesterday),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _day == day,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _day = day),
                ),
              ChoiceChip(
                label: Text(
                  _day == today || _day == yesterday
                      ? texts.pickDate
                      : dayName(context, _day, today),
                ),
                selected: _day != today && _day != yesterday,
                showCheckmark: false,
                onSelected: (_) => _pickDay(today),
              ),
            ],
          ),
          if (period != ref.watch(shownPeriodProvider))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                texts.goesToMonth(monthName(context, period)),
                style: styles.labelMedium,
              ),
            ),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            // Keyboards learn from what is typed. Notes should stay private.
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            inputFormatters: [LengthLimitingTextInputFormatter(200)],
            decoration: InputDecoration(labelText: texts.note),
          ),
          if (choices.isNotEmpty) ...[
            const SizedBox(height: 8),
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
              // Said before saving, because the rest comes out of the month.
              note: _goalId != null && fromGoal < _amount
                  ? texts.goalPaysPart(
                      format(fromGoal),
                      format(_amount - fromGoal),
                    )
                  : null,
            ),
          ],
          const SizedBox(height: 12),
          saveError,
          if (entry == null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(texts.chooseCategory, style: styles.labelMedium),
            ),
          _CategoryGrid(
            categories: categories,
            selected: entry == null ? null : _categoryId,
            onTap: entry != null
                ? (category) => setState(() => _categoryId = category.id)
                : enabled
                ? _addTapped
                : null,
          ),
          const SizedBox(height: 8),
          Keypad(
            decimal: _exponent == 0 ? null : format.decimalSeparator,
            onPress: _press,
          ),
          if (entry != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: enabled ? () => _updateTapped(entry) : null,
              child: Text(texts.save),
            ),
            TextButton(
              onPressed: isSaving
                  ? null
                  : () => context.pushReplacement('/entry/${entry.id}/back'),
              child: Text(texts.moneyBack),
            ),
            TextButton(
              onPressed: isSaving ? null : () => saveOnce(() => _delete(entry)),
              child: Text(texts.delete),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selected,
    required this.onTap,
  });

  final List<CategoryRow> categories;
  final String? selected;
  final ValueChanged<CategoryRow>? onTap;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    // Fewer, wider columns when the text is large.
    final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
    final columns = scale > 1.6 ? 2 : (scale > 1.2 ? 3 : 4);

    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        children: [
          for (final category in categories)
            SizedBox(
              width: constraints.maxWidth / columns,
              child: Semantics(
                button: true,
                enabled: onTap != null,
                selected: selected == null ? null : category.id == selected,
                child: InkWell(
                  onTap: onTap == null ? null : () => onTap!(category),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 60),
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 2,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        width: 1.5,
                        color: category.id == selected
                            ? palette.ink
                            : Colors.transparent,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          categoryIcon(
                            icon: category.icon,
                            builtIn: category.builtIn,
                          ),
                          size: 22,
                          color: onTap == null ? palette.muted : palette.ink,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          categoryName(
                            texts,
                            name: category.name,
                            builtIn: category.builtIn,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium!
                              .copyWith(
                                color: onTap == null
                                    ? palette.muted
                                    : palette.ink,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Asks how much of a card bill was logged before. Closes with that amount.
class _CardDialog extends StatefulWidget {
  const _CardDialog({required this.format});

  final MoneyFormat format;

  @override
  State<_CardDialog> createState() => _CardDialogState();
}

class _CardDialogState extends State<_CardDialog> {
  final _form = GlobalKey<FormState>();
  final _logged = TextEditingController(text: '0');

  @override
  void dispose() {
    _logged.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(texts.cardTitle),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(texts.cardBody),
            const SizedBox(height: 8),
            AmountField(
              controller: _logged,
              format: widget.format,
              label: '${texts.cardLogged} (${widget.format.currency})',
              autofocus: true,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(texts.cancel),
        ),
        TextButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.pop(context, widget.format.parse(_logged.text));
          },
          child: Text(texts.save),
        ),
      ],
    );
  }
}
