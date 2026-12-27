import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/calendar.dart';
import '../../domain/csv_codec.dart';
import '../../domain/csv_import.dart';
import '../../domain/models.dart';
import '../../domain/money.dart';
import '../db/app_database.dart';
import '../db/tables.dart' show nowMillis;
import '../stores/ledger_store.dart';
import '../stores/settings_store.dart';

/// The file uses another currency than this phone.
final class OtherCurrencyException implements Exception {
  const OtherCurrencyException(this.currency);

  final String currency;
}

/// Months in the file start on other days than here, so totals would differ.
final class OtherMonthsException implements Exception {
  const OtherMonthsException();
}

/// The file is not complete or was changed in a way that cannot be read.
final class BadFileException implements Exception {
  const BadFileException(this.line);

  final int line;
}

/// Exports everything that makes up the monthly totals, and imports it again.
class CsvStore {
  const CsvStore(this._db);

  static const _uuid = Uuid();
  static const _header = [
    'spendlight', 'id', 'month', 'date', 'name', 'amount', 'paid', //
    'status', 'category', 'group', 'refers_to', 'details',
  ];

  final AppDatabase _db;

  static bool isOwnFile(List<CsvRow> rows) =>
      rows.isNotEmpty && rows.first.cells.first == _header.first;

  /// [categoryName] gives the name to show for a category.
  Future<String> export({
    required String currency,
    required String Function(CategoryRow category) categoryName,
  }) => _db.transaction(() async {
    final exponent = currencyExponent(currency);
    String amount(int? minor) => minor == null ? '' : _decimal(minor, exponent);
    final calendar = await SettingsStore(_db).calendar();
    final categories = {
      for (final c in await _db.select(_db.categories).get()) c.id: c,
    };

    List<String> row(
      String type, {
      String id = '',
      String month = '',
      String date = '',
      String name = '',
      String amount = '',
      String paid = '',
      String status = '',
      String? categoryId,
      String refersTo = '',
      Map<String, Object?> details = const {},
    }) {
      final category = categories[categoryId];
      final extra = {...details, 'category': ?categoryId}
        ..removeWhere((_, value) => value == null);
      return [
        type,
        id,
        month,
        date,
        protectText(name),
        amount,
        paid,
        status,
        category == null ? '' : protectText(categoryName(category)),
        category == null || unsortedCategories.contains(category.builtIn)
            ? ''
            : category.bucket.name,
        refersTo,
        extra.isEmpty ? '' : jsonEncode(extra),
      ];
    }

    final series = {
      for (final s in await _db.select(_db.fixedSeries).get()) s.id: s,
    };
    Future<List<R>> live<T extends Table, R>(
      TableInfo<T, R> table,
      GeneratedColumn<int> deletedAt,
    ) => (_db.select(table)..where((_) => deletedAt.isNull())).get();

    return writeCsv([
      _header,
      row(
        'file',
        name: currency,
        details: {'version': 1, 'months': calendar.toStored()},
      ),
      for (final m in await live(_db.budgetMonths, _db.budgetMonths.deletedAt))
        row(
          'month',
          id: m.id,
          month: m.id,
          date: '${m.startDay}',
          amount: amount(m.salaryOverride),
          status: m.salaryState.name,
          details: {
            'end': '${m.endDay}',
            'setUp': m.isSetUp,
            'carryIn': m.carryIn,
            'carryDecidedOn': m.carryDecidedOn,
            'receivedAt': m.salaryReceivedAt,
          },
        ),
      for (final r in await live(_db.salaryRates, _db.salaryRates.deletedAt))
        row(
          'salary',
          id: r.fromMonth,
          month: r.fromMonth,
          amount: amount(r.amount),
        ),
      for (final i in await live(_db.fixedItems, _db.fixedItems.deletedAt))
        row(
          'fixed',
          id: i.id,
          month: i.monthId,
          date: i.dueDate == null ? '' : '${i.dueDate}',
          name: i.name,
          amount: amount(i.planned),
          paid: amount(i.actual),
          status: i.status.name,
          categoryId: i.categoryId,
          details: {
            'series': i.seriesId,
            'occurrence': i.occurrence,
            'dueDay': series[i.seriesId]?.dueDay,
            'lastDay': series[i.seriesId]?.lastDay?.toString(),
            'paidAt': i.paidAt,
          },
        ),
      for (final e in await live(_db.entries, _db.entries.deletedAt))
        row(
          switch (e.kind) {
            EntryKind.expense => 'expense',
            EntryKind.moneyBack => 'money_back',
            EntryKind.income => 'income',
          },
          id: e.id,
          month: e.monthId,
          date: '${e.day}',
          name: e.note,
          amount: amount(e.amount),
          categoryId: e.categoryId,
          refersTo: e.refersTo ?? '',
          details: {'savedAt': e.createdAt},
        ),
      for (final c in await live(
        _db.balanceChecks,
        _db.balanceChecks.deletedAt,
      ))
        row(
          'balance_check',
          id: c.id,
          month: c.monthId,
          date: '${c.day}',
          amount: amount(c.inHand),
          details: {'checkedAt': c.checkedAt},
        ),
    ]);
  });

