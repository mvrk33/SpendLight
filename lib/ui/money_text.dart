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
    this.strong = const [],
    this.textAlign,
    super.key,
  });

  final String text;
  final TextStyle? style;

  /// The amounts within [text] that stand out, in their order and written the
  /// same way.
  final List<String> strong;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final label = text.contains(hiddenAmount)
        ? text.replaceAll(hiddenAmount, Texts.of(context).amountHidden)
        : null;
    final bold = TextStyles.of(context).inText.stretched(110);
    final parts = <TextSpan>[];
    var from = 0;
    for (final amount in strong) {
      final at = amount.isEmpty ? -1 : text.indexOf(amount, from);
      if (at < 0) continue;
      parts
        ..add(TextSpan(text: text.substring(from, at)))
        ..add(TextSpan(text: amount, style: bold));
      from = at + amount.length;
    }
    return parts.isEmpty
        ? Text(text, style: style, textAlign: textAlign, semanticsLabel: label)
        : Text.rich(
            TextSpan(
              children: [
                ...parts,
                TextSpan(text: text.substring(from)),
              ],
            ),
            style: style,
            textAlign: textAlign,
            semanticsLabel: label,
          );
  }
}
