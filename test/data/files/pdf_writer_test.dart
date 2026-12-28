import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/files/pdf_writer.dart';

import 'read_pdf.dart';

/// Every point another colour.
Uint8List _points(int width, int height, int seed) {
  final random = Random(seed);
  return Uint8List.fromList([
    for (var i = 0; i < width * height; i++) ...[
      for (var part = 0; part < 3; part++) random.nextInt(256),
      255,
    ],
  ]);
}

void main() {
  test('every page comes back as it was drawn', () async {
    final writer = PdfWriter(title: 'Year in review 2027', language: 'en-IN');
    final drawn = [_points(20, 31, 1), _points(7, 3, 2), _points(1, 1, 3)];
    for (final (index, (width, height)) in [(20, 31), (7, 3), (1, 1)].indexed) {
      writer.addPage(
        await PdfPicture.of(drawn[index], width: width, height: height),
        words: 'Page $index',
      );
    }
    final pdf = ReadPdf(writer.finish());
    expect(pdf.pages, hasLength(3));
    for (final (index, page) in pdf.pages.indexed) {
      final (:width, :height, :rgb) = pdf.picture(page);
      expect(width * height * 4, drawn[index].length);
      expect(rgb, [
        for (final (place, value) in drawn[index].indexed)
          if (place % 4 != 3) value,
      ]);
      expect(pdf.words(page), 'Page $index');
      expect(pdf.object(page), contains('/MediaBox [0 0 595.28 841.89]'));
      // Its content draws the picture over the whole page.
      expect(
        String.fromCharCodes(
          pdf.stream(pdf.reference(pdf.object(page), 'Contents')),
        ),
        contains('q 595.28 0 0 841.89 0 0 cm /Picture Do Q'),
      );
    }
    // Every object can be found, and every stream is as long as it says.
    for (final number in pdf.numbers) {
      if (pdf.object(number).contains('/Length')) pdf.stream(number);
    }
  });

  test('says its title, its language and its words in any script', () async {
    const title = 'साल का हिसाब (2027) \\ >>';
    const words = 'किराया, ₹18,000\nendobj 😀';
    final writer = PdfWriter(title: title, language: 'hi-IN')
      ..addPage(
        await PdfPicture.of(_points(2, 2, 4), width: 2, height: 2),
        words: words,
      );
    final pdf = ReadPdf(writer.finish());
    expect(pdf.title, title);
    expect(pdf.words(pdf.pages.single), words);
    expect(pdf.catalog, contains('/Lang (hi-IN)'));
    expect(pdf.catalog, contains('/MarkInfo << /Marked true >>'));
    expect(pdf.catalog, contains('/DisplayDocTitle true'));
    // From the tree of what is said to the page and back.
    final tree = pdf.object(pdf.reference(pdf.catalog, 'StructTreeRoot'));
    expect(tree, contains('/ParentTreeNextKey 1'));
    expect(pdf.object(pdf.pages.single), contains('/StructParents 0'));
  });

  test('what can be seen through lies on white', () async {
    final writer = PdfWriter(title: 'Edge', language: 'en')
      ..addPage(
        await PdfPicture.of(
          Uint8List.fromList([10, 20, 30, 255, 0, 0, 0, 0, 40, 0, 64, 128]),
          width: 1,
          height: 3,
        ),
        words: '',
      );
    final pdf = ReadPdf(writer.finish());
    expect(pdf.picture(pdf.pages.single).rgb, [
      ...[10, 20, 30],
      ...[255, 255, 255],
      ...[167, 127, 191],
    ]);
  });

  test('an even page takes little room', () async {
    final white = Uint8List(1654 * 2340 * 4)
      ..fillRange(0, 1654 * 2340 * 4, 255);
    final writer = PdfWriter(title: 'White', language: 'en')
      ..addPage(
        await PdfPicture.of(white, width: 1654, height: 2340),
        words: '',
      );
    expect(writer.finish().length, lessThan(30000));
  });

  test('refuses what would make a broken file', () async {
    expect(() => PdfWriter(title: '', language: 'en) /X'), throwsArgumentError);
    expect(PdfWriter(title: '', language: 'en').finish, throwsStateError);
    await expectLater(
      PdfPicture.of(Uint8List(12), width: 2, height: 2),
      throwsArgumentError,
    );
  });
}
