/// Draws the picture that GitHub and others show when somebody shares a link to
/// the project, from the pictures of the README.
///
/// Run with: flutter test tool/social_preview_test.dart
///
/// Then upload docs/images/social-preview.png on GitHub, in the settings of the
/// repository under Social preview. Nothing but that page can set it.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spendlight/ui/text_styles.dart';

import 'preview_test.dart' show loadFonts;

const _size = Size(1280, 640);
const _white = Color(0xFFFFFFFF);
const _soft = Color(0xFFE3E7FF);

Future<ui.Image> _read(String path) async {
  final codec = await ui.instantiateImageCodec(await File(path).readAsBytes());
  return (await codec.getNextFrame()).image;
}

Widget _phone(ui.Image screen, {required double width}) => Container(
  width: width,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(34),
    border: Border.all(color: const Color(0xFF17191D), width: 5),
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(29),
    child: RawImage(image: screen, fit: BoxFit.fitWidth),
  ),
);

Widget _point(Color colour, String text) => Row(
  spacing: 14,
  children: [
    Container(
      width: 11,
      height: 11,
      decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
    ),
    Text(
      text,
      style: const TextStyle(fontFamily: fontName, fontSize: 24, color: _soft),
    ),
  ],
);

void main() {
  testWidgets('the picture for shared links', (tester) async {
    tester.view
      ..physicalSize = _size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(loadFonts);
    late ui.Image icon;
    final screens = <ui.Image>[];
    await tester.runAsync(() async {
      icon = await _read('docs/images/icon-512.png');
      for (final name in ['year', 'month', 'event']) {
        screens.add(await _read('docs/images/screens/$name-light.png'));
      }
    });
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: DecoratedBox(
            decoration: const BoxDecoration(color: Color(0xFF4455D6)),
            child: Stack(
              children: [
                Positioned(
                  left: 1010,
                  top: 130,
                  child: _phone(screens[2], width: 232),
                ),
                Positioned(
                  left: 640,
                  top: 130,
                  child: _phone(screens[0], width: 232),
                ),
                Positioned(
                  left: 797,
                  top: 48,
                  child: _phone(screens[1], width: 288),
                ),
                Positioned(
                  left: 72,
                  top: 88,
                  width: 540,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: RawImage(image: icon, width: 104, height: 104),
                      ),
                      const SizedBox(height: 26),
                      const Text(
                        'Spendlight',
                        style: TextStyle(
                          fontFamily: fontName,
                          fontSize: 74,
                          height: 1.05,
                          color: _white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'See what is left to spend.',
                        style: TextStyle(
                          fontFamily: fontName,
                          fontSize: 34,
                          height: 1.2,
                          color: _white,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _point(
                        const Color(0xFFFFCB45),
                        'Plan the month, bills and goals',
                      ),
                      const SizedBox(height: 12),
                      _point(
                        const Color(0xFF3BC49A),
                        'Private: encrypted on your phone',
                      ),
                      const SizedBox(height: 12),
                      _point(
                        const Color(0xFF7D9BFF),
                        'Open source, made in India',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('docs/images/social-preview.png');
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      // GitHub takes no more.
      expect(await file.length(), lessThan(1000 * 1000));
    });
    expect(tester.takeException(), isNull);
  });
}
