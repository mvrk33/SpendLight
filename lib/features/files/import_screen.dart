import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/files/csv_store.dart';
import '../../data/files/file_exchange.dart';
import '../../domain/csv_codec.dart';
import '../../domain/csv_import.dart';
import '../../domain/indian_letters.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/problem_text.dart';
import '../../ui/sheet.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';
import 'backup_path.dart';
import 'choice_sheet.dart';
import '../../ui/page_start.dart';
import 'steps.dart';

/// Brings in a CSV file: one from this app as it is, any other after choosing
/// what its columns mean. Nothing is saved before the last button.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  final _scroll = ScrollController();
  var _name = '';
  List<CsvRow> _rows = const [];
  Map<String, int> _existing = const {};

  /// How many cells the widest row has. The first one can be a short title.
  var _width = 0;
  var _hasHeader = true;
  int? _date;
  int? _amount;
  int? _note;
  int? _category;

  /// Says which amounts were spent, for [SpentSign.column].
  int? _direction;
  var _order = DateOrder.dayFirst;
  var _spent = SpentSign.negative;
  var _decimal = '.';
  var _isBusy = false;
  String? _problem;

  bool get _isOwn => CsvStore.isOwnFile(_rows);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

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
      // Without a file it stands above the button that was just pressed.
      if (_problem != null && _rows.isNotEmpty) showStart(context, _scroll);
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
      text = decodeUtf16(file.bytes) ?? utf8.decode(file.bytes);
    } on FormatException {
      // Older programs still write this.
      text = decodeWindows(file.bytes);
    }
    var rows = readCsv(text);
    if (!CsvStore.isOwnFile(rows)) rows = readTable(text);
    if (rows.isEmpty || rows.first.cells.length < 2) {
      throw const FormatException();
    }
    _existing = await ref.read(csvStoreProvider).existingKeys();
    _name = file.name;
    _rows = rows;
    _width = rows.fold(0, (most, row) => max(most, row.cells.length));
    if (mounted) showStart(context, _scroll);
    if (!_isOwn) _guess();
  });

  /// Suggests what each column is, from its name and content.
  void _guess() {
    final names = [
      for (final c in _rows.first.cells) plainLetters(c.trim().toLowerCase()),
    ];
    // A date in the first row means that there are no column names, whatever
    // words the row contains.
    _hasHeader = _rows.first.cells.every((c) => guessDateOrder([c]) == null);
    const date = r'date|datum|fecha|\bday\b|तारीख|दिनांक|तिथि';
    int? named(String pattern, {String? not}) {
      if (!_hasHeader) return null;
      for (final (index, n) in names.indexed) {
        if (n.contains(RegExp(pattern)) &&
            (pattern == date || !n.contains(RegExp(date))) &&
            (not == null || !n.contains(RegExp(not))) &&
            // `Type` or `Debit/Credit` with nothing but DR and CR in it.
            !isDirectionColumn(_column(index))) {
          return index;
        }
      }
      return null;
    }

    _order = DateOrder.dayFirst;
    _date = named(date);
    // Of two columns the one for what was spent.
    _amount =
        named('$_debit|निकासी', not: 'card|acc|a/c') ??
        named(
          'amount|betrag|importe|राशि|रकम',
          not: 'credit|deposit|balance|intl|foreign|international|जमा|शेष',
        ) ??
        named('value|sum');
    _note = named(
      'note|descr|narrat|detail|remark|particular|comment|payee|merchant|memo|title|name|विवरण|नोट|नाम',
    );
    _category = named('categ|type|श्रेणी|कैटेगरी|कैटेगिरी');
    for (var i = 0; i < _width && _date == null; i++) {
      if (guessDateOrder(_column(i)) != null) _date = i;
    }
    if (_date case final date?) {
      _order = guessDateOrder(_column(date)) ?? DateOrder.dayFirst;
    }
    _guessAmounts();
  }

  // Names of columns for money that went out, and for money that came in.
  static const _debit = r'debit|withdraw|^dr\.?$';
  static const _credit = r'credit|deposit|^cr\.?$';

  /// What is filled in below each other, without the name of the column.
  List<String> _column(int index) => [
    for (final row in _hasHeader ? _rows.skip(1) : _rows)
      if (index < row.cells.length && row.cells[index].trim().isNotEmpty)
        row.cells[index],
  ];

  bool _isNamed(int index, String pattern) =>
      _hasHeader &&
      (_rows.first.cells.elementAtOrNull(index) ?? '')
          .trim()
          .toLowerCase()
          .contains(RegExp(pattern));

  /// How the chosen amounts are written, and which of them were spent.
  void _guessAmounts() {
    _spent = SpentSign.negative;
    _decimal = '.';
    _direction = null;
    if (_amount case final amount?) {
      final amounts = _column(amount);
      _direction = _directionOf(amount);
      _decimal = guessDecimal(
        amounts,
        exponent: ref.read(moneyFormatProvider).exponent,
      );
      final isDebit = _isNamed(amount, _debit);
      final isCredit = _isNamed(amount, _credit);
      final negative = amounts.where(isNegativeAmount).length;
      _spent = _direction != null
          ? SpentSign.column
          : amounts.any(hasBankMark)
          ? SpentSign.positive
          // Whoever chooses the deposits does not want them as spending.
          : isCredit && !isDebit
          ? SpentSign.negative
          : negative == 0
          ? SpentSign.all
          // A few with a minus among what was spent came back.
          : isDebit && !isCredit && negative * 2 < amounts.length
          ? SpentSign.positive
          : SpentSign.negative;
    }
  }

  /// The nearest column with DR and CR in it. A balance can have one as well,
  /// and a column for what was spent needs none.
  int? _directionOf(int amount) {
    if (_isNamed(amount, '$_debit|$_credit')) return null;
    int? nearest;
    for (var i = 0; i < _width; i++) {
      final distance = (i - amount).abs();
      if (i == amount ||
          !_hasHeader && distance > 1 ||
          i > 0 && _isNamed(i - 1, r'\bbal') ||
          !isDirectionColumn(_column(i))) {
        continue;
      }
      // Mostly it stands behind the amount.
      if (nearest == null || distance <= (nearest - amount).abs()) nearest = i;
    }
    return nearest;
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
      _decimal, _direction,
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
        direction: _direction,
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
        // The file can come from a phone in another language. The names that are
        // shown here come last, so that they count.
        for (final texts in [
          for (final locale in Texts.supportedLocales) lookupTexts(locale),
          texts,
        ])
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
    final plan = _rows.isEmpty || _isOwn ? null : _plan;
    return PopScope(
      canPop: !_isBusy,
      child: HeroPage(
        title: texts.csvImport,
        note: _rows.isEmpty ? null : _name,
        actions: [if (_isBusy) const WorkingSign()],
        controller: _scroll,
        space: 24,
        hero: plan != null
            ? Column(
                children: [
                  if (_problem case final problem?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
                      child: CentredProblem(problem),
                    ),
                  _Counts(plan),
                ],
              )
            : PageStart(
                picture: BackupPath(
                  from: AppIcon.table,
                  to: AppIcon.phone,
                  isLocked: false,
                  state: _isBusy ? PathState.moving : PathState.off,
                ),
                // Beside the button while there is only that.
                problem: _rows.isEmpty ? null : _problem,
                text: _rows.isEmpty
                    ? texts.importPickBody
                    : _isOwn
                    ? texts.importOwn
                    : texts.importNeeds,
              ),
        footer: _rows.isEmpty || (plan == null && !_isOwn)
            ? null
            : plan == null
            ? MainButton(
                texts.importNow,
                height: 56,
                onPressed: _isBusy ? null : _importOwn,
              )
            : MainButton(
                texts.importButton(plan.entries.length),
                height: 56,
                onPressed: _isBusy || plan.entries.isEmpty
                    ? null
                    : () => _import(plan),
              ),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_rows.isEmpty) ...[
                  const SizedBox(height: 18),
                  Steps(
                    titles: [
                      texts.importStepFile,
                      texts.importStepColumns,
                      texts.importStepCheck,
                    ],
                    current: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_problem case final problem?) ProblemText(problem),
                        MainButton(
                          texts.restorePick,
                          onPressed: _isBusy ? null : _pick,
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  if (!_isOwn) ...[
                    if (plan != null) ..._preview(plan),
                    ..._columns(),
                  ],
                  const SizedBox(height: 8),
                  Center(
                    child: LinkButton(
                      texts.restorePickOther,
                      onPressed: _isBusy ? null : _pick,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// What the file turns into, before anything is saved.
  List<Widget> _preview(ImportPlan plan) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    return [
      if (plan.entries.isNotEmpty)
        ExplainedSection(
          title: texts.importFirst,
          child: GroupedList(
            children: [
              for (final entry in plan.entries.take(3))
                ListRow(
                  leading: IconTile(
                    entry.isIncome ? AppIcon.incoming : AppIcon.receipt,
                    tint: entry.isIncome ? MoneyTint.saving : MoneyTint.neutral,
                  ),
                  title: entry.note.isNotEmpty
                      ? entry.note
                      : entry.category.isNotEmpty
                      ? entry.category
                      : fullDate(context, entry.day),
                  details: entry.note.isEmpty && entry.category.isEmpty
                      ? null
                      : [
                          fullDate(context, entry.day),
                          if (entry.note.isNotEmpty &&
                              entry.category.isNotEmpty)
                            entry.category,
                        ].join(', '),
                  amount: '${entry.isIncome ? '+' : ''}${format(entry.amount)}',
                ),
            ],
          ),
        ),
      if (plan.rejected.isNotEmpty) ...[
        SizedBox(height: plan.entries.isEmpty ? 18 : 10),
        GroupedList(children: [_rejected(plan)]),
      ],
    ];
  }

  Widget _rejected(ImportPlan plan) {
    final texts = Texts.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 9, 17, 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const IconTile(AppIcon.eyeOff),
          const SizedBox(width: 12),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 38),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  for (final line in [
                    for (final (:line, :reason) in plan.rejected.take(5))
                      switch (reason) {
                        RejectReason.date => texts.importBadDate(line),
                        RejectReason.amount => texts.importBadAmount(line),
                        RejectReason.noAmount => texts.importNoAmount(line),
                      },
                    if (plan.rejected.length > 5)
                      texts.importMoreRejected(plan.rejected.length - 5),
                  ])
                    Text(line, style: TextStyles.of(context).bodySoft),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The first thing that stands in a column, which often says more than its
  /// name. Not while amounts are hidden.
  String? _sample(int column) {
    if (ref.read(moneyFormatProvider).isHidden) return null;
    for (final row in _rows.skip(_hasHeader ? 1 : 0)) {
      final cell = row.cells.elementAtOrNull(column)?.trim() ?? '';
      if (cell.isNotEmpty) return _short(cell);
    }
    return null;
  }

  /// A file can have anything in it, also a whole letter in one cell.
  static String _short(String text) =>
      text.characters.length <= 40 ? text : '${text.characters.take(39)}\u2026';

  List<Widget> _columns() {
    final texts = Texts.of(context);
    final first = _rows.first.cells;

    Widget choice<T>(
      AppIcon icon,
      String title,
      T chosen,
      List<Choice<T>> choices,
      ValueChanged<T> onChosen,
    ) => SettingRow(
      icon: icon,
      title: title,
      value: choices.firstWhere((c) => c.value == chosen).name,
      onTap: _isBusy
          ? null
          : () async {
              final answer = await chooseOne(
                context,
                title: title,
                choices: choices,
                chosen: chosen,
              );
              if (answer != null && mounted) {
                setState(() => onChosen(answer.$1));
              }
            },
    );
    Choice<T> named<T>(T value, String name) =>
        (value: value, name: name, details: null);

    String nameOf(int column) {
      final name = first.elementAtOrNull(column)?.trim() ?? '';
      return _hasHeader && name.isNotEmpty
          ? _short(name)
          : texts.importColumn(column + 1);
    }

    final columns = <Choice<int?>>[
      named(null, texts.importNone),
      for (var i = 0; i < _width; i++)
        (value: i, name: nameOf(i), details: _sample(i)),
    ];

    return [
      ExplainedSection(
        title: texts.importColumns,
        child: GroupedList(
          lineStart: GroupedList.settingLine,
          children: [
            choice(
              AppIcon.calendar,
              texts.importDate,
              _date,
              columns,
              (v) => _date = v,
            ),
            choice(AppIcon.cash, texts.amount, _amount, columns, (v) {
              _amount = v;
              _guessAmounts();
            }),
            choice(
              AppIcon.pencil,
              texts.note,
              _note,
              columns,
              (v) => _note = v,
            ),
            choice(
              AppIcon.grid,
              texts.category,
              _category,
              columns,
              (v) => _category = v,
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      GroupedList(
        lineStart: GroupedList.settingLine,
        children: [
          choice(AppIcon.calendar, texts.importOrder, _order, [
            named(DateOrder.dayFirst, texts.importDayFirst),
            named(DateOrder.monthFirst, texts.importMonthFirst),
            named(DateOrder.yearFirst, texts.importYearFirst),
          ], (v) => _order = v),
          choice(AppIcon.receipt, texts.importSpent, _spent, [
            named(SpentSign.negative, texts.importNegative),
            named(SpentSign.positive, texts.importPositive),
            named(SpentSign.all, texts.importAll),
            if (_direction case final direction?)
              named(
                SpentSign.column,
                [
                  nameOf(direction),
                  // As this file writes it, such as `Type: DEBIT`.
                  ?_column(direction)
                      .where((cell) => readDirection(cell) == false)
                      .firstOrNull
                      ?.trim(),
                ].join(': '),
              ),
          ], (v) => _spent = v),
          choice(AppIcon.cash, texts.importDecimal, _decimal, [
            named('.', '1,234.56'),
            named(',', '1.234,56'),
          ], (v) => _decimal = v),
          SwitchRow(
            icon: AppIcon.table,
            title: texts.importHeader,
            isOn: _hasHeader,
            onChanged: _isBusy
                ? null
                : (value) => setState(() => _hasHeader = value),
          ),
        ],
      ),
    ];
  }
}

/// How much of the file can be used. It changes with the choices below it.
class _Counts extends StatelessWidget {
  const _Counts(this.plan);

  final ImportPlan plan;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final isLarge = hasLargeText(context);
    final parts = [
      for (final (count, name) in [
        (plan.entries.length, texts.importNew),
        (plan.duplicates.length, texts.importHere),
        (plan.rejected.length, texts.importBad),
      ])
        SurfaceCard(
          margin: EdgeInsets.zero,
          radius: Radii.tile,
          padding: const EdgeInsetsDirectional.fromSTEB(13, 11, 6, 11),
          child: isLarge
              ? Row(
                  spacing: 12,
                  children: [
                    Text('$count', style: styles.rateMoney),
                    Expanded(child: Text(name, style: styles.rowDetail)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final text in [
                      Text('$count', style: styles.rateMoney),
                      Text(name, style: styles.rowDetail),
                    ])
                      FittedBox(fit: BoxFit.scaleDown, child: text),
                  ],
                ),
        ),
    ];
    return Semantics(
      liveRegion: true,
      label: texts.importCounts(
        plan.entries.length,
        plan.duplicates.length,
        plan.rejected.length,
      ),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: isLarge
            ? Column(spacing: 8, children: parts)
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 9,
                  children: [for (final part in parts) Expanded(child: part)],
                ),
              ),
      ),
    );
  }
}
