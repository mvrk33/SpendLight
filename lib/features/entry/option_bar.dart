import 'package:material_ui/material_ui.dart';

import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/text_styles.dart';

/// Something else about an expense, or something to do with it.
final class Option {
  const Option(
    this.icon,
    this.text, {
    required this.onTap,
    this.label,
    this.isChosen = false,
    this.isDanger = false,
  });

  final AppIcon icon;
  final String text;

  /// For a screen reader, when the words do not say enough.
  final String? label;

  /// Says something out of the ordinary.
  final bool isChosen;
  final bool isDanger;
  final VoidCallback? onTap;
}

/// Options beside each other on one card, each with a picture above its words,
/// so that they are seen as buttons. With large text there are two in a row, with
/// their pictures beside the words.
class OptionBar extends StatelessWidget {
  const OptionBar(
    this.options, {
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    super.key,
  });

  final List<Option> options;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    final inRow = hasLargeText(context)
        ? 2
        : options.length > 4
        ? 3
        : options.length;
    final line = Palette.of(context).line;
    return SurfaceCard(
      radius: 18,
      padding: EdgeInsets.zero,
      margin: margin,
      child: Column(
        children: [
          for (var from = 0; from < options.length; from += inRow) ...[
            if (from > 0) Divider(height: 1, color: line),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, option)
                      in options.skip(from).take(inRow).indexed) ...[
                    if (i > 0)
                      VerticalDivider(
                        width: 1,
                        indent: 12,
                        endIndent: 12,
                        color: line,
                      ),
                    Expanded(child: _Cell(option)),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.option);

  final Option option;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    // Above each other, large words would take half of the page.
    final isBeside = hasLargeText(context);
    final words = Text(
      option.text,
      semanticsLabel: option.label,
      textAlign: isBeside ? TextAlign.start : TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: styles
          .sized(styles.categoryName, 13, line: 16)
          .copyWith(
            fontWeight: FontWeight.w600,
            color: option.isDanger
                ? palette.over
                : option.isChosen
                ? palette.link
                : null,
          ),
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: option.onTap != null,
        child: InkWell(
          onTap: option.onTap,
          borderRadius: BorderRadius.circular(18),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: isBeside ? 52 : 66),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isBeside ? 10 : 5,
                vertical: isBeside ? 4 : 8,
              ),
              child: isBeside
                  ? Row(
                      spacing: 8,
                      children: [
                        IconPicture(option.icon, size: 25),
                        Expanded(child: words),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [IconPicture(option.icon, size: 25), words],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
