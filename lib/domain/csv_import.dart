/// Plans the import of a file from another app, without saving anything.
library;

import 'calendar.dart';
import 'csv_codec.dart';
import 'indian_letters.dart';
import 'money.dart';

enum DateOrder { yearFirst, dayFirst, monthFirst }

/// Which amounts are money spent.
enum SpentSign {
  /// Everything in the file is spending, whatever its sign.
  all,
  negative,
  positive,

  /// Another column says so, with words such as `DR` and `CR`.
  column,
}

final class ImportColumns {
  const ImportColumns({
    required this.date,
    required this.amount,
    required this.order,
    required this.spent,
    this.note,
    this.category,
    this.direction,
    this.decimal = '.',
  }) : assert(spent != SpentSign.column || direction != null);

  final int date;
  final int amount;
  final int? note;
  final int? category;

  /// Holds what [readDirection] reads, for [SpentSign.column].
  final int? direction;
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

enum RejectReason {
  date,
  amount,

  /// Empty or zero, as beside a deposit in a column for withdrawals.
  noAmount,
}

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
    final marks = {
      for (final row in rows)
        if (columns.direction case final direction?
            when direction < row.cells.length)
          ?readDirection(row.cells[direction]),
    };
    // Statements of cards often mark only what was paid in.
    final isBlankSpent = marks.length == 1 && marks.single;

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
      final text = cell(row, columns.amount);
      final amount = _amount(text, columns, exponent);
      if (text.isEmpty || amount == 0) {
        rejected.add((line: row.line, reason: RejectReason.noAmount));
        continue;
      }
      final isIncome = amount == null
          ? null
          : switch (columns.spent) {
              SpentSign.all => false,
              SpentSign.negative => amount > 0,
              SpentSign.positive => amount < 0,
              SpentSign.column => _isIncome(
                switch (cell(row, columns.direction)) {
                  '' when isBlankSpent => 'DR',
                  final direction => direction,
                },
                text,
                amount,
              ),
            };
      if (amount == null || isIncome == null) {
        rejected.add((line: row.line, reason: RejectReason.amount));
        continue;
      }
      final note = cell(row, columns.note);
      final entry = ImportEntry(
        day: day,
        amount: amount.abs(),
        isIncome: isIncome,
        // Never through the middle of an emoji.
        note: note.length > 200
            ? note
                  .substring(0, 200)
                  .replaceFirst(RegExp(r'[\uD800-\uDBFF]$'), '')
            : note,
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

final _direction = RegExp(
  r'^(?:(cr?|credit(?:ed)?|deposit(?:ed)?|received|income)|'
  r'dr?|debit(?:ed)?|withdrawal|withdrawn|sent|expense)\.?$',
  caseSensitive: false,
);

/// Whether a cell such as `CR` or `Debit` means money that came in. Null for
/// anything else.
bool? readDirection(String text) =>
    switch (_direction.firstMatch(text.trim())) {
      final match? => match[1] != null,
      null => null,
    };

/// Whether most of the filled [cells] of a column are ones [readDirection]
/// reads. A footer, or the names once more on the next page, does not change
/// what the others say.
bool isDirectionColumn(List<String> cells) =>
    cells.where((cell) => readDirection(cell) != null).length * 2 >
    cells.length;

/// Without the brackets of `250.00(Dr)`, which are no minus.
String _plainMark(String text) => text.replaceAllMapped(
  RegExp(r'\(\s*(cr|dr|credit|debit)\.?\s*\)', caseSensitive: false),
  (match) => ' ${match[1]} ',
);

final _bankMark = RegExp(
  r'^(cr|dr|credit|debit)(?![a-z])|(?<![a-z])(cr|dr|credit|debit)\.?$',
  caseSensitive: false,
);

/// The `Cr` or `Dr` beside an amount, read like [readDirection].
bool? _markOf(String text) {
  text = _plainMark(plainDigits(text)).trim();
  final match = _bankMark.firstMatch(text);
  return match == null || !text.contains(RegExp(r'\d'))
      ? null
      : readDirection(match[1] ?? match[2]!);
}

/// Whether a statement marks money in and out with `Cr` and `Dr`.
bool hasBankMark(String text) => _markOf(text) != null;

/// What the column for it says. Null when it says nothing, or something else
/// than the amount itself.
bool? _isIncome(String direction, String text, int amount) {
  final isCredit = readDirection(direction);
  final mark = _markOf(text);
  final isUnclear = mark == null
      ? (isCredit ?? false) && amount < 0
      : mark != isCredit;
  return isUnclear ? null : isCredit;
}

/// Without currency signs, codes, `Rs.` and the Indian `/-`.
String _bare(String text) => _plainMark(text)
    .replaceFirst(RegExp(r'/-\s*$'), '')
    .replaceAll(RegExp('[A-Za-z\u0900-\u0963]+\\.?'), '')
    .replaceAll(
      RegExp(
        r'[^0-9.,()\-\u2212/:\s'
        "'"
        r']',
      ),
      '',
    )
    .trim();

/// Not for a `-` alone, which many banks write for nothing.
bool isNegativeAmount(String text) {
  final bare = _bare(plainDigits(text));
  return bare.contains(RegExp(r'\d')) &&
      bare.contains(RegExp(r'^[-(\u2212]|-$'));
}

final _wordBetweenDigits = RegExp('\\d[^\\d]*[A-Za-z\u0900-\u0963][^\\d]*\\d');

/// Negative for `-5`, `5-`, `(5)` and `5 Cr`, but not for `-5 Dr`, which is
/// spent as well. Null when it is not clearly an amount: a date or an account
/// number must never pass for money.
int? _amount(String text, ImportColumns columns, int exponent) {
  text = plainDigits(text);
  // Letters between digits, as in `12 Apr 2027`.
  if (_wordBetweenDigits.hasMatch(text)) return null;
  var clean = _bare(text);
  final shape = RegExp(
    r"^([-\u2212(]?)\s*(\d{1,3}(?:[ '\u00A0\u202F]\d{3})+(?:[.,]\d+)?|[\d.,]+)\s*([-)]?)$",
  ).firstMatch(clean);
  if (shape == null) return null;
  final hasMinus = shape.group(1)!.isNotEmpty || shape.group(3)!.isNotEmpty;
  final isCredit = _markOf(text);
  // Taken back or paid in? Only the bank knows.
  if (hasMinus && (isCredit ?? false)) return null;
  final isNegative = isCredit ?? hasMinus;
  clean = shape.group(2)!.replaceAll(RegExp(r"[^\d.,]"), '');

  // More decimals than the currency has are fine when they are zeros. Exactly
  // three are more likely thousands, so those are not guessed at.
  final decimals = RegExp('${RegExp.escape(columns.decimal)}(\\d*)\$')
      .firstMatch(clean)
      ?.group(1);
  if (decimals != null &&
      decimals.length > exponent &&
      (decimals.length != 3 || exponent == 3) &&
      RegExp(r'^0*$').hasMatch(decimals.substring(exponent))) {
    clean = clean.substring(0, clean.length - decimals.length + exponent);
    if (exponent == 0) clean = clean.substring(0, clean.length - 1);
  }
  final amount = parseMinor(
    clean,
    exponent: exponent,
    decimalSeparator: columns.decimal,
    groupSeparator: columns.decimal == '.' ? ',' : '.',
  );
  return amount == null || !isNegative ? amount : -amount;
}

/// The decimal sign that [amounts] use.
String guessDecimal(Iterable<String> amounts, {required int exponent}) {
  final bare = [for (final a in amounts) _bare(a)];
  bool any(String pattern) => bare.any((a) => a.contains(RegExp(pattern)));
  if (any(r',\d{1,2}\D*$')) return ',';
  // `15.000` without a single `15.50` is fifteen thousand, unless the currency
  // really has three decimals.
  return exponent != 3 && any(r'\.\d{3}\D*$') && !any(r'\.\d{1,2}\D*$')
      ? ','
      : '.';
}

const _months = [
  'jan', 'feb', 'mar', 'apr', 'may', 'jun', //
  'jul', 'aug', 'sep', 'oct', 'nov', 'dec',
];

/// The same in Hindi, from the letters that no other month begins with.
const _hindiMonths = [
  'जन', 'फर', 'मार्', 'अप्', 'मई', 'जून', //
  'जुल', 'अग', 'सित', 'अक्', 'नव', 'दिस',
];

String _englishMonth(String word) {
  final month = _hindiMonths.indexWhere(plainLetters(word).startsWith);
  return month < 0 ? word : _months[month];
}

/// Reads `2027-04-12`, `12/04/27`, `12 Apr 2027`, `12 अप्रैल 2027` and the like.
/// A time after the date is ignored.
Day? readDate(String text, DateOrder order) {
  text = plainDigits(text).replaceAllMapped(
    RegExp('[\u0900-\u0963\u0970]+'),
    (match) => _englishMonth(match[0]!),
  );
  final parts = RegExp(
    r'^(\d{1,4}|[A-Za-z]{3,9})[\s./,-]+(\d{1,2}|[A-Za-z]{3,9})[\s./,-]+(\d{4}|\d{1,2}(?!:))(?:\D.*)?$',
    dotAll: true,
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
        if (i != named) int.tryParse(cells[i]),
    ];
    if (others.contains(null)) return null;
    final yearIsFirst = named != 0 && cells.first.length == 4;
    year = (yearIsFirst ? others[0] : others[1])!;
    day = (yearIsFirst ? others[1] : others[0])!;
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

/// The order that reads the most dates of a column. Null when none reads any.
///
/// `01/04/26` reads in every order, so a year in front is only assumed when it
/// has four digits, or when nothing else fits better.
DateOrder? guessDateOrder(Iterable<String> dates) {
  final filled = [
    for (final d in dates)
      if (d.trim().isNotEmpty) d.trim(),
  ];
  final startWithYear = filled.where((d) => d.startsWith(RegExp(r'\d{4}\D')));
  if (startWithYear.length * 2 > filled.length) return DateOrder.yearFirst;

  DateOrder? best;
  var most = 0;
  for (final order in [
    DateOrder.dayFirst,
    DateOrder.monthFirst,
    DateOrder.yearFirst,
  ]) {
    final count = filled.where((d) => readDate(d, order) != null).length;
    if (count > most) {
      most = count;
      best = order;
    }
  }
  return best;
}

/// Reads a file whose columns are not known. Lines above the names of the
/// columns, such as the name of the account, are left out.
List<CsvRow> readTable(String text) {
  final rows = readCsv(text);
  if (_dataRow(rows) == null) {
    // A line above the table can have other separators in it.
    for (final separator in separators) {
      final others = readCsv(text, separator: separator);
      if (_dataRow(others) != null) return _withoutStart(others);
    }
  }
  return _withoutStart(rows);
}

/// The first row with a date and an amount, near the start.
int? _dataRow(List<CsvRow> rows) {
  final index = rows
      .take(100)
      .toList()
      .indexWhere((row) => row.cells.any(_isDate) && row.cells.any(_isAmount));
  return index < 0 ? null : index;
}

/// Nothing is left out unless the names of the columns are found, nor when it
/// could be a payment.
List<CsvRow> _withoutStart(List<CsvRow> rows) {
  final named = _namesRow(rows);
  if (named != null) return rows.sublist(named);
  final data = _dataRow(rows) ?? 0;
  final names = rows
      .take(data)
      .toList()
      // The nearest: an address above it can have as many cells.
      .lastIndexWhere(
        (row) =>
            _filled(row) >= _filled(rows[data]) &&
            !row.cells.any((c) => _isDate(c) || _isAmount(c)),
      );
  final mayBePayment = rows
      .take(names < 0 ? 0 : names)
      .any(
        (row) =>
            _filled(row) >= _filled(rows[data]) && row.cells.any(_isAmount),
      );
  return names < 0 || mayBePayment ? rows : rows.sublist(names);
}

int _filled(CsvRow row) => row.cells.where((c) => c.trim().isNotEmpty).length;

final _dateName = RegExp('date|datum|fecha|तारीख|दिनांक|तिथि');
final _moneyName = RegExp(
  r'amount|debit|credit|withdraw|deposit|balance|betrag|importe|^[dc]r\b|'
  'राशि|रकम|निकासी|जमा',
);

/// The row that names the columns in words that are known. Null without one, or
/// when a payment could stand above it.
int? _namesRow(List<CsvRow> rows) {
  final start = rows.take(100).toList();
  bool isPayment(CsvRow row) =>
      row.cells.any(_isDate) && row.cells.any(_isAmount);
  bool isNames(CsvRow row) {
    if (row.cells.any((c) => _isDate(c) || _isAmount(c))) return false;
    final names = [
      for (final cell in row.cells) plainLetters(cell.trim().toLowerCase()),
    ];
    final date = names.indexWhere(_dateName.hasMatch);
    return date >= 0 &&
        names.indexed.any((n) => n.$1 != date && _moneyName.hasMatch(n.$2));
  }

  final first = start.indexWhere(isNames);
  if (first < 0) return null;
  final data = start.indexWhere(isPayment, first);
  if (data < 0) return null;
  final names = start.lastIndexWhere(isNames, data);
  final isBelowPayment = start
      .take(names)
      .any((row) => isPayment(row) && _filled(row) >= _filled(start[data]));
  return isBelowPayment ? null : names;
}

bool _isDate(String text) => guessDateOrder([text]) != null;

bool _isAmount(String text) =>
    !_isDate(text) &&
    !_wordBetweenDigits.hasMatch(plainDigits(text)) &&
    RegExp(r"^[-\u2212(]?\s*\d[\d.,'\s]*[-)]?$")
        .hasMatch(_bare(plainDigits(text)));

/// Reads UTF-16, which Excel calls Unicode text. Null for a file without its
/// mark.
String? decodeUtf16(List<int> bytes) {
  if (bytes.length < 2) return null;
  final int high;
  switch ((bytes[0], bytes[1])) {
    case (0xFF, 0xFE):
      high = 1;
    case (0xFE, 0xFF):
      high = 0;
    default:
      return null;
  }
  return String.fromCharCodes([
    for (var i = 2; i + 1 < bytes.length; i += 2)
      bytes[i + high] << 8 | bytes[i + 1 - high],
  ]);
}

/// Reads text from old Windows programs. The bytes between 0x80 and 0x9F are
/// where it differs from Latin-1.
String decodeWindows(List<int> bytes) => String.fromCharCodes([
  for (final byte in bytes)
    byte >= 0x80 && byte <= 0x9F ? _windows[byte - 0x80] : byte,
]);

const _windows = [
  0x20AC, 0x81, 0x201A, 0x0192, 0x201E, 0x2026, 0x2020, 0x2021, //
  0x02C6, 0x2030, 0x0160, 0x2039, 0x0152, 0x8D, 0x017D, 0x8F,
  0x90, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
  0x02DC, 0x2122, 0x0161, 0x203A, 0x0153, 0x9D, 0x017E, 0x0178,
];
