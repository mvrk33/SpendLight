import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Reads a PDF the way a reader does: from its end, through the table that says
/// where each object begins. Throws when anything is not where it should be.
final class ReadPdf {
  ReadPdf(this.bytes) {
    if (!_text.startsWith('%PDF-1.')) throw const FormatException('No PDF');
    if (!_text.endsWith('%%EOF\n')) throw const FormatException('Cut off');
    final table = int.parse(
      RegExp(r'startxref\n(\d+)\n%%EOF\n$').firstMatch(_text)!.group(1)!,
    );
    final head = RegExp(r'xref\n0 (\d+)\n').matchAsPrefix(_text, table)!;
    final size = int.parse(head.group(1)!);
    for (var number = 0; number < size; number++) {
      final line = _text.substring(
        head.end + number * 20,
        head.end + number * 20 + 20,
      );
      final entry = RegExp(r'^(\d{10}) (\d{5}) ([nf]) \n$').firstMatch(line)!;
      if (entry.group(3) == 'n') {
        _starts[number] = int.parse(entry.group(1)!);
      }
    }
    trailer = _text.substring(head.end + size * 20);
    if (!trailer.startsWith('trailer\n<< /Size $size ')) {
      throw const FormatException('The trailer is not after the table');
    }
  }

  final Uint8List bytes;

  /// One character for each byte.
  late final _text = latin1.decode(bytes);
  final _starts = <int, int>{};
  late final String trailer;

  Iterable<int> get numbers => _starts.keys;

  /// What stands in object [number], without its stream.
  String object(int number) {
    final start = _starts[number]!;
    final head = '$number 0 obj\n';
    if (!_text.startsWith(head, start)) {
      throw FormatException('Object $number is not at $start');
    }
    final from = start + head.length;
    final end = _text.indexOf('\nendobj\n', from);
    final stream = _text.indexOf('\nstream\n', from);
    return _text.substring(from, stream >= 0 && stream < end ? stream : end);
  }

  /// The number that [key] of [object] points to.
  int reference(String object, String key) =>
      int.parse(RegExp('/$key (\\d+) 0 R').firstMatch(object)!.group(1)!);

  Uint8List stream(int number) {
    final start = _text.indexOf('\nstream\n', _starts[number]!) + 8;
    final length = int.parse(
      RegExp(r'/Length (\d+)').firstMatch(object(number))!.group(1)!,
    );
    if (!_text.startsWith('\nendstream\nendobj\n', start + length)) {
      throw FormatException('The stream of $number is not $length long');
    }
    return Uint8List.sublistView(bytes, start, start + length);
  }

  String get catalog => object(reference(trailer, 'Root'));

  List<int> get pages {
    final tree = object(reference(catalog, 'Pages'));
    final kids = [
      for (final kid in RegExp(
        r'(\d+) 0 R',
      ).allMatches(RegExp(r'/Kids \[([^\]]*)\]').firstMatch(tree)!.group(1)!))
        int.parse(kid.group(1)!),
    ];
    if (!tree.contains('/Count ${kids.length} ')) {
      throw const FormatException('Another number of pages');
    }
    return kids;
  }

  /// The points of the picture on [page], three bytes each.
  ({int width, int height, Uint8List rgb}) picture(int page) {
    final number = reference(object(page), 'Picture');
    final head = object(number);
    int entry(String key) =>
        int.parse(RegExp('/$key (\\d+)').firstMatch(head)!.group(1)!);
    final (width, height) = (entry('Width'), entry('Height'));
    final rows = zlib.decode(stream(number));
    final line = width * 3;
    if (rows.length != height * (line + 1)) {
      throw const FormatException('Another size');
    }
    final rgb = Uint8List(height * line);
    for (var y = 0; y < height; y++) {
      final from = y * (line + 1);
      if (rows[from] != 2) throw const FormatException('Unknown kind of row');
      for (var x = 0; x < line; x++) {
        rgb[y * line + x] =
            rows[from + 1 + x] + (y == 0 ? 0 : rgb[(y - 1) * line + x]);
      }
    }
    return (width: width, height: height, rgb: rgb);
  }

  /// What a screen reader says for [page].
  String words(int page) => [
    for (final number in numbers)
      if (object(number) case final figure
          when figure.contains('/S /Figure') && reference(figure, 'Pg') == page)
        _decoded(RegExp('/Alt <([0-9A-F]+)>').firstMatch(figure)!.group(1)!),
  ].single;

  String get title => _decoded(
    RegExp('/Title <([0-9A-F]+)>')
        .firstMatch(object(reference(trailer, 'Info')))!
        .group(1)!,
  );

  static String _decoded(String hex) {
    if (!hex.startsWith('FEFF')) throw const FormatException('Not UTF-16');
    return String.fromCharCodes([
      for (var i = 4; i < hex.length; i += 4)
        int.parse(hex.substring(i, i + 4), radix: 16),
    ]);
  }
}
