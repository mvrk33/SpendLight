import 'package:material_ui/material_ui.dart';

import 'palette.dart';
import 'surfaces.dart';
import 'theme.dart';

/// The colours of the cards. Dark enough for white text, also small one.
abstract final class CardColours {
  static const left = null;
  static const goals = Color(0xFF0F7A55);
  static const bills = Color(0xFFC8431C);
  static const over = Color(0xFFA92440);

  /// For what is saved up early.
  static const water = Color(0xFF0B6F79);
  static const sky = Color(0xFF2F68CE);
  static const pink = Color(0xFFB53A80);
  static const violet = Color(0xFF6A4BC2);

  /// For a row of several, such as the goals.
  static const several = [goals, sky, pink, violet, bills];
}

/// A card like one of a bank, with fine lines on it. Everything on it wears the
/// colours of `HeroColours`.
class MoneyCard extends StatelessWidget {
  const MoneyCard({
    required this.child,
    this.colour,
    this.radius = Radii.money,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 18),
    this.onTap,
    super.key,
  });

  final Widget child;

  /// The one of the app, unless given.
  final Color? colour;
  final double radius;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => HeroColours(
    isColoured: colour != null,
    child: Builder(
      builder: (context) {
        final shape = BorderRadius.circular(radius);
        final fill = colour ?? Theme.of(context).scaffoldBackgroundColor;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shape,
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 9),
                blurRadius: 20,
                color: Color.lerp(
                  fill,
                  const Color(0xFF000000),
                  0.45,
                )!.withValues(alpha: 0.3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: shape,
            child: CustomPaint(
              painter: _CardPainter(fill),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(padding: padding, child: child),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// The same ground for a whole page. What stands on it is in [HeroColours].
class WaveGround extends StatelessWidget {
  const WaveGround({this.child, super.key});

  final Widget? child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      RepaintBoundary(
        child: CustomPaint(
          painter: _CardPainter(
            Palette.of(context).hero.background,
            hasEdge: false,
          ),
        ),
      ),
      ?child,
    ],
  );
}

class _CardPainter extends CustomPainter {
  const _CardPainter(this.fill, {this.hasEdge = true});

  final Color fill;

  /// Light on the upper edge.
  final bool hasEdge;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = fill);
    final line = Paint()
      ..color = const Color(0x1AFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final w = size.width / 380;
    for (var y = -60.0; y < size.height + 60; y += 9) {
      canvas.drawPath(
        Path()
          ..moveTo(-20 * w, y + 60)
          ..cubicTo(80 * w, y + 10, 200 * w, y + 120, 400 * w, y + 30),
        line,
      );
    }
    if (!hasEdge) return;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, 1),
      Paint()..color = const Color(0x38FFFFFF),
    );
  }

  @override
  bool shouldRepaint(_CardPainter old) => old.fill != fill;
}
