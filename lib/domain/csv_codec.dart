/// Reads and writes CSV text. Pure text in, pure text out.
library;

/// Characters that make a spreadsheet run a cell as a formula, including the
/// full-width forms some programs also accept.
const _runs = {
  '=', '+', '-', '@', '\t', '\r', '\n', //
  '\uFF1D', '\uFF0B', '\uFF0D', '\uFF20',
};

/// Makes text safe to open in a spreadsheet. [restoreText] takes it back.
///
/// Some versions of Excel split at every semicolon, so what follows one is
/// protected as well.
String protectText(String text) {
  final inside = text.replaceAllMapped(
    RegExp("([;\t])(['=+\\-@])"),
    (m) => "${m[1]}'${m[2]}",
  );
  return inside.isNotEmpty && (_runs.contains(inside[0]) || inside[0] == "'")
      ? "'$inside"
      : inside;
}

/// Only for files this app wrote. In any other file a leading `'` is just text.
String restoreText(String text) =>
    (text.startsWith("'") ? text.substring(1) : text).replaceAllMapped(
      RegExp("([;\t])'(['=+\\-@])"),
      (m) => '${m[1]}${m[2]}',
    );

String writeCsv(Iterable<List<String>> rows) {
  final out = StringBuffer();
  for (final row in rows) {
    out
      ..write([for (final cell in row) _quote(cell)].join(','))
      ..write('\r\n');
  }
  return out.toString();
}

String _quote(String cell) =>
    cell.contains(RegExp('[",;\r\n\t]')) || cell.startsWith(' ')
    ? '"${cell.replaceAll('"', '""')}"'
    : cell;

/// A row and the line it starts on, counted from 1.
typedef CsvRow = ({int line, List<String> cells});

/// Understands commas, semicolons and tabs, quotes, and line breaks in quotes.
/// Rows without any text are left out. Without a [separator] it is guessed.
List<CsvRow> readCsv(String text, {String? separator}) {
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  separator ??= _separatorOf(text);
  final rows = <CsvRow>[];
  var cells = <String>[];
  final cell = StringBuffer();
  var isQuoted = false;
  var line = 1;
  var startedOn = 1;

  void endCell() {
    cells.add(cell.toString());
    cell.clear();
  }

  void endRow() {
    endCell();
    if (cells.any((c) => c.trim().isNotEmpty)) {
      rows.add((line: startedOn, cells: cells));
    }
    cells = [];
  }

  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (isQuoted) {
      if (char == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          isQuoted = false;
        }
      } else {
        if (char == '\n') line++;
        cell.write(char);
      }
    } else if (char == '"' && const {'', '='}.contains('$cell'.trim())) {
      // Some programs write a space between the separator and the quote, and
      // some banks `="250.00"`, so that Excel leaves it as it is.
      cell.clear();
      isQuoted = true;
    } else if (char == separator) {
      endCell();
    } else if (char == '\n' || char == '\r') {
      if (char == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      endRow();
      line++;
      startedOn = line;
    } else {
      cell.write(char);
    }
  }
  if (cell.isNotEmpty || cells.isNotEmpty) endRow();
  return rows;
}

const separators = [',', ';', '\t'];

/// The one used most in the first line that has any, outside quotes.
String _separatorOf(String text) {
  final counts = {for (final separator in separators) separator: 0};
  var isQuoted = false;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (char == '"') isQuoted = !isQuoted;
    if (isQuoted) continue;
    if ((char == '\n' || char == '\r') && counts.values.any((n) => n > 0)) {
      break;
    }
    if (counts[char] case final count?) counts[char] = count + 1;
  }
  return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}
