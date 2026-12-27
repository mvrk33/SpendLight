import 'package:material_ui/material_ui.dart';

import '../../ui/lamp_colours.dart';
import '../../ui/money_text.dart';
import '../../ui/surfaces.dart';
import '../../ui/text_styles.dart';

/// What stays to spend after setting money aside, behind a small golden light.
class LeftLine extends StatelessWidget {
  const LeftLine(
    this.text, {
    required this.amount,
    this.isLit = true,
    this.alignment = MainAxisAlignment.center,
    super.key,
  });

  final String text;

  /// The part of [text] that stands out.
  final String amount;

  /// Only while there is money left.
  final bool isLit;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: alignment,
    // Beside the first line, also when there are two.
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (isLit) ...[
        SizedBox(
          height: MediaQuery.textScalerOf(context).scale(19),
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: LampColours.dot,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: LampColours.dotGlow, blurRadius: blurOf(10)),
                ],
              ),
              child: const SizedBox.square(dimension: 10),
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
      Flexible(
        child: MoneyText(
          text,
          strong: [amount],
          style: TextStyles.of(context).bodySoft,
        ),
      ),
    ],
  );
}
