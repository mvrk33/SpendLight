/// Draws the app icon in every size that Android, iOS and the stores want.
///
/// Run with: flutter test tool/make_icons_test.dart
///
/// Change the shape here and in `ic_launcher_foreground.xml`, which Android 8
/// and later draw themselves.
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

const _ink = Color(0xFF12203A);
const _pale = Color(0xFFEEF2F6);
const _lit = Color(0xFFFFB51F);

/// An S made of one even line. The part that is still lit is what is left of the
/// month. Drawn on 108 units, of which a phone shows the middle 72.
void _drawMark(Canvas canvas) {
  Paint line(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 12
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true;
  const bend = Radius.circular(9.5);
  canvas
    ..drawPath(
      Path()
        ..moveTo(54, 54)
        ..lineTo(61, 54)
        ..arcToPoint(const Offset(61, 73), radius: bend)
        ..lineTo(38, 73),
      line(_lit),
    )
    ..drawPath(
      Path()
        ..moveTo(70, 35)
        ..lineTo(47, 35)
        ..arcToPoint(const Offset(47, 54), radius: bend, clockwise: false)
        ..lineTo(54, 54),
      line(_pale),
    );
}

/// [round] is how much of the corners is cut, from 0 for none to 0.5 for a
/// circle. [margin] is left empty around it.
Future<Uint8List> _icon(int size, {double round = 0, double margin = 0}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final box = Rect.fromLTWH(
    0,
    0,
    size * 1.0,
    size * 1.0,
  ).deflate(size * margin);
  canvas
    ..drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(box.width * round)),
      Paint()..color = _ink,
    )
    ..translate(box.left, box.top)
    ..scale(box.width / 72)
    ..translate(-18, -18);
  _drawMark(canvas);
  final image = await recorder.endRecording().toImage(size, size);
  final hasAlpha = round > 0 || margin > 0;
  final pixels = await image.toByteData(
    format: ImageByteFormat.rawStraightRgba,
  );
  return _png(pixels!.buffer.asUint8List(), size, hasAlpha: hasAlpha);
}

/// Apple refuses an icon that could be transparent, which is all that Flutter
/// itself can write.
Uint8List _png(Uint8List rgba, int size, {required bool hasAlpha}) {
  final channels = hasAlpha ? 4 : 3;
  final rows = BytesBuilder();
  for (var y = 0; y < size; y++) {
    rows.addByte(0);
    for (var x = 0; x < size; x++) {
      final at = (y * size + x) * 4;
      rows.add(Uint8List.sublistView(rgba, at, at + channels));
    }
  }
  final out = BytesBuilder()
    ..add([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String name, List<int> data) {
    final body = Uint8List.fromList([...name.codeUnits, ...data]);
    out
      ..add((ByteData(4)..setUint32(0, data.length)).buffer.asUint8List())
      ..add(body)
      ..add((ByteData(4)..setUint32(0, _crc(body))).buffer.asUint8List());
  }

  chunk('IHDR', [
    ...(ByteData(8)
          ..setUint32(0, size)
          ..setUint32(4, size))
        .buffer
        .asUint8List(),
    8,
    hasAlpha ? 6 : 2,
    0,
    0,
    0,
  ]);
  chunk('IDAT', ZLibEncoder(level: 9).convert(rows.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

int _crc(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = crc.isOdd ? 0xEDB88320 ^ (crc >> 1) : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}

void main() {
  testWidgets('icons', (tester) async {
    await tester.runAsync(() async {
      Future<void> save(String path, Future<Uint8List> icon) async {
        final file = File(path);
        await file.create(recursive: true);
        await file.writeAsBytes(await icon);
      }

      // Only for Android 7. Later versions draw it from its lines.
      const android = 'android/app/src/main/res';
      for (final (name, size) in [
        ('mdpi', 48),
        ('hdpi', 72),
        ('xhdpi', 96),
        ('xxhdpi', 144),
        ('xxxhdpi', 192),
      ]) {
        await save(
          '$android/mipmap-$name/ic_launcher.png',
          _icon(size, round: 0.5, margin: 0.03),
        );
      }
      const ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      for (final file in Directory(ios).listSync().whereType<File>()) {
        final match = RegExp(r'-([\d.]+)x[\d.]+@(\d)x\.png$')
            .firstMatch(file.path);
        if (match == null) continue;
        final size = double.parse(match[1]!) * int.parse(match[2]!);
        await save(file.path, _icon(size.round()));
      }
      await save('docs/images/icon-512.png', _icon(512));
      await save('docs/images/icon.png', _icon(192, round: 0.22));
    });
  });
}
