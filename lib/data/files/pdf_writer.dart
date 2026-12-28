import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

/// A picture as it lies in a PDF: three bytes for each point, compressed
/// without any loss.
final class PdfPicture {
  const PdfPicture._(this.width, this.height, this._data);

  /// [rgba] has four bytes for each point, as Flutter gives them. What can be
  /// seen through lies on white paper, such as the last points of a page that
  /// does not end on a whole one.
  /// Compressing takes a while, so it does not hold up the app.
  static Future<PdfPicture> of(
    Uint8List rgba, {
    required int width,
    required int height,
  }) async {
    if (rgba.length != width * height * 4) {
      throw ArgumentError('Not $width by $height points: ${rgba.length} bytes');
    }
    final data = await Isolate.run(() => _compress(rgba, width, height));
    return PdfPicture._(width, height, data);
  }

  final int width;
  final int height;
  final Uint8List _data;

  /// Each row as what differs from the one above, which is mostly nothing. Row
  /// by row, so that the whole picture is not in memory a second time.
  static Uint8List _compress(Uint8List rgba, int width, int height) {
    late final Uint8List data;
    final input = ZLibEncoder().startChunkedConversion(
      ByteConversionSink.withCallback(
        (bytes) => data = Uint8List.fromList(bytes),
      ),
    );
    final line = width * 4;
    // The colours are already as strong as the point is.
    int onWhite(int part) => rgba[part] + 255 - rgba[part | 3];
    for (var y = 0; y < height; y++) {
      final row = Uint8List(1 + width * 3)..[0] = 2;
      var to = 1;
      for (var from = y * line; from < (y + 1) * line; from += 4) {
        for (var part = from; part < from + 3; part++) {
          row[to++] = onWhite(part) - (y == 0 ? 0 : onWhite(part - line));
        }
      }
      input.add(row);
    }
    input.close();
    return data;
  }
}

/// Makes a PDF with a picture on each A4 page.
///
/// Pictures, because the letters of Indian scripts change with their
/// neighbours, and only Flutter knows how. What a page says is kept beside its
/// picture, for screen readers.
class PdfWriter {
  PdfWriter({required String title, required String language}) {
    _bytes.add(ascii.encode('%PDF-1.7\n%'));
    // Tells programs that move files that this one is no text.
    _bytes.add(const [0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);
    if (!RegExp(r'^[A-Za-z0-9-]+$').hasMatch(language)) {
      throw ArgumentError.value(language, 'language');
    }
    _write(_info, '<< /Title ${_text(title)} /Creator (Spendlight) >>');
    _write(
      _catalog,
      '<< /Type /Catalog /Pages $_pages 0 R /Lang ($language) '
      '/MarkInfo << /Marked true >> /StructTreeRoot $_tree 0 R '
      '/ViewerPreferences << /DisplayDocTitle true >> >>',
    );
  }

  /// In points, 72 to an inch.
  static const pageWidth = 595.28;
  static const pageHeight = 841.89;

  // The first objects of the file. Those of the pages follow, four for each.
  static const _catalog = 1;
  static const _info = 2;
  static const _pages = 3;
  static const _tree = 4;
  static const _document = 5;
  static const _firstPage = 6;

  final _bytes = BytesBuilder(copy: false);

  /// Where each object begins, by its number.
  final _starts = <int, int>{};
  var _count = 0;

  int _page(int index) => _firstPage + index * 4;
  int _figure(int index) => _page(index) + 3;

  /// [words] is everything the picture says, in the order it is read.
  void addPage(PdfPicture picture, {required String words}) {
    final index = _count++;
    final page = _page(index);
    _write(
      page,
      '<< /Type /Page /Parent $_pages 0 R '
      '/MediaBox [0 0 $pageWidth $pageHeight] '
      '/Resources << /XObject << /Picture ${page + 1} 0 R >> >> '
      '/Contents ${page + 2} 0 R /StructParents $index /Tabs /S >>',
    );
    _writeStream(
      page + 1,
      '/Type /XObject /Subtype /Image /Width ${picture.width} '
      '/Height ${picture.height} /ColorSpace /DeviceRGB /BitsPerComponent 8 '
      '/Filter /FlateDecode /DecodeParms << /Predictor 15 /Colors 3 '
      '/BitsPerComponent 8 /Columns ${picture.width} >>',
      picture._data,
    );
    _writeStream(
      page + 2,
      '',
      ascii.encode(
        '/Figure << /MCID 0 >> BDC\n'
        'q $pageWidth 0 0 $pageHeight 0 0 cm /Picture Do Q\n'
        'EMC',
      ),
    );
    _write(
      _figure(index),
      '<< /Type /StructElem /S /Figure /P $_document 0 R /Pg $page 0 R /K 0 '
      '/Alt ${_text(words)} /A << /O /Layout /Placement /Block '
      '/BBox [0 0 $pageWidth $pageHeight] >> >>',
    );
  }

  /// The whole file. Nothing can be added after this.
  Uint8List finish() {
    if (_count == 0) throw StateError('A PDF needs a page');
    String all(String Function(int index) of) =>
        [for (var i = 0; i < _count; i++) of(i)].join(' ');
    _write(
      _pages,
      '<< /Type /Pages /Count $_count '
      '/Kids [${all((i) => '${_page(i)} 0 R')}] >>',
    );
    _write(
      _tree,
      '<< /Type /StructTreeRoot /K [$_document 0 R] '
      '/ParentTree << /Nums [${all((i) => '$i [${_figure(i)} 0 R]')}] >> '
      '/ParentTreeNextKey $_count >>',
    );
    _write(
      _document,
      '<< /Type /StructElem /S /Document /P $_tree 0 R '
      '/K [${all((i) => '${_figure(i)} 0 R')}] >>',
    );
    final size = _firstPage + _count * 4;
    final table = _bytes.length;
    // Every line has to be exactly 20 bytes long.
    _add('xref\n0 $size\n0000000000 65535 f \n');
    for (var number = 1; number < size; number++) {
      _add('${'${_starts[number]!}'.padLeft(10, '0')} 00000 n \n');
    }
    _add(
      'trailer\n<< /Size $size /Root $_catalog 0 R /Info $_info 0 R >>\n'
      'startxref\n$table\n%%EOF\n',
    );
    return _bytes.takeBytes();
  }

  void _add(String text) => _bytes.add(ascii.encode(text));

  void _write(int number, String object) {
    _starts[number] = _bytes.length;
    _add('$number 0 obj\n$object\nendobj\n');
  }

  void _writeStream(int number, String entries, Uint8List data) {
    _starts[number] = _bytes.length;
    _add('$number 0 obj\n<< $entries /Length ${data.length} >>\nstream\n');
    _bytes.add(data);
    _add('\nendstream\nendobj\n');
  }

  /// Text in any language, as UTF-16 in hexadecimal, where nothing in it can be
  /// taken for a part of the file.
  static String _text(String text) {
    final hex = StringBuffer('<FEFF');
    for (final unit in text.codeUnits) {
      hex.write(unit.toRadixString(16).padLeft(4, '0').toUpperCase());
    }
    return (hex..write('>')).toString();
  }
}
