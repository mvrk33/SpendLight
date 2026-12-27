/// Plans the import of a file from another app, without saving anything.
library;

import 'calendar.dart';
import 'csv_codec.dart';
import 'money.dart';

enum DateOrder { yearFirst, dayFirst, monthFirst }

/// Which amounts are money spent.
enum SpentSign {
  /// Everything in the file is spending, whatever its sign.
  all,
  negative,
  positive,
}

final class ImportColumns {
  const ImportColumns({
    required this.date,
    required this.amount,
    required this.order,
    required this.spent,
    this.note,
    this.category,
    this.decimal = '.',
  });

  final int date;
  final int amount;
  final int? note;
  final int? category;
  final DateOrder order;
  final SpentSign spent;

  /// `.` or `,`.
  final String decimal;
}

final class ImportEntry {
  const ImportEntry({
    required this.day,
    required this.amount,
    required this.isIncome,
    required this.note,
    required this.category,
  });

  final Day day;
  final int amount;
  final bool isIncome;
  final String note;

  /// As written in the file. Empty when there is none.
  final String category;

  /// Two entries with the same key are most likely the same one.
  String get key => entryKey(day, amount, isIncome: isIncome, note: note);
}

String entryKey(
  Day day,
  int amount, {
  required bool isIncome,
  required String note,
}) => '$day|$amount|$isIncome|${note.trim().toLowerCase()}';

enum RejectReason { date, amount }

final class ImportPlan {
  const ImportPlan({
    required this.entries,
    required this.duplicates,
    required this.rejected,
  });

  /// [existing] counts the entries that are already saved, by [entryKey].
  factory ImportPlan.of(
    List<CsvRow> rows,
    ImportColumns columns, {
    required int exponent,
    Map<String, int> existing = const {},
  }) {
    final entries = <ImportEntry>[];
    final duplicates = <ImportEntry>[];
    final rejected = <({int line, RejectReason reason})>[];
    final left = {...existing};

    String cell(CsvRow row, int? column) =>
        column == null || column >= row.cells.length
        ? ''
        : row.cells[column].trim();

    for (final row in rows) {
      final day = readDate(cell(row, columns.date), columns.order);
      if (day == null) {
        rejected.add((line: row.line, reason: RejectReason.date));
        continue;
      }
      final amount = _amount(cell(row, columns.amount), columns, exponent);
      if (amount == null || amount == 0) {
        rejected.add((line: row.line, reason: RejectReason.amount));
        continue;
      }
      final note = cell(row, columns.note);
      final entry = ImportEntry(
        day: day,
        amount: amount.abs(),
        isIncome: switch (columns.spent) {
          SpentSign.all => false,
          SpentSign.negative => amount > 0,
          SpentSign.positive => amount < 0,
        },
        note: note.length > 200 ? note.substring(0, 200) : note,
        category: cell(row, columns.category),
      );
      // Two coffees on one day are two entries. Only as many are taken for
      // duplicates as are already there.
      final seen = left[entry.key] ?? 0;
      if (seen > 0) {
        left[entry.key] = seen - 1;
        duplicates.add(entry);
      } else {
        entries.add(entry);
      }
    }
    return ImportPlan(
      entries: entries,
      duplicates: duplicates,
      rejected: rejected,
    );
  }

  final List<ImportEntry> entries;
  final List<ImportEntry> duplicates;
  final List<({int line, RejectReason reason})> rejected;
}

/// Currency signs and codes around an amount are ignored. `(5.00)` is negative.
int? _amount(String text, ImportColumns columns, int exponent) {
  var clean = text.replaceAll(RegExp(r'[^0-9.,()\-\u2212]'), '');
  if (clean.startsWith('(') && clean.endsWith(')')) {
    clean = '-${clean.substring(1, clean.length - 1)}';
  }
  if (clean.endsWith('-')) clean = '-${clean.substring(0, clean.length - 1)}';
  // More decimals than the currency has are fine when they are zeros.
  final extra = RegExp(
    '^(.*${RegExp.escape(columns.decimal)}\\d{$exponent})0+\$',
  ).firstMatch(clean);
  if (extra != null) clean = extra.group(1)!;
  if (clean.endsWith(columns.decimal)) {
    clean = clean.substring(0, clean.length - 1);
  }
  return parseMinor(
    clean,
    exponent: exponent,
    decimalSeparator: columns.decimal,
    groupSeparator: columns.decimal == '.' ? ',' : '.',
  );
}

const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];

/// Reads `2027-04-12`, `12/04/27`, `12 Apr 2027` and the like. A time after the
/// date is ignored.
Day? readDate(String text, DateOrder order) {
  final parts = RegExp(
    r'^(\d{1,4}|[A-Za-z]{3,9})[\s./,-]+(\d{1,2}|[A-Za-z]{3,9})[\s./,-]+(\d{1,4})(?:\D.*)?$',
  ).firstMatch(text.trim());
  if (parts == null) return null;
  final cells = [parts.group(1)!, parts.group(2)!, parts.group(3)!];
  final named = cells.indexWhere((c) => c.contains(RegExp('[A-Za-z]')));

  int year;
  int month;
  int day;
  if (named >= 0) {
    month = _months.indexOf(cells[named].substring(0, 3).toLowerCase()) + 1;
    final others = [
      for (var i = 0; i < 3; i++)
        if (i != named) int.parse(cells[i]),
    ];
    final yearIsFirst = cells.first.length == 4;
    year = yearIsFirst ? others[0] : others[1];
    day = yearIsFirst ? others[1] : others[0];
  } else {
    final [a, b, c] = cells.map(int.parse).toList();
    // Four digits can only be the year, whatever was chosen.
    (year, month, day) = cells.first.length == 4
        ? (a, b, c)
        : switch (order) {
            DateOrder.yearFirst => (a, b, c),
            DateOrder.dayFirst => (c, b, a),
            DateOrder.monthFirst => (c, a, b),
          };
  }
  if (year < 100) year += 2000;
  if (year < 1900 || year > 2200) return null;
  return Day.tryParse(
    '${year.toString().padLeft(4, '0')}-'
    '${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}',
  );
}

/// The order that reads every date in a column, most common first. Null when
/// none does.
DateOrder? guessDateOrder(Iterable<String> dates) {
  for (final order in [
    DateOrder.yearFirst,
    DateOrder.dayFirst,
    DateOrder.monthFirst,
  ]) {
    if (dates.isNotEmpty && dates.every((d) => readDate(d, order) != null)) {
      return order;
    }
  }
  return null;
}
