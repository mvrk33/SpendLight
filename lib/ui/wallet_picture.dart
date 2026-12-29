import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'lamp_page.dart';
import 'money_card.dart';
import 'palette.dart';

/// Three cards on top of each other, the front one with the sign of the app.
class WalletPicture extends StatelessWidget {
  const WalletPicture({this.light = LampSign.full, super.key});

  final double light;

  @override
  Widget build(BuildContext context) {
    final front = Color.lerp(
      Palette.of(context).hero.background,
      const Color(0xFFFFFFFF),
      0.14,
    )!;
    return ExcludeSemantics(
      child: SizedBox(
        width: 270,
        height: 214,
        child: Stack(
          alignment: Alignment.center,
          children: [
            for (final (colour, turn, place) in const [
              (CardColours.goals, -13.0, Offset(-20, -30)),
              (CardColours.bills, -4.0, Offset(-8, -12)),
              (null, 5.0, Offset(8, 14)),
            ])
              Transform.translate(
                offset: place,
                child: Transform.rotate(
                  angle: turn * math.pi / 180,
                  child: SizedBox(
                    width: 212,
                    height: 140,
                    child: MoneyCard(
                      // Lighter than the page it may lie on.
                      colour: colour ?? front,
                      padding: EdgeInsets.zero,
                      child: colour != null
                          ? const SizedBox.expand()
                          : Center(child: SignMark(height: 84, light: light)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
