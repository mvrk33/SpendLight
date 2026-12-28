import 'package:material_ui/material_ui.dart';

import '../../ui/lamp_colours.dart';
import '../../ui/svg_path.dart';

/// The icon of the app: a rupee sign with one yellow bar. The name of the app
/// or the page beside it says the same.
class AppSign extends StatelessWidget {
  const AppSign({this.size = 64, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: const _Sign()),
  );
}

/// Drawn on the 512 units of the brand.
class _Sign extends CustomPainter {
  const _Sign();

  static final _letter = svgPath(
    'M135 89H377M206 89A99.5 99.5 0 0 1 206 288H149L313 423',
  );
  static final _bar = svgPath('M135 188H377');

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 512)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Offset.zero & const Size.square(512),
          const Radius.circular(112),
        ),
        Paint()..color = SignColours.ground,
      )
      ..translate(71, 71)
      ..scale(370 / 512);
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(_bar, line(SignColours.bar, 54))
      ..drawPath(_letter, line(SignColours.sign, 54))
      ..restore();
  }

  @override
  bool shouldRepaint(_Sign old) => false;
}
