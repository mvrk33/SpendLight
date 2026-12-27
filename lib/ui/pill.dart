import 'package:material_ui/material_ui.dart';

import 'lamp_colours.dart';
import 'money_text.dart';
import 'palette.dart';
import 'text_styles.dart';

/// A few words in a round outline that say something and do nothing.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key}) : amount = null;

  /// The pill under the number of the month: money that is left, with a thin
  /// golden edge. [text] contains [amount], which is drawn stronger.
  const Pill.lamp(this.text, {required String this.amount, super.key});

  final String text;
  final String? amount;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final amount = this.amount;
    if (amount == null) {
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
    final style = styles.body.copyWith(color: LampColours.pillText);
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: LampColours.pill,
        shape: StadiumBorder(side: BorderSide(color: LampColours.pillEdge)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 33),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: MoneyText.within(
            text,
            amount: amount,
            style: style,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
