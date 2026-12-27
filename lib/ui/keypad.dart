import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Digits, an optional decimal key, and delete (`<`).
class Keypad extends StatelessWidget {
  const Keypad({
    required this.decimal,
    required this.onPress,
    this.eraseOnLeft = false,
    super.key,
  });

  final String? decimal;

  /// Null while nothing can be typed.
  final ValueChanged<String>? onPress;

  /// For the left thumb.
  final bool eraseOnLeft;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall;
    Widget key(String value, Widget child) => Expanded(
      child: InkWell(
        onTap: onPress == null ? null : () => onPress!(value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );

    final point = decimal == null
        ? const Spacer()
        : key('.', Text(decimal!, style: style));
    final erase = key(
      '<',
      Icon(
        Icons.backspace_outlined,
        semanticLabel: Texts.of(context).eraseDigit,
      ),
    );

    return Column(
      children: [
        for (final row in ['123', '456', '789'])
          Row(
            children: [
              for (final digit in row.split(''))
                key(digit, Text(digit, style: style)),
            ],
          ),
        Row(
          children: [
            if (eraseOnLeft) erase else point,
            key('0', Text('0', style: style)),
            if (eraseOnLeft) point else erase,
          ],
        ),
      ],
    );
  }
}
