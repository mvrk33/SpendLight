import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'money_format.dart';
import 'text_styles.dart';

/// Text with an amount in it. While amounts are hidden a screen reader says so,
/// instead of reading out dots.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.text, {
    this.style,
    this.strong,
    this.textAlign,
    super.key,
  });

  final String text;
  final TextStyle? style;

  /// The amount within [text] that stands out, written the same way.
  final String? strong;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final label = text.contains(hiddenAmount)
        ? text.replaceAll(hiddenAmount, Texts.of(context).amountHidden)
        : null;
    final strong = this.strong ?? '';
    final at = strong.isEmpty ? -1 : text.indexOf(strong);
    if (at < 0) {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        semanticsLabel: label,
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, at)),
          TextSpan(
            text: strong,
            style: TextStyles.of(context).inText.stretched(110),
          ),
          TextSpan(text: text.substring(at + strong.length)),
        ],
      ),
      style: style,
      textAlign: textAlign,
      semanticsLabel: label,
    );
  }
}
