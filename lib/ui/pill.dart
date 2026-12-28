import 'package:material_ui/material_ui.dart';

import 'money_text.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// A few words on a small tile that say something and do nothing.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: Palette.of(context).tonal,
        shape: Radii.buttonShape,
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
}
