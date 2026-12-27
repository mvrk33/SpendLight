import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../domain/calendar.dart';
import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';
import '../../state/providers.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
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

class _EntrySheetState extends ConsumerState<EntrySheet> {
  final _note = TextEditingController();
  EntryRow? _entry;
  var _ready = false;
  var _saving = false;
  var _failed = false;

  /// What was typed, with `.` for decimals whatever the region uses.
  var _typed = '';
  late Day _day = ref.read(todayProvider);
  String? _categoryId;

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
        Navigator.pop(context);
        return;
      }
      _entry = entry;
      _typed = _typedFrom(entry.amount);
      _day = entry.day;
      _categoryId = entry.categoryId;
      _note.text = entry.note;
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

  Future<void> _save(CategoryRow category) async {
    // Two quick taps must not save the same expense twice.
    if (_saving || _amount <= 0) return;
    setState(() {
      _saving = true;
      _failed = false;
    });

    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final format = ref.read(moneyFormatProvider);
    final store = ref.read(ledgerStoreProvider);
    final entry = _entry;
    try {
      final startDay = await ref.read(startDayProvider.future);
      if (entry != null) {
        await store.updateExpense(
          entry.id,
          amount: _amount,
          day: _day,
          startDay: startDay,
          categoryId: category.id,
          note: _note.text.trim(),
        );
      } else {
        await ref.read(settingsStoreProvider).setCurrency(format.currency);
        final id = await store.addExpense(
          amount: _amount,
          day: _day,
          startDay: startDay,
          categoryId: category.id,
          note: _note.text.trim(),
        );
        if (!mounted) return;
        final period = Period.containing(_day, startDay);
        final name = categoryName(
          texts,
          name: category.name,
          builtIn: category.builtIn,
        );
        showUndo(
          messenger,
          texts,
          period == ref.read(shownPeriodProvider)
              ? texts.savedExpense(format(_amount), name)
              : texts.savedExpenseIn(
                  format(_amount),
                  name,
                  monthName(context, period),
                ),
          () => store.deleteEntry(id),
        );
      }
      if (mounted) Navigator.pop(context);
    } on Object {
      // Everything typed stays, so nothing has to be entered again.
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  Future<void> _delete(EntryRow entry) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(ledgerStoreProvider);
    await store.deleteEntry(entry.id);
    showUndo(
      messenger,
      texts,
      texts.deletedExpense,
      () => store.restoreEntry(entry.id),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    final format = ref.watch(moneyFormatProvider);
    final today = ref.watch(todayProvider);
    final startDay = ref.watch(startDayProvider).value;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    if (!_ready || startDay == null) return const SizedBox(height: 200);

    final entry = _entry;
    final enabled = _amount > 0 && !_saving;
    final period = Period.containing(_day, startDay);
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
                format.whileTyping(_typed),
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
          const SizedBox(height: 12),
          if (_failed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                texts.saveFailed,
                style: styles.bodyLarge!.copyWith(color: palette.over),
              ),
            ),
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
                ? _save
                : null,
          ),
          const SizedBox(height: 8),
          _Keypad(
            decimal: _exponent == 0 ? null : format.decimalSeparator,
            onPress: _press,
          ),
          if (entry != null) ...[
            const SizedBox(height: 12),
            FilledButton(
              onPressed: enabled && _categoryId != null
                  ? () => _save(
                      categories.firstWhere(
                        (c) => c.id == _categoryId,
                        orElse: () => categories.first,
                      ),
                    )
                  : null,
              child: Text(texts.save),
            ),
            TextButton(
              onPressed: _saving ? null : () => _delete(entry),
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
                          categoryIcon(category.builtIn),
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

class _Keypad extends StatelessWidget {
  const _Keypad({required this.decimal, required this.onPress});

  final String? decimal;
  final ValueChanged<String> onPress;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall;
    Widget key(String value, Widget child) => Expanded(
      child: InkWell(
        onTap: () => onPress(value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    return Column(
      children: [
        for (final row in ['123', '456', '789'])
          Row(
            children: [
              for (final digit in row.split(''))
                key(digit, Text(digit, style: style)),
            ],
          ),
        Row(
          children: [
            if (decimal case final sign?)
              key('.', Text(sign, style: style))
            else
              const Spacer(),
            key('0', Text('0', style: style)),
            key(
              '<',
              Icon(
                Icons.backspace_outlined,
                semanticLabel: Texts.of(context).eraseDigit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
