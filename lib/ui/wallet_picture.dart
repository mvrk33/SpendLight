import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'lamp_page.dart';
import 'money_card.dart';

/// Three cards on top of each other, the front one with the sign of the app.
class WalletPicture extends StatelessWidget {
  const WalletPicture({this.light = LampSign.full, super.key});

  final double light;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 270,
      height: 214,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final (colour, turn, place) in const [
            (CardColours.goals, -9.0, Offset(-20, -30)),
            (CardColours.bills, -3.0, Offset(-8, -8)),
            (null, 4.0, Offset(6, 16)),
          ])
            Transform.translate(
              offset: place,
              child: Transform.rotate(
                angle: turn * math.pi / 180,
                child: SizedBox(
                  width: 224,
                  height: 146,
                  child: MoneyCard(
                    colour: colour,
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
