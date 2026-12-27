import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/files/csv_store.dart';
import '../../data/files/file_exchange.dart';
import '../../domain/csv_codec.dart';
import '../../domain/csv_import.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';

/// Brings in a CSV file: one from this app as it is, any other after choosing
/// what its columns mean. Nothing is saved before the last button.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  List<CsvRow> _rows = const [];
  Map<String, int> _existing = const {};
  var _hasHeader = true;
  int? _date;
  int? _amount;
  int? _note;
  int? _category;
  var _order = DateOrder.dayFirst;
  var _spent = SpentSign.negative;
  var _decimal = '.';
  var _isBusy = false;
  String? _problem;

  bool get _isOwn => CsvStore.isOwnFile(_rows);

  Future<void> _run(Future<void> Function(Texts texts) action) async {
    if (_isBusy) return;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isBusy = true;
      _problem = null;
    });
    try {
      await action(texts);
    } on OtherCurrencyException catch (e) {
      _problem = texts.importOtherCurrency(e.currency);
    } on OtherMonthsException {
      _problem = texts.importOtherMonths;
    } on NotEnoughInGoalException {
      _problem = texts.importGoalShort;
    } on BadFileException catch (e) {
      _problem = texts.importBadLine(e.line);
    } on FileTooLargeException {
      _problem = texts.importTooLarge;
    } on Object {
      _problem = texts.importUnreadable;
    }
    if (mounted) {
      setState(() => _isBusy = false);
    } else if (_problem != null) {
      // The app locked in between, which takes the page and the database away.
      messenger.showSnackBar(SnackBar(content: Text(texts.importBrokenOff)));
    }
  }

  Future<void> _pick() => _run((texts) async {
    final file = await ref
        .read(lockProvider.notifier)
        .duringSystemScreen(ref.read(fileExchangeProvider).pick);
    if (file == null) return;
    String text;
    try {
      text = utf8.decode(file.bytes);
    } on FormatException {
      // Older programs still write this.
      text = decodeWindows(file.bytes);
    }
    final rows = readCsv(text);
    if (rows.isEmpty || rows.first.cells.length < 2) {
      throw const FormatException();
    }
    _existing = await ref.read(csvStoreProvider).existingKeys();
    _rows = rows;
    if (!_isOwn) _guess();
  });

  /// Suggests what each column is, from its name and content.
  void _guess() {
    final names = [for (final c in _rows.first.cells) c.trim().toLowerCase()];
    // A date in the first row means that there are no column names, whatever
    // words the row contains.
    _hasHeader = _rows.first.cells.every((c) => guessDateOrder([c]) == null);
    const date = r'date|datum|fecha|\bday\b';
    int? named(String pattern) {
      if (!_hasHeader) return null;
      final index = names.indexWhere(
        (n) =>
            n.contains(RegExp(pattern)) &&
            (pattern == date || !n.contains(RegExp(date))),
      );
      return index < 0 ? null : index;
    }

    final body = _hasHeader ? _rows.skip(1) : _rows;
    List<String> column(int index) => [
      for (final row in body)
        if (index < row.cells.length && row.cells[index].trim().isNotEmpty)
          row.cells[index],
    ];

    _date = named(date);
    _amount =
        named('amount|debit|withdraw|betrag|importe') ?? named('value|sum');
    _note = named('note|descr|narrat|detail|payee|merchant|memo|title|name');
    _category = named('categ|type');
    for (var i = 0; i < names.length && _date == null; i++) {
      if (guessDateOrder(column(i)) != null) _date = i;
    }
    if (_date case final date?) {
      _order = guessDateOrder(column(date)) ?? DateOrder.dayFirst;
    }
    if (_amount case final amount?) {
      final amounts = column(amount);
      _decimal = guessDecimal(
        amounts,
        exponent: ref.read(moneyFormatProvider).exponent,
      );
      _spent = amounts.any(hasBankMark)
          ? SpentSign.positive
          : amounts.any(isNegativeAmount)
          ? SpentSign.negative
          : SpentSign.all;
    }
  }

  ImportPlan? _lastPlan;
  Object? _planKey;

  /// Worked out again only when something it depends on has changed, because a
  /// file can have thousands of rows.
  ImportPlan? get _plan {
    final date = _date;
    final amount = _amount;
    if (date == null || amount == null) return null;
    final key = (
      _rows, _hasHeader, date, amount, _note, _category, _order, _spent, //
      _decimal,
    );
    if (key == _planKey) return _lastPlan;
    _planKey = key;
    return _lastPlan = ImportPlan.of(
      _hasHeader ? _rows.sublist(1) : _rows,
      ImportColumns(
        date: date,
        amount: amount,
        note: _note,
        category: _category,
        order: _order,
        spent: _spent,
        decimal: _decimal,
      ),
      exponent: ref.read(moneyFormatProvider).exponent,
      existing: _existing,
    );
  }

  Future<void> _importOwn() => _run((texts) async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(csvStoreProvider).importOwn(_rows);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texts.importOwnDone(result.added, result.skipped)),
        ),
      );
    if (mounted) Navigator.pop(context);
  });

  Future<void> _import(ImportPlan plan) => _run((texts) async {
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(csvStoreProvider);
    final categories = await ref.read(categoryStoreProvider).offered();
    await ref
        .read(settingsStoreProvider)
        .setCurrency(ref.read(moneyFormatProvider).currency);
    final batch = await store.importEntries(
      plan.entries,
      calendar: await ref.read(settingsStoreProvider).calendar(),
      categoryIds: {
        for (final c in categories)
          categoryName(texts, name: c.name, builtIn: c.builtIn).toLowerCase():
              c.id,
      },
      otherwise: categories
          .firstWhere(
            (c) => c.builtIn == 'other',
            orElse: () => categories.first,
          )
          .id,
    );
    showUndo(
      messenger,
      texts,
      texts.importDone(plan.entries.length),
      () => store.undoImport(batch),
    );
    if (mounted) Navigator.pop(context);
  });

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    return PopScope(
      canPop: !_isBusy,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.csvImport)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_isBusy) const LinearProgressIndicator(),
            if (_problem case final problem?)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    problem,
                    style: styles.bodyLarge!.copyWith(
                      color: Palette.of(context).over,
                    ),
                  ),
                ),
              ),
            if (_rows.isEmpty) ...[
              Text(texts.importPickBody, style: styles.bodyLarge),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isBusy ? null : _pick,
                child: Text(texts.restorePick),
              ),
            ] else if (_isOwn) ...[
              Text(texts.importOwn, style: styles.bodyLarge),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _isBusy ? null : _importOwn,
                child: Text(texts.csvImport),
              ),
            ] else
              ..._columns(texts, styles),
          ],
        ),
      ),
    );
  }

  List<Widget> _columns(Texts texts, TextTheme styles) {
    final first = _rows.first.cells;
    final format = ref.watch(moneyFormatProvider);
    final plan = _plan;

    Widget choice<T>(
      String label,
      T value,
      List<(T, String)> options,
      ValueChanged<T> onChanged,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final (option, name) in options)
            DropdownMenuItem(value: option, child: Text(name)),
        ],
        onChanged: (chosen) => setState(() => onChanged(chosen as T)),
      ),
    );
    final columns = [
      (null, texts.importNone),
      for (var i = 0; i < first.length; i++)
        (i, _hasHeader ? first[i] : texts.importColumn(i + 1)),
    ];

    return [
      Text(texts.importColumns, style: styles.bodyLarge),
      const SizedBox(height: 12),
      choice<int?>(texts.importDate, _date, columns, (v) => _date = v),
      choice<int?>(texts.amount, _amount, columns, (v) => _amount = v),
      choice<int?>(texts.note, _note, columns, (v) => _note = v),
      choice<int?>(texts.category, _category, columns, (v) => _category = v),
      choice(texts.importOrder, _order, [
        (DateOrder.dayFirst, texts.importDayFirst),
        (DateOrder.monthFirst, texts.importMonthFirst),
        (DateOrder.yearFirst, texts.importYearFirst),
      ], (v) => _order = v),
      choice(texts.importSpent, _spent, [
        (SpentSign.negative, texts.importNegative),
        (SpentSign.positive, texts.importPositive),
        (SpentSign.all, texts.importAll),
      ], (v) => _spent = v),
      choice(texts.importDecimal, _decimal, const [
        ('.', '1,234.56'),
        (',', '1.234,56'),
      ], (v) => _decimal = v),
      SwitchListTile(
        value: _hasHeader,
        onChanged: (value) => setState(() => _hasHeader = value),
        contentPadding: EdgeInsets.zero,
        title: Text(texts.importHeader, style: styles.bodyLarge),
      ),
      const Divider(height: 24),
      if (plan == null)
        Text(texts.importNeeds, style: styles.bodyLarge)
      else ...[
        Text(
          texts.importCounts(
            plan.entries.length,
            plan.duplicates.length,
            plan.rejected.length,
          ),
          style: styles.titleMedium,
        ),
        for (final entry in plan.entries.take(3))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${shortDate(context, entry.day)} ${entry.day.year}, '
                    '${entry.note.isEmpty ? entry.category : entry.note}',
                    style: styles.bodyLarge,
                  ),
                ),
                Text(
                  '${entry.isIncome ? '+' : ''}${format(entry.amount)}',
                  style: styles.bodyLarge,
                ),
              ],
            ),
          ),
        for (final (:line, :reason) in plan.rejected.take(5))
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(switch (reason) {
              RejectReason.date => texts.importBadDate(line),
              RejectReason.amount => texts.importBadAmount(line),
            }, style: styles.bodyMedium),
          ),
        if (plan.rejected.length > 5)
          Text(
            texts.importMoreRejected(plan.rejected.length - 5),
            style: styles.bodyMedium,
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _isBusy || plan.entries.isEmpty
              ? null
              : () => _import(plan),
          child: Text(texts.importButton(plan.entries.length)),
        ),
      ],
    ];
  }
}
