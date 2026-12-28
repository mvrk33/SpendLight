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

import 'preview_test.dart' show loadFonts;

const _size = Size(1280, 640);
const _white = Color(0xFFF4F6FB);
const _soft = Color(0xFFB9C4DB);

Future<ui.Image> _read(String path) async {
  final codec = await ui.instantiateImageCodec(await File(path).readAsBytes());
  return (await codec.getNextFrame()).image;
}

Widget _phone(ui.Image screen, {required double width}) => Container(
  width: width,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(34),
    border: Border.all(color: const Color(0xFF3A4C86), width: 3),
    boxShadow: const [
      BoxShadow(
        color: Color(0x99050914),
        blurRadius: 40,
        offset: Offset(0, 18),
      ),
    ],
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(31),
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
      style: const TextStyle(fontFamily: 'Anek', fontSize: 27, color: _soft),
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
        screens.add(await _read('docs/images/screens/$name-dark.png'));
      }
    });
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.55, -0.7),
                radius: 1.7,
                colors: [
                  Color(0xFF2B4192),
                  Color(0xFF141E47),
                  Color(0xFF0A0F24),
                ],
                stops: [0, 0.5, 1],
              ),
            ),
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
                          fontFamily: 'Anek',
                          fontSize: 82,
                          height: 1.05,
                          color: _white,
                          fontVariations: [
                            FontVariation('wght', 700),
                            FontVariation('wdth', 112),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'See what is left to spend.',
                        style: TextStyle(
                          fontFamily: 'Anek',
                          fontSize: 38,
                          height: 1.2,
                          color: _white,
                        ),
                      ),
                      const SizedBox(height: 30),
                      _point(
                        const Color(0xFFFFB51F),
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
