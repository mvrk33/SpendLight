import 'package:material_ui/material_ui.dart';

import 'large_text.dart';

/// The words of a chip. Large ones take a second line instead of losing their
/// end, which chips would do with a plain text.
class ChipLabel extends StatelessWidget {
  const ChipLabel(this.text, {this.semanticsLabel, super.key});

  final String text;
  final String? semanticsLabel;

  /// What a page and the chip itself leave beside the words, with an icon.
  static const _around = 40.0 + 72;

  @override
  Widget build(BuildContext context) => Text(
    text,
    semanticsLabel: semanticsLabel,
    maxLines: 3,
    softWrap: true,
    textScaler: scalerForWholeWords(
      context,
      text,
      DefaultTextStyle.of(context).style,
      width: MediaQuery.widthOf(context) - _around,
      isOneLine: true,
    ),
  );
}
