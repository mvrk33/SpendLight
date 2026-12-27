import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'money_format.dart';

/// Text with an amount in it. While amounts are hidden a screen reader says so,
/// instead of reading out dots.
class MoneyText extends StatelessWidget {
  const MoneyText(this.text, {this.style, super.key});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: style,
    semanticsLabel: text.contains(hiddenAmount)
        ? text.replaceAll(hiddenAmount, Texts.of(context).amountHidden)
        : null,
  );
}
