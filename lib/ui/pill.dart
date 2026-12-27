import 'package:material_ui/material_ui.dart';

import 'lamp_colours.dart';
import 'money_text.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A few words in a round outline that say something and do nothing.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key}) : strong = null, _isLamp = false;

  /// The pill under the number of the month: money that is left, with a thin
  /// golden edge. Only inside a hero.
  const Pill.lamp(this.text, {this.strong, super.key}) : _isLamp = true;

  final String text;

  /// The amount in [text], which is drawn stronger.
  final String? strong;
  final bool _isLamp;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    if (!_isLamp) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: Palette.of(context).tonal,
          shape: const StadiumBorder(),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: MoneyText(
            text,
            style: styles.rowDetail.copyWith(
              color: styles.ink,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }
    return Container(
      constraints: const BoxConstraints(minHeight: 33),
      padding: const EdgeInsets.fromLTRB(14, 5, 14, 3),
      decoration: const ShapeDecoration(
        color: LampColours.pill,
        shape: StadiumBorder(side: BorderSide(color: LampColours.pillEdge)),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: MoneyText(
          text,
          strong: [?strong],
          style: styles.body.copyWith(color: LampColours.pillText),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