  /// Brings back a file from [export]. What is already here stays as it is, so
  /// importing a file twice adds nothing. All or nothing.
  Future<({int added, int skipped})> importOwn(
    List<CsvRow> rows,
  ) => _db.transaction(() async {
    final settings = SettingsStore(_db);
    var added = 0;
    var skipped = 0;
    var line = rows.first.line;
    try {
      final about = _Row(rows[1].cells);
      final currency = about.name;
      final exponent = currencyExponent(currency);
      final calendar = MonthCalendar.fromStored(about.details['months']);
      if (about.type != 'file' || (about.details['version']! as int) > 1) {
        throw const FormatException();
      }

      if (await LedgerStore(_db).hasAmounts()) {
        final own = await settings.currency();
        if (own != null && own != currency) {
          throw OtherCurrencyException(currency);
        }
        final months = await settings.calendar();
        if (jsonEncode(months.toStored()) != jsonEncode(calendar.toStored())) {
          throw const OtherMonthsException();
        }
      } else {
        await settings.setCurrency(currency);
        await settings.setCalendar(calendar);
      }
      await settings.markSetUp();
      await _db.customStatement('PRAGMA defer_foreign_keys = ON');

      int amount(String text) => text.isEmpty
          ? throw const FormatException()
          : parseMinor(text, exponent: exponent) ??
                (throw const FormatException());
      int? optional(String text) => text.isEmpty ? null : amount(text);

      for (final raw in rows.skip(2)) {
        line = raw.line;
        final row = _Row(raw.cells);
        final isNew = switch (row.type) {
          'month' => await _addNew(
            _db.budgetMonths,
            _db.budgetMonths.id.equals(row.id),
            BudgetMonthsCompanion.insert(
              id: row.id,
              startDay: Day.parse(row.date),
              endDay: Day.parse(row.details['end']! as String),
              salaryOverride: Value(optional(row.amount)),
              salaryState: Value(SalaryState.values.byName(row.status)),
              salaryReceivedAt: Value(row.details['receivedAt'] as int?),
              isSetUp: Value(row.details['setUp'] == true),
              carryIn: Value(row.details['carryIn'] as int? ?? 0),
              carryDecidedOn: Value(row.details['carryDecidedOn'] as int?),
            ),
          ),
          'salary' => await _addNew(
            _db.salaryRates,
            _db.salaryRates.fromMonth.equals(row.id),
            SalaryRatesCompanion.insert(
              fromMonth: row.id,
              amount: amount(row.amount),
            ),
          ),
          'fixed' => await _addFixed(row, amount, optional),
          'expense' || 'money_back' || 'income' => await _addNew(
            _db.entries,
            _db.entries.id.equals(row.id),
            EntriesCompanion.insert(
              id: row.id,
              monthId: row.month,
              kind: switch (row.type) {
                'expense' => EntryKind.expense,
                'income' => EntryKind.income,
                _ => EntryKind.moneyBack,
              },
              amount: amount(row.amount),
              day: Day.parse(row.date),
              categoryId: Value(await _categoryOf(row)),
              note: Value(row.name),
              refersTo: Value(row.refersTo.isEmpty ? null : row.refersTo),
              createdAt: Value(row.details['savedAt'] as int? ?? nowMillis()),
            ),
          ),
          'balance_check' => await _addNew(
            _db.balanceChecks,
            _db.balanceChecks.id.equals(row.id),
            BalanceChecksCompanion.insert(
              id: row.id,
              monthId: row.month,
              day: Day.parse(row.date),
              checkedAt: row.details['checkedAt']! as int,
              inHand: amount(row.amount),
            ),
          ),
          _ => throw const FormatException(),
        };
        isNew ? added++ : skipped++;
      }
      line = 0;
      final broken = await _db.customSelect('PRAGMA foreign_key_check').get();
      if (broken.isNotEmpty) throw const FormatException();
    } on OtherCurrencyException {
      rethrow;
    } on OtherMonthsException {
      rethrow;
    } on Object {
      throw BadFileException(line);
    }
    return (added: added, skipped: skipped);
  });

  Future<bool> _addFixed(
    _Row row,
    int Function(String) amount,
    int? Function(String) optional,
  ) async {
    final seriesId = row.details['series']! as String;
    await _db
        .into(_db.fixedSeries)
        .insert(
          FixedSeriesCompanion.insert(
            id: seriesId,
            dueDay: Value(row.details['dueDay'] as int?),
            lastDay: Value(switch (row.details['lastDay']) {
              final String day => Day.parse(day),
              _ => null,
            }),
          ),
          mode: InsertMode.insertOrIgnore,
        );
    final occurrence = row.details['occurrence']! as int;
    // The same bill in the same month under another ID is still the same bill.
    final same =
        _db.fixedItems.id.equals(row.id) |
        (_db.fixedItems.monthId.equals(row.month) &
            _db.fixedItems.seriesId.equals(seriesId) &
            _db.fixedItems.occurrence.equals(occurrence));
    return _addNew(
      _db.fixedItems,
      same,
      FixedItemsCompanion.insert(
        id: row.id,
        monthId: row.month,
        seriesId: seriesId,
        occurrence: Value(occurrence),
        name: row.name,
        categoryId: await _categoryOf(row) ?? 'builtin-other',
        planned: amount(row.amount),
        actual: Value(optional(row.paid)),
        status: Value(FixedStatus.values.byName(row.status)),
        dueDate: Value(row.date.isEmpty ? null : Day.parse(row.date)),
        paidAt: Value(row.details['paidAt'] as int?),
      ),
    );
  }

  /// Adds a row unless a live one is there. A removed one is replaced.
  Future<bool> _addNew<T extends Table, R>(
    TableInfo<T, R> table,
    Expression<bool> isSame,
    Insertable<R> row,
  ) async {
    final deletedAt = table.columnsByName['deleted_at']!;
    final live = await (_db.select(
      table,
    )..where((_) => isSame & deletedAt.isNull())).get();
    if (live.isNotEmpty) return false;
    await (_db.delete(
      table,
    )..where((_) => isSame & deletedAt.isNotNull())).go();
    await _db.into(table).insert(row);
    return true;
  }

  Future<String?> _categoryOf(_Row row) async {
    final id = row.details['category'] as String?;
    if (id == null) return null;
    final known = await (_db.select(
      _db.categories,
    )..where((c) => c.id.equals(id) & c.deletedAt.isNull())).getSingleOrNull();
    if (known != null) return id;
    final byName =
        await (_db.select(_db.categories)
              ..where((c) => c.name.equals(row.category) & c.deletedAt.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (byName != null) return byName.id;
    await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
    await _db
        .into(_db.categories)
        .insert(
          CategoriesCompanion.insert(
            id: id,
            name: Value(row.category),
            bucket: row.group == 'need' ? Bucket.need : Bucket.want,
            sortOrder: 1000,
          ),
        );
    return id;
  }

  /// How often each entry is already there, to find duplicates.
  Future<Map<String, int>> existingKeys() async {
    final keys = <String, int>{};
    for (final entry in await (_db.select(
      _db.entries,
    )..where((e) => e.deletedAt.isNull())).get()) {
      if (entry.kind == EntryKind.moneyBack) continue;
      final key = entryKey(
        entry.day,
        entry.amount,
        isIncome: entry.kind == EntryKind.income,
        note: entry.note,
      );
      keys[key] = (keys[key] ?? 0) + 1;
    }
    return keys;
  }

  /// Adds entries from another app as one batch, and returns its ID for Undo.
  /// [categoryIds] maps names in the file to categories here.
  Future<String> importEntries(
    List<ImportEntry> entries, {
    required MonthCalendar calendar,
    required Map<String, String> categoryIds,
    required String otherwise,
  }) => _db.transaction(() async {
    final batchId = _uuid.v4();
    final months = {for (final e in entries) calendar.containing(e.day)};
    await _db.batch((batch) {
      for (final month in months) {
        batch.insert(
          _db.budgetMonths,
          BudgetMonthsCompanion.insert(
            id: month.id,
            startDay: month.start,
            endDay: month.end,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
      for (final entry in entries) {
        batch.insert(
          _db.entries,
          EntriesCompanion.insert(
            id: _uuid.v4(),
            monthId: calendar.containing(entry.day).id,
            kind: entry.isIncome ? EntryKind.income : EntryKind.expense,
            amount: entry.amount,
            day: entry.day,
            categoryId: Value(
              entry.isIncome
                  ? null
                  : categoryIds[entry.category.toLowerCase()] ?? otherwise,
            ),
            note: Value(entry.note),
            batchId: Value(batchId),
          ),
        );
      }
    });
    return batchId;
  });

  /// Takes back one import. Entries that got money back since then stay.
  Future<void> undoImport(String batchId) => _db.customUpdate(
    'UPDATE entries SET deleted_at = ?1, updated_at = ?1 '
    'WHERE batch_id = ?2 AND deleted_at IS NULL AND id NOT IN '
    '(SELECT refers_to FROM entries '
    'WHERE refers_to IS NOT NULL AND deleted_at IS NULL)',
    variables: [Variable(nowMillis()), Variable(batchId)],
    updates: {_db.entries},
  );

  static String _decimal(int minor, int exponent) {
    final size = pow10(exponent);
    final sign = minor < 0 ? '-' : '';
    final whole = '$sign${minor.abs() ~/ size}';
    if (exponent == 0) return whole;
    return '$whole.${'${minor.abs() % size}'.padLeft(exponent, '0')}';
  }
}

class _Row {
  _Row(this._cells);

  final List<String> _cells;

  String _at(int index) => index < _cells.length ? _cells[index] : '';

  String get type => _at(0);
  String get id => _at(1);
  String get month => _at(2);
  String get date => _at(3);
  String get name => restoreText(_at(4));
  String get amount => _at(5);
  String get paid => _at(6);
  String get status => _at(7);
  String get category => restoreText(_at(8));
  String get group => _at(9);
  String get refersTo => _at(10);
  late final Map<String, Object?> details = _at(11).isEmpty
      ? const {}
      : jsonDecode(_at(11)) as Map<String, Object?>;
}
